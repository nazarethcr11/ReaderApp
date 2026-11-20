import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/storage/acceso_almacenamiento.dart';
import '../../../core/storage/plataforma_android.dart';
import '../../respaldo/data/respaldo_repository.dart';
import 'biblioteca_repository.dart';
import 'config_escaneo.dart';
import 'escaner/escaner_isolate.dart';
import 'escaner/extractor_metadatos.dart';
import 'escaner/modelos_escaneo.dart';
import 'portadas_propias.dart';

/// Estado del escaneo que muestra la interfaz.
class EstadoEscaneo {
  const EstadoEscaneo({
    this.enCurso = false,
    this.mensaje = '',
    this.resumen,
    this.error,
  });

  final bool enCurso;

  /// Qué se está haciendo ahora mismo (solo mientras [enCurso]).
  final String mensaje;

  /// Resultado del último escaneo terminado bien.
  final String? resumen;

  /// Motivo por el que falló el último escaneo.
  final String? error;
}

/// Lanza el escaneo en un Isolate, guarda sus resultados en la base de datos
/// y genera después las portadas de los PDF.
class Escaneo extends Notifier<EstadoEscaneo> {
  bool _automaticoHecho = false;

  @override
  EstadoEscaneo build() => const EstadoEscaneo();

  bool get _hayPermiso =>
      ref.read(accesoProvider).value?.permisoConcedido ?? false;

  /// Escaneo automático: una sola vez por ejecución de la app, al abrir la
  /// biblioteca con el permiso concedido.
  Future<void> escanearAlEntrar() async {
    if (_automaticoHecho || !_hayPermiso) return;
    _automaticoHecho = true;
    await escanear();
  }

  Future<void> escanear() async {
    if (state.enCurso || !_hayPermiso) return;
    state = const EstadoEscaneo(enCurso: true, mensaje: 'Preparando escaneo…');
    final repositorio = ref.read(bibliotecaRepositoryProvider);

    try {
      final almacenamiento = await ref
          .read(plataformaProvider)
          .infoAlmacenamiento();
      final config = await ref.read(configEscaneoProvider.future);
      final conocidos = await repositorio.archivosConocidos();
      final directorioPortadas = '${almacenamiento.directorioDatos}/portadas';

      final puerto = ReceivePort();
      await Isolate.spawn(
        ejecutarEscaneo,
        PeticionEscaneo(
          puerto: puerto.sendPort,
          raices: almacenamiento.raices,
          config: config,
          conocidos: conocidos.huellas,
          noDisponibles: conocidos.noDisponibles,
          directorioPortadas: directorioPortadas,
        ),
        onExit: puerto.sendPort,
        onError: puerto.sendPort,
      );

      FinEscaneo? fin;
      String? error;
      await for (final mensaje in puerto) {
        switch (mensaje) {
          case ProgresoEscaneo():
            state = EstadoEscaneo(
              enCurso: true,
              mensaje:
                  '${mensaje.librosEncontrados} libros · '
                  '${mensaje.archivosRevisados} archivos revisados · '
                  '${mensaje.carpeta}',
            );
          case LoteEscaneado():
            await repositorio.guardarEscaneados(mensaje.archivos);
          case FinEscaneo():
            // Se aplica más abajo, solo si no ha habido ningún error.
            fin = mensaje;
          case ErrorEscaneo():
            error = mensaje.mensaje;
          case List<Object?>():
            // Error no capturado en el Isolate: [descripción, traza].
            error = '${mensaje.first}';
          case null:
            // El Isolate terminó (onExit).
            puerto.close();
        }
      }

      if (fin == null || error != null) {
        state = EstadoEscaneo(
          error: 'El escaneo no terminó: ${error ?? 'se interrumpió'}',
        );
        return;
      }

      // Un escaneo fallido o interrumpido no marca nada como no disponible.
      await repositorio.aplicarDisponibilidad(
        desaparecidos: fin.rutasDesaparecidas,
        reaparecidos: fin.rutasReaparecidas,
      );
      // Datos de una copia de seguridad que esperaban a estos libros. Un
      // fallo aquí no invalida el escaneo: se reintentará en el siguiente.
      try {
        await ref.read(respaldoRepositoryProvider).aplicarPendientes();
      } catch (e) {
        debugPrint('Respaldo: no se aplicaron los datos pendientes: $e');
      }
      await _generarPortadasPdf(repositorio, directorioPortadas);
      await _limpiarPortadas(repositorio, directorioPortadas);
      // También las elegidas por el usuario que ya no usa ningún libro
      // (cambiadas o restauradas a la original).
      await _limpiarPortadas(
        repositorio,
        '${almacenamiento.directorioDatos}/${PortadasPropias.carpeta}',
      );
      state = EstadoEscaneo(
        resumen:
            'Escaneo completado: ${fin.librosEncontrados} libros, '
            '${fin.nuevosOModificados} nuevos o modificados, '
            '${fin.rutasDesaparecidas.length} no disponibles.',
      );
    } catch (e) {
      state = EstadoEscaneo(error: 'El escaneo no terminó: $e');
    }
  }

  /// Renderiza la primera página de cada PDF pendiente. Se hace aquí y no en
  /// el Isolate de escaneo porque el motor de PDF es nativo y ya trabaja en
  /// su propio hilo.
  Future<void> _generarPortadasPdf(
    BibliotecaRepository repositorio,
    String directorioPortadas,
  ) async {
    final pendientes = await repositorio.pdfSinPortada();
    for (var i = 0; i < pendientes.length; i++) {
      final libro = pendientes[i];
      state = EstadoEscaneo(
        enCurso: true,
        mensaje: 'Generando portadas de PDF (${i + 1}/${pendientes.length})…',
      );
      String? rutaPortada;
      try {
        final jpeg = await _renderizarPrimeraPagina(libro.ruta);
        if (jpeg != null) {
          rutaPortada =
              '$directorioPortadas/${libro.hashParcial ?? 'pdf-${libro.id}'}.jpg';
          await File(rutaPortada).writeAsBytes(jpeg);
        }
      } catch (_) {
        // PDF cifrado o dañado: se queda con el icono del formato.
        rutaPortada = null;
      }
      await repositorio.guardarPortada(libro.id, rutaPortada);
    }
  }

  Future<Uint8List?> _renderizarPrimeraPagina(String ruta) async {
    final documento = await PdfDocument.openFile(ruta);
    try {
      if (documento.pages.isEmpty) return null;
      final pagina = documento.pages.first;
      const ancho = ExtractorMetadatos.anchoMiniatura;
      final alto = (ancho * pagina.height / pagina.width).round().clamp(
        1,
        ancho * 4,
      );
      final imagen = await pagina.render(
        width: ancho,
        height: alto,
        fullWidth: ancho.toDouble(),
        fullHeight: alto.toDouble(),
      );
      if (imagen == null) return null;
      try {
        // Copia: los píxeles originales se liberan con dispose().
        final pixeles = Uint8List.fromList(imagen.pixels);
        return await compute(codificarMiniaturaBgra, (
          pixeles,
          imagen.width,
          imagen.height,
        ));
      } finally {
        imagen.dispose();
      }
    } finally {
      await documento.dispose();
    }
  }

  /// Borra las miniaturas que ya no pertenecen a ningún libro.
  Future<void> _limpiarPortadas(
    BibliotecaRepository repositorio,
    String directorioPortadas,
  ) async {
    final carpeta = Directory(directorioPortadas);
    if (!await carpeta.exists()) return;
    final enUso = await repositorio.portadasEnUso();
    await for (final entrada in carpeta.list()) {
      if (entrada is File && !enUso.contains(entrada.path)) {
        try {
          await entrada.delete();
        } on FileSystemException {
          // Se volverá a intentar en el siguiente escaneo.
        }
      }
    }
  }
}

final escaneoProvider = NotifierProvider<Escaneo, EstadoEscaneo>(Escaneo.new);
