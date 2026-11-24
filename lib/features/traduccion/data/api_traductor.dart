import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../core/red/cliente_web.dart';
import '../domain/traduccion.dart';

/// URL del servicio en Cloud Run. Se puede cambiar al compilar con
/// `--dart-define=URL_TRADUCTOR=https://…`.
const urlTraductor = String.fromEnvironment(
  'URL_TRADUCTOR',
  defaultValue: 'https://epub-translator-352379937403.us-central1.run.app',
);

/// Las rutas públicas de epub-translator-api. Es una interfaz para poder
/// sustituirla en los tests.
abstract interface class ApiTraductor {
  /// Caracteres, motor y costo de traducir el EPUB ya subido a [rutaStorage].
  /// Lanza [ErrorTraduccion].
  Future<Estimacion> estimar(String rutaStorage, {required bool revisar});

  /// Crea la traducción y devuelve su id. Lanza [ErrorTraduccion].
  Future<String> crear(String rutaStorage, {required bool revisar});

  /// Pide cancelarla. Lanza [ErrorTraduccion].
  Future<void> cancelar(String jobId);
}

/// [ApiTraductor] con `dart:io`. Cada petición lleva el ID token de Firebase
/// (`Authorization: Bearer`), que obtiene [token].
class ApiTraductorHttp implements ApiTraductor {
  ApiTraductorHttp({
    required this.token,
    Uri? base,
    this.tiempoMaximo = const Duration(seconds: 60),
  }) : base = base ?? Uri.parse(urlTraductor);

  final Uri base;
  final Future<String> Function() token;

  /// Crear una traducción lee el libro entero en el servidor: puede tardar.
  final Duration tiempoMaximo;

  @override
  Future<Estimacion> estimar(
    String rutaStorage, {
    required bool revisar,
  }) async {
    final datos = await _pedir(
      'GET',
      '/v1/estimate',
      consulta: {'storagePath': rutaStorage, 'review': '$revisar'},
    );
    return Estimacion.desdeJson(datos);
  }

  @override
  Future<String> crear(String rutaStorage, {required bool revisar}) async {
    final datos = await _pedir(
      'POST',
      '/v1/jobs',
      cuerpo: {'storagePath': rutaStorage, 'review': revisar},
    );
    final id = datos['jobId'];
    if (id is! String || id.isEmpty) throw _respuestaRara;
    return id;
  }

  @override
  Future<void> cancelar(String jobId) async {
    await _pedir('POST', '/v1/jobs/${Uri.encodeComponent(jobId)}/cancel');
  }

  static const _respuestaRara = ErrorTraduccion(
    'RESPUESTA',
    'El servicio de traducción respondió algo inesperado.',
  );

  Future<Map<String, Object?>> _pedir(
    String metodo,
    String ruta, {
    Map<String, String>? consulta,
    Object? cuerpo,
  }) async {
    final autorizacion = 'Bearer ${await token()}';
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      ..userAgent = ClienteHttp.agente;
    try {
      final uri = base.replace(path: ruta, queryParameters: consulta);
      final peticion = await cliente.openUrl(metodo, uri).timeout(tiempoMaximo);
      peticion.headers.set(HttpHeaders.authorizationHeader, autorizacion);
      if (cuerpo != null) {
        peticion.headers.contentType = ContentType.json;
        peticion.write(jsonEncode(cuerpo));
      }
      final respuesta = await peticion.close().timeout(tiempoMaximo);
      final texto = await respuesta
          .transform(utf8.decoder)
          .join()
          .timeout(tiempoMaximo);
      final Object? datos = texto.isEmpty ? null : jsonDecode(texto);
      if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
        return datos is Map<String, Object?> ? datos : const {};
      }
      // Errores de la API: {"error": {"code": ..., "message": ...}}.
      final error = datos is Map ? datos['error'] : null;
      throw ErrorTraduccion.delServidor(
        error is Map ? error['code'] as String? : null,
        error is Map
            ? error['message'] as String?
            : 'El servicio de traducción respondió con un error '
                  '(${respuesta.statusCode}).',
      );
    } on ErrorTraduccion {
      rethrow;
    } on SocketException {
      throw ErrorTraduccion.sinRed;
    } on TimeoutException {
      throw ErrorTraduccion.sinRed;
    } on TlsException {
      throw ErrorTraduccion.sinRed;
    } on HttpException {
      throw ErrorTraduccion.sinRed;
    } on FormatException {
      throw _respuestaRara;
    } finally {
      cliente.close(force: true);
    }
  }
}
