import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/libro_visible.dart';
import '../../../core/database/preferencias_repository.dart';
import '../../../core/formats/formato_libro.dart';
import '../../../core/formats/mobi.dart';
import '../../library/data/biblioteca_repository.dart';
import '../../seguimiento/data/preferencias_seguimiento.dart';
import '../../seguimiento/domain/servicio_estado_lectura.dart';
import '../data/engines/foliate/foliate_reader_engine.dart';
import '../../../core/storage/plataforma_android.dart';
import '../data/engines/pdf/disposicion_pdf.dart';
import '../data/preferencias_lector.dart';
import 'foliate/lector_foliate.dart';
import 'lector_pendiente_screen.dart';
import 'pdf/lector_pdf.dart';

/// Lo que hace falta saber antes de abrir un libro.
typedef _DatosLector = ({
  Libro libro,

  /// Localizador donde se quedó la lectura; null si nunca se ha abierto.
  String? posicion,

  /// Motivo por el que el archivo no se puede leer; null si se puede.
  String? problemaArchivo,
  bool tieneDrm,
  ModoPdf modoPdf,
  bool recortarPdf,
  ModoTexto modoTexto,
  EstadoAjustes ajustes,
  String directorioFuentes,
});

/// Pantalla de `/reader/:id`. Carga el libro y abre el lector de su formato;
/// los formatos sin lector muestran un aviso.
class LectorScreen extends ConsumerStatefulWidget {
  const LectorScreen({super.key, required this.libroId});

  final int libroId;

  @override
  ConsumerState<LectorScreen> createState() => _LectorScreenState();
}

class _LectorScreenState extends ConsumerState<LectorScreen> {
  late final Future<_DatosLector?> _carga = _cargar();

  Future<_DatosLector?> _cargar() async {
    final repositorio = ref.read(bibliotecaRepositoryProvider);
    final preferencias = ref.read(preferenciasRepositoryProvider);

    final anterior = await repositorio.obtenerLibro(widget.libroId);
    if (anterior == null) return null;
    // Abrir un libro anota la fecha y, con el ajuste activado, lo pasa a
    // "Leyendo" si estaba por leer o sin estado.
    await ref
        .read(servicioEstadoLecturaProvider)
        .registrarApertura(
          anterior.id,
          marcarLeyendo: await ref.read(marcarLeyendoAlAbrirProvider.future),
        );
    // Con el estado ya actualizado: el lector lo usa para saber si preguntar
    // "¿Terminaste el libro?".
    final libro = await repositorio.obtenerLibro(widget.libroId) ?? anterior;

    final problema = await _comprobarArchivo(libro.ruta);
    final existe = problema == null;
    final almacenamiento = await ref
        .read(plataformaProvider)
        .infoAlmacenamiento();
    final esKindle =
        libro.formato == FormatoLibro.mobi ||
        libro.formato == FormatoLibro.azw3;
    final modoPdf = await preferencias.leer(ClavesPreferencias.lectorPdfModo);
    final modoTexto = await preferencias.leer(
      ClavesPreferencias.lectorTextoModo,
    );
    return (
      libro: libro,
      posicion: (await repositorio.obtenerProgreso(libro.id))?.posicion,
      problemaArchivo: problema,
      // Un libro con DRM está cifrado: se avisa en vez de intentar abrirlo.
      tieneDrm:
          existe && esKindle && (leerInfoMobi(libro.ruta)?.tieneDrm ?? false),
      modoPdf: ModoPdf.values.asNameMap()[modoPdf] ?? ModoPdf.pagina,
      recortarPdf: await preferencias.leerBool(
        ClavesPreferencias.lectorPdfRecortar,
      ),
      modoTexto: ModoTexto.values.asNameMap()[modoTexto] ?? ModoTexto.paginado,
      ajustes: await ControlAjustes.cargar(preferencias, libro),
      directorioFuentes: '${almacenamiento.directorioDatos}/fuentes',
    );
  }

  /// Comprueba que el archivo se puede leer antes de entregárselo al motor.
  /// Devuelve el mensaje para el usuario, o null si todo está bien.
  static Future<String?> _comprobarArchivo(String ruta) async {
    const reescanear = 'Vuelve a escanear la biblioteca para actualizarla.';
    try {
      final archivo = File(ruta);
      if (!await archivo.exists()) {
        return 'El archivo ya no está en su sitio: se ha movido, renombrado '
            'o borrado. $reescanear';
      }
      // Leer un byte detecta la falta de permiso, que `exists` no ve.
      final abierto = await archivo.open();
      try {
        if ((await abierto.read(1)).isEmpty) {
          // Típico de una descarga o copia interrumpida.
          return 'El archivo está vacío.';
        }
      } finally {
        await abierto.close();
      }
      return null;
    } on FileSystemException catch (e) {
      // 13 = EACCES, 1 = EPERM.
      final codigo = e.osError?.errorCode;
      if (codigo == 13 || codigo == 1) {
        return 'MiLector no tiene permiso para leer este archivo. Revisa el '
            'permiso de almacenamiento en los ajustes de Android.';
      }
      return 'No se puede leer el archivo. Si está en una tarjeta SD, '
          'comprueba que sigue insertada. $reescanear';
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DatosLector?>(
      future: _carga,
      builder: (context, estado) {
        if (estado.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final datos = estado.data;
        if (estado.hasError || datos == null) {
          return const _Aviso(
            titulo: 'Lector',
            mensaje: 'Este libro ya no está en la biblioteca.',
          );
        }
        final problema = datos.problemaArchivo;
        if (problema != null) {
          return _Aviso(
            titulo: datos.libro.tituloVisible,
            mensaje: '$problema\n\n${datos.libro.ruta}',
          );
        }
        if (datos.tieneDrm) {
          return _Aviso(
            titulo: datos.libro.tituloVisible,
            mensaje:
                'Este libro está protegido con DRM.\n\n'
                'Los libros comprados en tiendas como Kindle suelen ir '
                'cifrados para que solo se abran en la app de la tienda. '
                'MiLector no puede leerlos.',
          );
        }
        return switch (datos.libro.formato) {
          FormatoLibro.pdf => LectorPdf(
            libro: datos.libro,
            posicionInicial: datos.posicion,
            modoInicial: datos.modoPdf,
            recortarInicial: datos.recortarPdf,
            ajustesIniciales: datos.ajustes,
          ),
          FormatoLibro.epub ||
          FormatoLibro.mobi ||
          FormatoLibro.azw3 ||
          FormatoLibro.fb2 => LectorFoliate(
            libro: datos.libro,
            posicionInicial: datos.posicion,
            modoInicial: datos.modoTexto,
            ajustesIniciales: datos.ajustes,
            directorioFuentes: datos.directorioFuentes,
          ),
          _ => LectorPendiente(libro: datos.libro),
        };
      },
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.titulo, required this.mensaje});

  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(mensaje, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
