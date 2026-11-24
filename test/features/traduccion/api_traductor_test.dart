import 'dart:convert';
import 'dart:io';

import 'package:book_reader/features/traduccion/data/api_traductor.dart';
import 'package:book_reader/features/traduccion/domain/traduccion.dart';
import 'package:flutter_test/flutter_test.dart';

/// Un servidor HTTP local que responde como epub-translator-api.
void main() {
  late HttpServer servidor;
  late List<({String metodo, Uri uri, String? autorizacion, String cuerpo})>
  recibidas;
  late Future<void> Function(HttpRequest) responder;

  setUp(() async {
    recibidas = [];
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((peticion) async {
      recibidas.add((
        metodo: peticion.method,
        uri: peticion.uri,
        autorizacion: peticion.headers.value(HttpHeaders.authorizationHeader),
        cuerpo: await utf8.decoder.bind(peticion).join(),
      ));
      await responder(peticion);
    });
  });

  tearDown(() => servidor.close(force: true));

  ApiTraductorHttp api() => ApiTraductorHttp(
    base: Uri.parse('http://127.0.0.1:${servidor.port}'),
    token: () async => 'token-de-prueba',
  );

  Future<void> json(HttpRequest peticion, int estado, Object cuerpo) async {
    peticion.response
      ..statusCode = estado
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(cuerpo));
    await peticion.response.close();
  }

  test('estimar envía la ruta, la revisión y el ID token', () async {
    responder = (p) => json(p, 200, {
      'storagePath': 'uploads/u/a.epub',
      'characters': 676,
      'segments': 36,
      'engine': 'google',
      'review': false,
      'freeTierRemaining': 449324,
      'cost_usd': {'total': 0},
    });
    final estimacion = await api().estimar('uploads/u/a.epub', revisar: false);

    final peticion = recibidas.single;
    expect(peticion.metodo, 'GET');
    expect(peticion.uri.path, '/v1/estimate');
    expect(peticion.uri.queryParameters, {
      'storagePath': 'uploads/u/a.epub',
      'review': 'false',
    });
    expect(peticion.autorizacion, 'Bearer token-de-prueba');
    expect(estimacion.caracteres, 676);
    expect(textoCosto(estimacion.costoUsd), 'Gratis');
  });

  test('crear manda el cuerpo en JSON y devuelve el jobId', () async {
    responder = (p) => json(p, 202, {
      'jobId': 'abc123',
      'status': 'queued',
      'engine': 'google',
      'review': true,
    });
    expect(await api().crear('uploads/u/a.epub', revisar: true), 'abc123');
    final peticion = recibidas.single;
    expect(peticion.metodo, 'POST');
    expect(peticion.uri.path, '/v1/jobs');
    expect(jsonDecode(peticion.cuerpo), {
      'storagePath': 'uploads/u/a.epub',
      'review': true,
    });
  });

  test('cancelar llama a /v1/jobs/{id}/cancel', () async {
    responder = (p) => json(p, 202, {'jobId': 'abc', 'pending': true});
    await api().cancelar('abc');
    expect(recibidas.single.uri.path, '/v1/jobs/abc/cancel');
  });

  test('un error de la API se convierte en un mensaje propio', () async {
    responder = (p) => json(p, 422, {
      'error': {'code': 'EPUB_DRM_PROTECTED', 'message': 'EPUB con DRM'},
    });
    await expectLater(
      api().estimar('uploads/u/a.epub', revisar: true),
      throwsA(
        isA<ErrorTraduccion>()
            .having((e) => e.codigo, 'codigo', 'EPUB_DRM_PROTECTED')
            .having((e) => e.mensaje, 'mensaje', contains('DRM')),
      ),
    );
  });

  test('un código desconocido conserva el mensaje del servidor', () async {
    responder = (p) => json(p, 409, {
      'error': {'code': 'NUEVO', 'message': 'Algo nuevo del servidor'},
    });
    await expectLater(
      api().crear('uploads/u/a.epub', revisar: true),
      throwsA(
        isA<ErrorTraduccion>().having(
          (e) => e.mensaje,
          'mensaje',
          'Algo nuevo del servidor',
        ),
      ),
    );
  });

  test('sin servidor: fallo de red', () async {
    final puerto = servidor.port;
    await servidor.close(force: true);
    final sinServidor = ApiTraductorHttp(
      base: Uri.parse('http://127.0.0.1:$puerto'),
      token: () async => 't',
    );
    await expectLater(
      sinServidor.estimar('uploads/u/a.epub', revisar: true),
      throwsA(
        isA<ErrorTraduccion>().having((e) => e.codigo, 'codigo', codigoSinRed),
      ),
    );
  });
}
