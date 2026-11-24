import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/libro_visible.dart';
import 'package:book_reader/core/database/preferencias_repository.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/core/storage/plataforma_android.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/data/escaner/escaner_isolate.dart';
import 'package:book_reader/features/traduccion/data/api_traductor.dart';
import 'package:book_reader/features/traduccion/data/importador_traduccion.dart';
import 'package:book_reader/features/traduccion/data/nube_traduccion.dart';
import 'package:book_reader/features/traduccion/data/servicio_traduccion.dart';
import 'package:book_reader/features/traduccion/data/traducciones_pendientes.dart';
import 'package:book_reader/features/traduccion/domain/traduccion.dart';
import 'package:book_reader/features/traduccion/presentation/control_traducciones.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

/// EPUB mínimo: lo justo para que el escáner lo acepte y lea el título.
List<int> epubMinimo(String titulo) => ZipEncoder().encodeBytes(
  Archive()
    ..addFile(ArchiveFile.string('mimetype', 'application/epub+zip'))
    ..addFile(
      ArchiveFile.string(
        'META-INF/container.xml',
        '<?xml version="1.0"?><container><rootfiles>'
            '<rootfile full-path="OEBPS/content.opf"/></rootfiles></container>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'OEBPS/content.opf',
        '<?xml version="1.0"?><package xmlns="http://www.idpf.org/2007/opf">'
            '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
            '<dc:title>$titulo</dc:title></metadata></package>',
      ),
    ),
);

/// Firebase en memoria.
class NubeFalsa implements NubeTraduccion {
  String? usuario = 'alicia';
  final subidas = <String, List<int>>{};
  final borradas = <String>[];

  /// Contenido de Storage que se puede descargar.
  final remotos = <String, List<int>>{};
  ErrorTraduccion? falloDescarga;
  var descargas = 0;

  final _trabajos = <String, StreamController<TrabajoTraduccion>>{};
  var observaciones = 0;

  void emitir(TrabajoTraduccion trabajo) => _trabajos[trabajo.id]!.add(trabajo);
  void fallar(String jobId, Object error) => _trabajos[jobId]!.addError(error);

  @override
  Future<String?> uid() async => usuario;

  @override
  Future<String> token() async => 'token';

  @override
  Future<void> subir(
    File archivo,
    String ruta, {
    void Function(double fraccion)? alProgresar,
  }) async {
    alProgresar?.call(0.5);
    subidas[ruta] = await archivo.readAsBytes();
    alProgresar?.call(1);
  }

  @override
  Future<void> borrar(String ruta) async => borradas.add(ruta);

  @override
  Future<void> descargar(String ruta, File destino) async {
    descargas++;
    if (falloDescarga != null) throw falloDescarga!;
    await destino.writeAsBytes(remotos[ruta]!);
  }

  @override
  Stream<TrabajoTraduccion> observar(String jobId) {
    observaciones++;
    final controlador = StreamController<TrabajoTraduccion>();
    _trabajos[jobId] = controlador;
    return controlador.stream;
  }
}

class ApiFalsa implements ApiTraductor {
  final creadas = <(String, bool)>[];
  final canceladas = <String>[];

  @override
  Future<Estimacion> estimar(
    String rutaStorage, {
    required bool revisar,
  }) async => Estimacion(
    caracteres: 676,
    segmentos: 36,
    motor: 'google',
    revision: revisar,
    tramoRestante: 449324,
    costoUsd: revisar ? 0.0013 : 0,
  );

  @override
  Future<String> crear(String rutaStorage, {required bool revisar}) async {
    creadas.add((rutaStorage, revisar));
    return 'job${creadas.length}';
  }

  @override
  Future<void> cancelar(String jobId) async => canceladas.add(jobId);
}

TrabajoTraduccion trabajo(
  String id,
  String estado, {
  int progreso = 0,
  String? codigo,
  String? salida,
  List<String> avisos = const [],
}) => TrabajoTraduccion.desdeDocumento(id, {
  'status': estado,
  'progress': progreso,
  'step': estado,
  'review': true,
  'errorCode': ?codigo,
  'outputPath': ?salida,
  'warnings': avisos,
});

/// Espera (sin bloquear) a que se cumpla [condicion].
Future<void> hasta(bool Function() condicion) async {
  for (var i = 0; i < 200 && !condicion(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(condicion(), isTrue, reason: 'no se cumplió a tiempo');
}

void main() {
  late Directory temporal;
  late AppDatabase db;
  late BibliotecaRepository biblioteca;
  late TraduccionesPendientes pendientes;
  late NubeFalsa nube;
  late ApiFalsa api;
  late ServicioTraduccion servicio;

  String carpetaTraducciones() =>
      '${temporal.path}/interno/${ImportadorTraduccion.carpeta}';

  setUp(() {
    temporal = Directory.systemTemp.createTempSync('traduccion_');
    db = baseDePrueba();
    biblioteca = BibliotecaRepository(db);
    pendientes = TraduccionesPendientes(PreferenciasRepository(db));
    nube = NubeFalsa();
    api = ApiFalsa();
    servicio = ServicioTraduccion(
      nube: nube,
      api: api,
      pendientes: pendientes,
      importador: ImportadorTraduccion(
        biblioteca: biblioteca,
        almacenamiento: () async => InfoAlmacenamiento(
          raices: ['${temporal.path}/interno'],
          directorioDatos: '${temporal.path}/datos',
        ),
        // En el mismo isolate: así el test ve los fallos directamente.
        describir: (ruta, portadas) async =>
            describirArchivo(File(ruta), directorioPortadas: portadas),
      ),
      reloj: () => DateTime(2026, 11, 24),
      nombreSubida: () => 'abc123',
      limiteBytes: 10000,
    );
  });

  tearDown(() async {
    await db.close();
    temporal.deleteSync(recursive: true);
  });

  /// Libro de la biblioteca con su archivo real en disco.
  Future<Libro> libroEnDisco(
    String titulo, {
    FormatoLibro formato = FormatoLibro.epub,
    List<int>? contenido,
  }) async {
    final archivo = File('${temporal.path}/libros/$titulo.${formato.extension}')
      ..createSync(recursive: true)
      ..writeAsBytesSync(contenido ?? epubMinimo(titulo));
    final id = await db
        .into(db.libros)
        .insert(
          LibrosCompanion.insert(
            ruta: archivo.path,
            carpeta: archivo.parent.path,
            nombreArchivo: archivo.uri.pathSegments.last,
            formato: formato,
            tamano: archivo.lengthSync(),
            modificadoMs: 0,
            titulo: titulo,
          ),
        );
    return (await biblioteca.obtenerLibro(id))!;
  }

  group('servicio', () {
    test('sube el EPUB a uploads/{uid}/ con progreso', () async {
      final libro = await libroEnDisco('The Quiet Harbour');
      final progresos = <double>[];
      final ruta = await servicio.subir(libro, alProgresar: progresos.add);
      expect(ruta, 'uploads/alicia/abc123.epub');
      expect(nube.subidas[ruta], File(libro.ruta).readAsBytesSync());
      expect(progresos, [0.5, 1]);
    });

    test('no sube lo que no es EPUB, lo muy grande ni sin sesión', () async {
      final pdf = await libroEnDisco(
        'Documento',
        formato: FormatoLibro.pdf,
        contenido: [1, 2, 3],
      );
      await expectLater(
        servicio.subir(pdf),
        throwsA(
          isA<ErrorTraduccion>().having(
            (e) => e.codigo,
            'codigo',
            codigoFormato,
          ),
        ),
      );

      final grande = await libroEnDisco(
        'Enorme',
        contenido: [...epubMinimo('Enorme'), ...List.filled(20000, 0)],
      );
      await expectLater(
        servicio.subir(grande),
        throwsA(
          isA<ErrorTraduccion>()
              .having((e) => e.codigo, 'codigo', codigoArchivoGrande)
              .having((e) => e.mensaje, 'mensaje', contains('100 MB')),
        ),
      );

      nube.usuario = null;
      await expectLater(
        servicio.subir(await libroEnDisco('Sin sesión')),
        throwsA(
          isA<ErrorTraduccion>().having(
            (e) => e.codigo,
            'codigo',
            'UNAUTHENTICATED',
          ),
        ),
      );
      expect(nube.subidas, isEmpty);
    });

    test('iniciar guarda la pendiente antes de devolverla', () async {
      final libro = await libroEnDisco('The Quiet Harbour');
      final pendiente = await servicio.iniciar(
        libro,
        'uploads/alicia/abc123.epub',
        revisar: true,
      );
      expect(api.creadas, [('uploads/alicia/abc123.epub', true)]);
      final guardadas = await pendientes.leer();
      expect(guardadas.single.jobId, pendiente.jobId);
      expect(guardadas.single.titulo, 'The Quiet Harbour');
      expect(guardadas.single.libroId, libro.id);
    });

    test(
      'completar descarga, guarda «Título (ES)» y olvida la pendiente',
      () async {
        final original = await libroEnDisco('The Quiet Harbour');
        final pendiente = await servicio.iniciar(
          original,
          'uploads/alicia/abc123.epub',
          revisar: true,
        );
        nube.remotos['translated/alicia/job1.epub'] = epubMinimo(
          'El puerto tranquilo',
        );

        final id = await servicio.completar(
          pendiente,
          trabajo('job1', 'done', salida: 'translated/alicia/job1.epub'),
        );

        final nuevo = (await biblioteca.obtenerLibro(id))!;
        expect(nuevo.tituloVisible, 'The Quiet Harbour (ES)');
        expect(nuevo.titulo, 'El puerto tranquilo'); // el del EPUB traducido
        expect(
          nuevo.ruta,
          '${carpetaTraducciones()}/The Quiet Harbour (ES).epub',
        );
        expect(nuevo.hashParcial, isNotNull);
        expect(await pendientes.leer(), isEmpty);
        expect(nube.borradas, ['uploads/alicia/abc123.epub']);
        // El original sigue igual.
        expect(
          (await biblioteca.obtenerLibro(original.id))!.tituloVisible,
          'The Quiet Harbour',
        );
      },
    );

    test('un reintento tras un corte no crea un segundo archivo', () async {
      final original = await libroEnDisco('The Quiet Harbour');
      final pendiente = await servicio.iniciar(
        original,
        'uploads/alicia/abc123.epub',
        revisar: false,
      );
      final terminado = trabajo(
        'job1',
        'done',
        salida: 'translated/alicia/job1.epub',
      );
      nube.remotos['translated/alicia/job1.epub'] = epubMinimo(
        'El puerto tranquilo',
      );

      nube.falloDescarga = ErrorTraduccion.sinRed;
      await expectLater(
        servicio.completar(pendiente, terminado),
        throwsA(isA<ErrorTraduccion>()),
      );
      expect((await pendientes.leer()).single.archivo, isNotNull);

      nube.falloDescarga = null;
      final id = await servicio.completar(
        pendiente,
        terminado,
      ); // la de antes del corte
      final archivos = Directory(carpetaTraducciones())
          .listSync()
          .map((e) => e.uri.pathSegments.last)
          .toList();
      expect(archivos, ['The Quiet Harbour (ES).epub']);
      expect(
        (await biblioteca.obtenerLibro(id))!.tituloVisible,
        'The Quiet Harbour (ES)',
      );
    });

    test('si el escáner se adelantó, solo le pone el título', () async {
      final original = await libroEnDisco('Libro');
      final pendiente = await servicio.iniciar(
        original,
        'uploads/alicia/abc123.epub',
        revisar: false,
      );
      // El archivo ya está y el escáner lo registró con su título del EPUB.
      final destino = File('${carpetaTraducciones()}/Libro (ES).epub')
        ..createSync(recursive: true)
        ..writeAsBytesSync(epubMinimo('Libro traducido'));
      Directory('${temporal.path}/datos/portadas').createSync(recursive: true);
      await biblioteca.guardarEscaneados([
        describirArchivo(
          destino,
          directorioPortadas: '${temporal.path}/datos/portadas',
        )!,
      ]);
      await pendientes.guardar(pendiente.conArchivo(destino.path));

      final id = await servicio.completar(
        pendiente,
        trabajo('job1', 'done', salida: 'translated/alicia/job1.epub'),
      );
      expect(nube.descargas, 0);
      expect((await biblioteca.libroPorRuta(destino.path))!.id, id);
      expect((await biblioteca.obtenerLibro(id))!.tituloVisible, 'Libro (ES)');
      final libros = await db.select(db.libros).get();
      expect(libros, hasLength(2));
    });

    test('un título personalizado ya puesto no se toca', () async {
      final original = await libroEnDisco('Libro');
      final pendiente = await servicio.iniciar(
        original,
        'uploads/alicia/abc123.epub',
        revisar: false,
      );
      nube.remotos['translated/alicia/job1.epub'] = epubMinimo(
        'Libro traducido',
      );
      final id = await servicio.completar(
        pendiente,
        trabajo('job1', 'done', salida: 'translated/alicia/job1.epub'),
      );
      await biblioteca.guardarPersonalizacion(
        id,
        titulo: const Value('Mi título'),
      );
      // Repetir el registro (por ejemplo, desde otro intento) no lo pisa.
      final archivo = File((await biblioteca.obtenerLibro(id))!.ruta);
      await servicio.importador.registrar(archivo, 'Libro');
      expect((await biblioteca.obtenerLibro(id))!.tituloVisible, 'Mi título');
    });
  });

  group('control (reanudar y seguir)', () {
    late ProviderContainer contenedor;
    late ControlTraducciones control;
    Map<String, SeguimientoTraduccion> estado() =>
        contenedor.read(controlTraduccionesProvider);

    setUp(() {
      contenedor = ProviderContainer(
        overrides: [
          servicioTraduccionProvider.overrideWithValue(servicio),
          traduccionesPendientesProvider.overrideWithValue(pendientes),
        ],
      );
      contenedor.listen(controlTraduccionesProvider, (_, _) {});
      control = contenedor.read(controlTraduccionesProvider.notifier);
    });

    tearDown(() => contenedor.dispose());

    Future<TraduccionPendiente> pendienteGuardada() async {
      final original = await libroEnDisco('The Quiet Harbour');
      return servicio.iniciar(
        original,
        'uploads/alicia/abc123.epub',
        revisar: true,
      );
    }

    test('tras reabrir la app, retoma y guarda la que terminó', () async {
      await pendienteGuardada();
      await control.reanudar();
      expect(nube.observaciones, 1);

      nube.emitir(trabajo('job1', 'translating', progreso: 40));
      await hasta(
        () => estado()['job1']?.trabajo?.etapa == EtapaTraduccion.traduciendo,
      );
      expect(estado()['job1']!.trabajo!.progreso, 40);

      nube.remotos['translated/alicia/job1.epub'] = epubMinimo(
        'El puerto tranquilo',
      );
      nube.emitir(
        trabajo(
          'job1',
          'done',
          progreso: 100,
          salida: 'translated/alicia/job1.epub',
          avisos: ['La revisión con Claude se omitió: sin saldo.'],
        ),
      );
      await hasta(() => estado()['job1']?.libroNuevoId != null);
      final seguimiento = estado()['job1']!;
      expect(seguimiento.trabajo!.sinRevision, isTrue);
      expect(
        (await biblioteca.obtenerLibro(seguimiento.libroNuevoId!))!
            .tituloVisible,
        'The Quiet Harbour (ES)',
      );
      expect(await pendientes.leer(), isEmpty);

      // Reanudar otra vez no vuelve a engancharse a nada.
      await control.reanudar();
      expect(nube.observaciones, 1);
    });

    test('una fallida explica el motivo y queda hasta descartarla', () async {
      await pendienteGuardada();
      await control.reanudar();
      nube.emitir(trabajo('job1', 'failed', codigo: 'LLM_CREDITS_EXHAUSTED'));
      await hasta(() => estado()['job1']?.fallida ?? false);
      expect(estado()['job1']!.trabajo!.mensajeError, contains('saldo'));
      expect(await pendientes.leer(), hasLength(1)); // se verá al reabrir

      await control.descartar('job1');
      expect(estado(), isEmpty);
      expect(await pendientes.leer(), isEmpty);
      expect(nube.borradas, ['uploads/alicia/abc123.epub']);
    });

    test('sin red lo dice, y al volver se engancha de nuevo', () async {
      await pendienteGuardada();
      await control.reanudar();
      nube.fallar('job1', ErrorTraduccion.sinRed);
      await hasta(() => estado()['job1']?.problema != null);
      expect(estado()['job1']!.problema, contains('Sin conexión'));

      await control.reanudar();
      expect(nube.observaciones, 2);
      nube.emitir(trabajo('job1', 'reviewing', progreso: 80));
      await hasta(
        () => estado()['job1']?.trabajo?.etapa == EtapaTraduccion.revisando,
      );
      expect(estado()['job1']!.problema, isNull);
    });

    test('una cancelada se olvida sola', () async {
      await pendienteGuardada();
      await control.reanudar();
      expect(await control.cancelar('job1'), isNull);
      expect(api.canceladas, ['job1']);
      nube.emitir(trabajo('job1', 'failed', codigo: codigoCancelado));
      await hasta(() => nube.borradas.isNotEmpty);
      expect(await pendientes.leer(), isEmpty);
    });
  });
}
