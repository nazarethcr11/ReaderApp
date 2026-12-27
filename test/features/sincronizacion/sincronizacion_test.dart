// Sincronización entre dos "dispositivos" (dos bases en memoria) a través
// de una nube falsa que se comporta como la de Firestore.
import 'dart:convert';
import 'dart:io';

import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/preferencias_repository.dart';
import 'package:book_reader/features/library/data/portadas_propias.dart';
import 'package:book_reader/features/respaldo/data/respaldo_repository.dart';
import 'package:book_reader/features/respaldo/domain/respaldo.dart';
import 'package:book_reader/features/sincronizacion/data/almacen_nube.dart';
import 'package:book_reader/features/sincronizacion/data/servicio_sincronizacion.dart';
import 'package:book_reader/features/sincronizacion/domain/sincronizacion.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

/// Como en Firestore: los datos se guardan como JSON y cada escritura lleva
/// la hora del servidor.
class NubeEnMemoria implements AlmacenNube {
  final libros = <String, (String, int)>{};
  (String, int)? catalogo;
  var escrituras = 0;
  var _reloj = 1000000;

  static LibroRespaldo _libro(String texto) =>
      LibroRespaldo.fromJson((jsonDecode(texto) as Map).cast());

  static Respaldo _catalogo(String texto) =>
      Respaldo.fromJson(jsonDecode(texto));

  LibroRespaldo? libro(String hash) {
    final guardado = libros[hash];
    return guardado == null ? null : _libro(guardado.$1);
  }

  @override
  Future<CambiosNube> leerCambios({required int desdeMs}) async {
    var maximo = desdeMs;
    final cambiados = <LibroRespaldo>[];
    for (final (texto, ms) in libros.values) {
      if (ms <= desdeMs) continue;
      cambiados.add(_libro(texto));
      if (ms > maximo) maximo = ms;
    }
    final cat = catalogo;
    return CambiosNube(
      libros: cambiados,
      catalogo: cat == null ? null : _catalogo(cat.$1),
      servidorMs: maximo,
    );
  }

  @override
  Future<LibroRespaldo> subirLibro(
    LibroRespaldo local,
    MapaBorrados borrados,
  ) async {
    final enNube = libro(local.hash);
    final resultado = combinarParaSubir(enNube, local, borrados);
    if (enNube == null || huellaLibro(enNube) != huellaLibro(resultado)) {
      // Más que el margen de relectura del sincronizador (60 s).
      _reloj += 100000;
      libros[local.hash] = (jsonEncode(resultado.toJson()), _reloj);
      escrituras++;
    }
    return resultado;
  }

  @override
  Future<Respaldo> subirCatalogo(Respaldo local) async {
    final cat = catalogo;
    final enNube = cat == null ? null : _catalogo(cat.$1);
    final resultado = enNube == null
        ? catalogoDe(local)
        : combinarCatalogos(enNube, local);
    if (enNube == null || huellaCatalogo(enNube) != huellaCatalogo(resultado)) {
      _reloj += 100000;
      catalogo = (jsonEncode(resultado.toJson()), _reloj);
      escrituras++;
    }
    return resultado;
  }
}

class Dispositivo {
  Dispositivo(Directory carpeta, String nombre) : db = baseDePrueba() {
    repositorio = RespaldoRepository(
      db,
      PortadasPropias(() async => '${carpeta.path}/$nombre'),
    );
    preferencias = PreferenciasRepository(db);
    sincronizador = Sincronizador(repositorio, preferencias);
  }

  final AppDatabase db;
  late final RespaldoRepository repositorio;
  late final PreferenciasRepository preferencias;
  late final Sincronizador sincronizador;

  Future<ResumenSincronizacion> sincronizar(
    AlmacenNube nube, {
    String uid = 'usuario1',
  }) => sincronizador.sincronizar(nube, uid);

  Future<Libro> libro(String hash) => (db.select(
    db.libros,
  )..where((l) => l.hashParcial.equals(hash))).getSingle();

  Future<void> escribir(String hash, LibrosCompanion cambios) => (db.update(
    db.libros,
  )..where((l) => l.hashParcial.equals(hash))).write(cambios);

  Future<List<PeriodoLectura>> periodos() =>
      db.select(db.periodosLectura).get();
}

void main() {
  late Directory carpeta;
  late Dispositivo a;
  late Dispositivo b;
  late NubeEnMemoria nube;

  setUp(() {
    carpeta = Directory.systemTemp.createTempSync('sincronizacion_test');
    a = Dispositivo(carpeta, 'a');
    b = Dispositivo(carpeta, 'b');
    nube = NubeEnMemoria();
  });

  tearDown(() async {
    await a.db.close();
    await b.db.close();
    carpeta.deleteSync(recursive: true);
  });

  /// Sincroniza A y B varias veces y comprueba que al final nadie escribe.
  Future<void> hastaConverger() async {
    for (var i = 0; i < 3; i++) {
      await a.sincronizar(nube);
      await b.sincronizar(nube);
    }
    final antes = nube.escrituras;
    await a.sincronizar(nube);
    await b.sincronizar(nube);
    expect(nube.escrituras, antes, reason: 'no debe haber idas y vueltas');
  }

  test('lo de A llega a B, sin la ruta de A', () async {
    await insertarLibro(a.db, 'Dune', hash: 'h1');
    await insertarLibro(b.db, 'Dune', hash: 'h1');
    await a.escribir(
      'h1',
      const LibrosCompanion(
        favorito: Value(true),
        estado: Value(EstadoLectura.leyendo),
      ),
    );
    final idA = (await a.libro('h1')).id;
    await a.db
        .into(a.db.periodosLectura)
        .insert(
          PeriodosLecturaCompanion.insert(
            libroId: idA,
            inicio: DateTime(2026, 11, 1),
          ),
        );

    final resumenA = await a.sincronizar(nube);
    expect(resumenA.enviados, 1);
    expect(nube.libro('h1')!.ruta, isNull);

    final resumenB = await b.sincronizar(nube);
    expect(resumenB.recibidos, 1);
    final enB = await b.libro('h1');
    expect(enB.favorito, isTrue);
    expect(enB.estado, EstadoLectura.leyendo);
    final periodosA = await a.periodos();
    final periodosB = await b.periodos();
    expect(periodosB.single.uuid, periodosA.single.uuid);
    expect(periodosB.single.inicio, DateTime(2026, 11, 1));

    await hastaConverger();
  });

  test('una segunda sincronización sin cambios no escribe nada', () async {
    await insertarLibro(a.db, 'Dune', hash: 'h1');
    await a.escribir('h1', const LibrosCompanion(puntaje: Value(4.5)));
    await a.sincronizar(nube);
    final escrituras = nube.escrituras;
    final resumen = await a.sincronizar(nube);
    expect(resumen.enviados, 0);
    expect(nube.escrituras, escrituras);
  });

  test('los libros sin datos del usuario no se suben', () async {
    await insertarLibro(a.db, 'Intacto', hash: 'h1');
    await insertarLibro(a.db, 'Leído', hash: 'h2');
    await a.escribir('h2', const LibrosCompanion(favorito: Value(true)));
    await a.sincronizar(nube);
    expect(nube.libros.keys, ['h2']);
  });

  test('cada dato se queda con el cambio más reciente de los dos', () async {
    await insertarLibro(a.db, 'Dune', hash: 'h1');
    await insertarLibro(b.db, 'Dune', hash: 'h1');
    await a.escribir('h1', const LibrosCompanion(favorito: Value(true)));
    await a.sincronizar(nube);
    await b.sincronizar(nube);
    // Después, B cambia otro dato y A cambia el puntaje sin haber visto lo
    // de B: se combinan los dos.
    await b.escribir(
      'h1',
      const LibrosCompanion(estado: Value(EstadoLectura.terminado)),
    );
    await a.escribir('h1', const LibrosCompanion(puntaje: Value(3.5)));
    await b.sincronizar(nube);
    await a.sincronizar(nube);
    await b.sincronizar(nube);

    for (final d in [a, b]) {
      final libro = await d.libro('h1');
      expect(libro.favorito, isTrue);
      expect(libro.estado, EstadoLectura.terminado);
      expect(libro.puntaje, 3.5);
    }
    await hastaConverger();
  });

  test(
    'datos de antes de la v8 distintos en cada dispositivo convergen',
    () async {
      await insertarLibro(a.db, 'Dune', hash: 'h1');
      await insertarLibro(b.db, 'Dune', hash: 'h1');
      // Los disparadores ponen la hora al cambiar el estado. Se quita después,
      // en otra sentencia: los dos datos quedan sin marca (hora 0), como los
      // de antes de la v8.
      for (final (dispositivo, estado) in [
        (a, EstadoLectura.terminado),
        (b, EstadoLectura.leyendo),
      ]) {
        await dispositivo.escribir(
          'h1',
          LibrosCompanion(estado: Value(estado)),
        );
        await dispositivo.escribir(
          'h1',
          const LibrosCompanion(marcas: Value('{}')),
        );
        expect((await dispositivo.libro('h1')).marcas, '{}');
      }

      await hastaConverger();
      // Gana el primero que llegó a la nube.
      expect((await a.libro('h1')).estado, EstadoLectura.terminado);
      expect((await b.libro('h1')).estado, EstadoLectura.terminado);
    },
  );

  test('recibir un dato sin marca no lo hace pasar por reciente', () async {
    final c = Dispositivo(carpeta, 'c');
    addTearDown(c.db.close);
    for (final (dispositivo, estado) in [
      (a, EstadoLectura.terminado),
      (b, EstadoLectura.leyendo),
    ]) {
      await insertarLibro(dispositivo.db, 'Dune', hash: 'h1');
      await dispositivo.escribir('h1', LibrosCompanion(estado: Value(estado)));
      await dispositivo.escribir(
        'h1',
        const LibrosCompanion(marcas: Value('{}')),
      );
    }
    // C cambió el estado hace tiempo y todavía no se sincronizó.
    await insertarLibro(c.db, 'Dune', hash: 'h1');
    await c.escribir(
      'h1',
      const LibrosCompanion(
        estado: Value(EstadoLectura.porLeer),
        marcas: Value('{"estado":1000}'),
      ),
    );

    await a.sincronizar(nube);
    await b.sincronizar(nube);
    await b.sincronizar(nube);
    final enB = await b.libro('h1');
    expect(enB.estado, EstadoLectura.terminado);
    expect(enB.marcas, '{}', reason: 'conserva la hora 0 de la nube');

    // El único cambio con hora es el de C, así que gana en todos.
    await c.sincronizar(nube);
    await hastaConverger();
    for (final dispositivo in [a, b, c]) {
      expect((await dispositivo.libro('h1')).estado, EstadoLectura.porLeer);
    }
  });

  test('un libro que B no tiene queda pendiente y no se reenvía', () async {
    await insertarLibro(a.db, 'Solo en A', hash: 'h1');
    await a.escribir('h1', const LibrosCompanion(favorito: Value(true)));
    await a.sincronizar(nube);
    await b.sincronizar(nube);
    expect(await b.repositorio.observarPendientes().first, 1);
    await hastaConverger();

    // Cuando el escaneo de B lo encuentra, se aplica.
    await insertarLibro(b.db, 'Solo en A', hash: 'h1');
    await b.repositorio.aplicarPendientes();
    expect((await b.libro('h1')).favorito, isTrue);
    await hastaConverger();
  });

  test('un período borrado en A desaparece en B', () async {
    await insertarLibro(a.db, 'Dune', hash: 'h1');
    await insertarLibro(b.db, 'Dune', hash: 'h1');
    final idA = (await a.libro('h1')).id;
    await a.db
        .into(a.db.periodosLectura)
        .insert(
          PeriodosLecturaCompanion.insert(
            libroId: idA,
            inicio: DateTime(2026, 10, 1),
            fin: Value(DateTime(2026, 10, 20)),
          ),
        );
    await a.sincronizar(nube);
    await b.sincronizar(nube);
    expect(await b.periodos(), hasLength(1));

    await a.db.delete(a.db.periodosLectura).go();
    await a.sincronizar(nube);
    await b.sincronizar(nube);
    expect(await b.periodos(), isEmpty);
    await hastaConverger();
  });

  test('las colecciones y las metas viajan en el catálogo', () async {
    await insertarLibro(a.db, 'Dune', hash: 'h1');
    await insertarLibro(b.db, 'Dune', hash: 'h1');
    final idA = (await a.libro('h1')).id;
    final coleccion = await a.db
        .into(a.db.colecciones)
        .insert(ColeccionesCompanion.insert(nombre: 'Playa', clave: 'playa'));
    await a.db
        .into(a.db.librosColecciones)
        .insert(
          LibrosColeccionesCompanion.insert(
            libroId: idA,
            coleccionId: coleccion,
          ),
        );
    await a.db
        .into(a.db.metasLectura)
        .insert(
          MetasLecturaCompanion.insert(
            anio: const Value(2026),
            meta: 12,
            actualizadoMs: const Value(5000),
          ),
        );
    await a.sincronizar(nube);
    await b.sincronizar(nube);

    final colecciones = await b.db.select(b.db.colecciones).get();
    expect(colecciones.single.nombre, 'Playa');
    final enColeccion = await b.db.select(b.db.librosColecciones).get();
    expect(enColeccion.single.libroId, (await b.libro('h1')).id);
    expect((await b.db.select(b.db.metasLectura).get()).single.meta, 12);
    await hastaConverger();
  });

  test('con otra cuenta se vuelve a subir todo', () async {
    await insertarLibro(a.db, 'Dune', hash: 'h1');
    await a.escribir('h1', const LibrosCompanion(favorito: Value(true)));
    await a.sincronizar(nube);
    final otraNube = NubeEnMemoria();
    await a.sincronizar(otraNube, uid: 'usuario2');
    expect(otraNube.libros.keys, ['h1']);
    expect(await a.preferencias.leer(ClavesPreferencias.sincUid), 'usuario2');
  });

  group('huellas', () {
    LibroRespaldo libro({
      String? ruta,
      List<String> categorias = const [],
      List<PeriodoRespaldo> periodos = const [],
    }) => LibroRespaldo(
      hash: 'h',
      ruta: ruta,
      nombreArchivo: null,
      titulo: '',
      campos: {
        for (final c in CamposLibro.todos) c: null,
        CamposLibro.favorito: false,
        CamposLibro.quitado: false,
        CamposLibro.categorias: categorias,
        CamposLibro.colecciones: const <String>[],
      },
      marcas: const {},
      ultimaLecturaMs: null,
      progreso: null,
      periodos: periodos,
      anotaciones: const [],
      sesiones: const [],
    );

    PeriodoRespaldo periodo(String uuid) => PeriodoRespaldo(
      uuid: uuid,
      inicioMs: 1,
      finMs: 2,
      esRelectura: false,
      nota: null,
      actualizadoMs: 3,
    );

    test('ignoran la ruta, el orden y las mayúsculas', () {
      expect(
        huellaLibro(
          libro(
            ruta: '/a',
            categorias: ['Ciencia', 'Épica'],
            periodos: [periodo('x'), periodo('y')],
          ),
        ),
        huellaLibro(
          libro(
            ruta: '/b',
            categorias: ['épica', 'ciencia'],
            periodos: [periodo('y'), periodo('x')],
          ),
        ),
      );
    });

    test('cambian si cambia un dato', () {
      expect(
        huellaLibro(libro(categorias: ['Ciencia'])),
        isNot(huellaLibro(libro())),
      );
    });

    test('un libro sin tocar no tiene datos del usuario', () {
      expect(tieneDatosDelUsuario(libro()), isFalse);
      expect(tieneDatosDelUsuario(libro(categorias: ['Ciencia'])), isTrue);
      expect(tieneDatosDelUsuario(libro(periodos: [periodo('x')])), isTrue);
    });
  });
}
