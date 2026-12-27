import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/plataforma_android.dart';

/// Una petición no se pudo completar: sin conexión, tiempo agotado, servidor
/// caído o límite de peticiones. No es un error para el usuario: quien llama
/// lo trata como "no hay datos por ahora".
class FalloRed implements Exception {
  const FalloRed(this.motivo);

  final String motivo;

  @override
  String toString() => 'FalloRed: $motivo';
}

/// Acceso a servicios web públicos (Open Library, Google Books). Es una
/// interfaz para poder sustituirlo en los tests.
abstract interface class ClienteWeb {
  /// JSON de [uri]; de la caché si se pidió hace poco. Null si el servidor
  /// responde 404. Lanza [FalloRed].
  Future<Object?> json(Uri uri);

  /// Contenido de [uri] sin caché (portadas). Lanza [FalloRed].
  Future<Uint8List> bytes(Uri uri);
}

/// [ClienteWeb] con `dart:io`. Guarda las respuestas JSON en
/// `<datos>/cache_web/` durante [vigencia] para no repetir peticiones.
class ClienteHttp implements ClienteWeb {
  ClienteHttp({
    required this.directorioDatos,
    this.vigencia = const Duration(days: 30),
    this.tiempoMaximo = const Duration(seconds: 15),
  });

  /// Open Library pide que las apps se identifiquen. Sin datos personales.
  static const agente = 'MiLector/1.0 (lector de libros para Android)';

  static const _limiteBytes = 15 * 1024 * 1024;

  /// Carpeta privada de la app; la caché va en `cache_web/` dentro.
  final Future<String> Function() directorioDatos;
  final Duration vigencia;
  final Duration tiempoMaximo;

  /// Nombre del archivo de caché de [uri]. Sin el parámetro `key`: la
  /// clave de API no cambia la respuesta y no debe quedar escrita en disco.
  static String claveCache(Uri uri) {
    final parametros = {...uri.queryParameters}..remove('key');
    final limpia = uri.replace(
      queryParameters: parametros.isEmpty ? null : parametros,
    );
    return sha1.convert(utf8.encode(limpia.toString())).toString();
  }

  /// El código o mensaje si [datos] es una respuesta de error (`{"error":
  /// …}`, como las de Wikidata y Google); null si no lo es.
  static String? errorDeRespuesta(Object? datos) {
    if (datos is! Map || !datos.containsKey('error')) return null;
    return switch (datos['error']) {
      {'code': final Object codigo} => '$codigo',
      final String mensaje => mensaje,
      _ => 'desconocido',
    };
  }

  Future<File> _archivoCache(Uri uri) async =>
      File('${await directorioDatos()}/cache_web/${claveCache(uri)}.json');

  @override
  Future<Object?> json(Uri uri) async {
    final archivo = await _archivoCache(uri);
    try {
      if (await archivo.exists() &&
          DateTime.now().difference(await archivo.lastModified()) < vigencia) {
        final guardado = jsonDecode(await archivo.readAsString());
        // Las versiones anteriores guardaban también los errores.
        if (errorDeRespuesta(guardado) == null) return guardado;
      }
    } on Exception {
      // Caché ilegible: se vuelve a pedir.
    }

    final cuerpo = await _descargar(uri);
    if (cuerpo == null) return null;
    final Object? datos;
    try {
      datos = jsonDecode(utf8.decode(cuerpo));
    } on FormatException {
      throw const FalloRed('Respuesta no válida');
    }
    // Wikidata responde algunos errores con HTTP 200 ("Search is currently
    // too busy"): son pasajeros y no se guardan.
    if (errorDeRespuesta(datos) case final error?) {
      throw FalloRed('Error del servidor: $error');
    }
    try {
      await archivo.parent.create(recursive: true);
      await archivo.writeAsBytes(cuerpo, flush: true);
    } on FileSystemException {
      // Sin caché también funciona.
    }
    return datos;
  }

  @override
  Future<Uint8List> bytes(Uri uri) async {
    final cuerpo = await _descargar(uri);
    if (cuerpo == null) throw const FalloRed('No encontrado');
    return cuerpo;
  }

  /// Null si el servidor responde 404.
  Future<Uint8List?> _descargar(Uri uri) async {
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..userAgent = agente;
    try {
      final peticion = await cliente.getUrl(uri).timeout(tiempoMaximo);
      final respuesta = await peticion.close().timeout(tiempoMaximo);
      if (respuesta.statusCode == HttpStatus.notFound) {
        await respuesta.drain<void>();
        return null;
      }
      if (respuesta.statusCode != HttpStatus.ok) {
        await respuesta.drain<void>();
        throw FalloRed('HTTP ${respuesta.statusCode}');
      }
      final datos = BytesBuilder(copy: false);
      await for (final trozo in respuesta.timeout(tiempoMaximo)) {
        datos.add(trozo);
        if (datos.length > _limiteBytes) {
          throw const FalloRed('Respuesta demasiado grande');
        }
      }
      return datos.takeBytes();
    } on FalloRed {
      rethrow;
    } on SocketException catch (e) {
      throw FalloRed('Sin conexión (${e.message})');
    } on TimeoutException {
      throw const FalloRed('Tiempo agotado');
    } on TlsException catch (e) {
      throw FalloRed('Conexión segura fallida (${e.message})');
    } on HttpException catch (e) {
      throw FalloRed(e.message);
    } finally {
      cliente.close(force: true);
    }
  }
}

final clienteWebProvider = Provider<ClienteWeb>(
  (ref) => ClienteHttp(
    directorioDatos: () async =>
        (await ref.read(plataformaProvider).infoAlmacenamiento())
            .directorioDatos,
  ),
);
