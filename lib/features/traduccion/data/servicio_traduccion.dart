import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/libro_visible.dart';
import '../../../core/formats/formato_libro.dart';
import '../../../core/utils/formato.dart';
import '../domain/traduccion.dart';
import 'api_traductor.dart';
import 'importador_traduccion.dart';
import 'nube_traduccion.dart';
import 'traducciones_pendientes.dart';

/// El camino de una traducción: subir el EPUB, estimar, crear el trabajo,
/// seguirlo y, al terminar, guardar el resultado en la biblioteca.
class ServicioTraduccion {
  ServicioTraduccion({
    required this.nube,
    required this.api,
    required this.pendientes,
    required this.importador,
    DateTime Function()? reloj,
    String Function()? nombreSubida,
    this.limiteBytes = tamanoMaximoTraduccion,
  }) : _reloj = reloj ?? DateTime.now,
       _nombreSubida = nombreSubida ?? _hexAleatorio;

  final NubeTraduccion nube;
  final ApiTraductor api;
  final TraduccionesPendientes pendientes;
  final ImportadorTraduccion importador;
  final DateTime Function() _reloj;
  final String Function() _nombreSubida;

  /// Tamaño máximo del EPUB (el del servidor; otro en los tests).
  final int limiteBytes;

  /// Comprueba [libro] (EPUB, en el dispositivo, hasta 100 MB) y lo sube a
  /// `uploads/{uid}/…`. Devuelve esa ruta. Lanza [ErrorTraduccion].
  Future<String> subir(
    Libro libro, {
    void Function(double fraccion)? alProgresar,
  }) async {
    if (libro.formato != FormatoLibro.epub) {
      throw ErrorTraduccion(codigoFormato, mensajeDeError(codigoFormato, null));
    }
    final archivo = File(libro.ruta);
    if (!await archivo.exists()) {
      throw const ErrorTraduccion(
        'FILE_NOT_FOUND',
        'No se encontró el archivo del libro en el dispositivo.',
      );
    }
    final tamano = await archivo.length();
    if (tamano > limiteBytes) {
      throw ErrorTraduccion(
        codigoArchivoGrande,
        '${mensajeDeError(codigoArchivoGrande, null)} '
        'Este pesa ${formatearTamano(tamano)}.',
      );
    }
    final uid = await nube.uid();
    if (uid == null) throw ErrorTraduccion.sinSesion;
    final ruta = 'uploads/$uid/${_nombreSubida()}.epub';
    await nube.subir(archivo, ruta, alProgresar: alProgresar);
    return ruta;
  }

  Future<Estimacion> estimar(String rutaStorage, {required bool revisar}) =>
      api.estimar(rutaStorage, revisar: revisar);

  /// Borra el EPUB subido de una traducción que no se llegó a lanzar.
  Future<void> descartarSubida(String rutaStorage) => nube.borrar(rutaStorage);

  /// Crea la traducción y la guarda como pendiente antes de devolverla, para
  /// poder retomarla aunque la app se cierre enseguida.
  Future<TraduccionPendiente> iniciar(
    Libro libro,
    String rutaStorage, {
    required bool revisar,
  }) async {
    final jobId = await api.crear(rutaStorage, revisar: revisar);
    final pendiente = TraduccionPendiente(
      jobId: jobId,
      libroId: libro.id,
      titulo: libro.tituloVisible,
      rutaStorage: rutaStorage,
      creadaMs: _reloj().millisecondsSinceEpoch,
    );
    await pendientes.guardar(pendiente);
    return pendiente;
  }

  Stream<TrabajoTraduccion> seguir(String jobId) => nube.observar(jobId);

  Future<void> cancelar(String jobId) => api.cancelar(jobId);

  /// Descarga la traducción terminada, la guarda en la biblioteca y olvida
  /// la pendiente. Devuelve el id del libro nuevo. Se puede repetir sin
  /// duplicar nada: el archivo se elige una vez y se recuerda, la descarga
  /// se hace a un archivo temporal que solo se renombra al completarse, y un
  /// libro ya registrado no se vuelve a crear. Lanza [ErrorTraduccion].
  Future<int> completar(
    TraduccionPendiente pendiente,
    TrabajoTraduccion trabajo,
  ) async {
    final salida = trabajo.rutaSalida;
    if (salida == null) {
      throw ErrorTraduccion.delServidor('FILE_NOT_FOUND', null);
    }

    // La guardada puede saber ya a qué archivo descargar (de un intento
    // anterior que se cortó); la que llega puede ser la de antes de eso.
    var actual =
        (await pendientes.leer())
            .where((p) => p.jobId == pendiente.jobId)
            .firstOrNull ??
        pendiente;
    if (actual.archivo == null) {
      final archivo = await importador.archivoNuevo(actual.titulo);
      actual = actual.conArchivo(archivo.path);
      await pendientes.guardar(actual);
    }
    final archivo = File(actual.archivo!);
    if (!await archivo.exists()) {
      final parcial = File('${archivo.path}.descarga');
      await parcial.parent.create(recursive: true);
      await nube.descargar(salida, parcial);
      await parcial.rename(archivo.path);
    }
    final libroId = await importador.registrar(archivo, actual.titulo);
    await pendientes.quitar(actual.jobId);
    unawaited(nube.borrar(actual.rutaStorage)); // El original ya no hace falta.
    return libroId;
  }

  /// Olvida una pendiente (fallida o cancelada) y borra su subida.
  Future<void> olvidar(TraduccionPendiente pendiente) async {
    await pendientes.quitar(pendiente.jobId);
    unawaited(nube.borrar(pendiente.rutaStorage));
  }
}

/// 32 caracteres hexadecimales aleatorios (el nombre debe cumplir
/// `[A-Za-z0-9_-]{1,128}.epub`, ver storage.rules).
String _hexAleatorio() {
  final azar = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      azar.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

final apiTraductorProvider = Provider<ApiTraductor>(
  (ref) =>
      ApiTraductorHttp(token: () => ref.read(nubeTraduccionProvider).token()),
);

final servicioTraduccionProvider = Provider<ServicioTraduccion>(
  (ref) => ServicioTraduccion(
    nube: ref.watch(nubeTraduccionProvider),
    api: ref.watch(apiTraductorProvider),
    pendientes: ref.watch(traduccionesPendientesProvider),
    importador: ref.watch(importadorTraduccionProvider),
  ),
);
