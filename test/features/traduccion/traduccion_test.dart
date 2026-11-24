import 'package:book_reader/features/traduccion/domain/traduccion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('documento jobs/{id}', () {
    test('se lee con sus etapas, avisos y salida', () {
      final trabajo = TrabajoTraduccion.desdeDocumento('job1', {
        'status': 'done',
        'progress': 100,
        'step': 'Listo',
        'engine': 'google',
        'review': true,
        'warnings': [
          'La revisión con Claude se omitió: la cuenta de Anthropic no tiene saldo.',
          '2 segmentos quedaron en inglés.',
        ],
        'outputPath': 'translated/u/job1.epub',
        'stats': {'chars': 676},
      });
      expect(trabajo.etapa, EtapaTraduccion.listo);
      expect(trabajo.terminado, isTrue);
      expect(trabajo.sinRevision, isTrue);
      expect(trabajo.otrosAvisos, ['2 segmentos quedaron en inglés.']);
      expect(trabajo.rutaSalida, 'translated/u/job1.epub');
      expect(trabajo.mensajeError, isNull);
    });

    test('valores raros no rompen la lectura', () {
      final trabajo = TrabajoTraduccion.desdeDocumento('x', {
        'status': 'algo-nuevo',
        'progress': 250.7,
        'warnings': [3, 'ok', null],
      });
      expect(trabajo.etapa, EtapaTraduccion.enCola);
      expect(trabajo.progreso, 100);
      expect(trabajo.avisos, ['ok']);
    });

    test('el recorrido solo incluye "Revisando" si hay revisión', () {
      final conRevision = TrabajoTraduccion.desdeDocumento('a', {
        'review': true,
      });
      final sinRevision = TrabajoTraduccion.desdeDocumento('b', {
        'review': false,
      });
      expect(conRevision.recorrido, contains(EtapaTraduccion.revisando));
      expect(sinRevision.recorrido, isNot(contains(EtapaTraduccion.revisando)));
      expect(sinRevision.recorrido.first, EtapaTraduccion.enCola);
      expect(sinRevision.recorrido.last, EtapaTraduccion.listo);
      expect(sinRevision.recorrido, isNot(contains(EtapaTraduccion.fallido)));
    });

    test('una fallida explica el motivo en español', () {
      final sinSaldo = TrabajoTraduccion.desdeDocumento('c', {
        'status': 'failed',
        'errorCode': 'LLM_CREDITS_EXHAUSTED',
        'error': 'mensaje del servidor',
      });
      expect(sinSaldo.mensajeError, contains('saldo'));
      final cancelada = TrabajoTraduccion.desdeDocumento('d', {
        'status': 'failed',
        'errorCode': 'JOB_CANCELLED',
      });
      expect(cancelada.cancelado, isTrue);
      final desconocida = TrabajoTraduccion.desdeDocumento('e', {
        'status': 'failed',
        'errorCode': 'OTRO',
        'error': 'Lo que dijo el servidor',
      });
      expect(desconocida.mensajeError, 'Lo que dijo el servidor');
    });
  });

  group('lecturas de Firestore', () {
    test('con datos: el trabajo, venga de donde venga', () {
      final datos = {'status': 'translating', 'progress': 23};
      expect(interpretarLectura('j', datos, deCache: true)!.progreso, 23);
      expect(
        interpretarLectura('j', datos, deCache: false)!.etapa,
        EtapaTraduccion.traduciendo,
      );
    });

    test('vacía de la caché (red lenta): se sigue esperando', () {
      expect(interpretarLectura('j', null, deCache: true), isNull);
    });

    test('vacía del servidor: no existe', () {
      expect(
        () => interpretarLectura('j', null, deCache: false),
        throwsA(
          isA<ErrorTraduccion>().having(
            (e) => e.codigo,
            'codigo',
            'JOB_NOT_FOUND',
          ),
        ),
      );
    });
  });

  test('mensajes de los errores que pidió el usuario', () {
    expect(mensajeDeError('EPUB_DRM_PROTECTED', null), contains('DRM'));
    expect(mensajeDeError('EPUB_TOO_LARGE', null), contains('100 MB'));
    expect(mensajeDeError(codigoArchivoGrande, null), contains('100 MB'));
    expect(mensajeDeError('LLM_CREDITS_EXHAUSTED', null), contains('saldo'));
    expect(mensajeDeError(codigoSinRed, null), contains('Sin conexión'));
    expect(mensajeDeError('TOO_MANY_JOBS', null), contains('dos traducciones'));
    expect(mensajeDeError(null, null), 'No se pudo traducir el libro.');
  });

  group('estimación', () {
    test('se lee de la respuesta de /v1/estimate', () {
      final estimacion = Estimacion.desdeJson({
        'characters': 165270,
        'segments': 920,
        'engine': 'google',
        'review': false,
        'freeTierRemaining': 284730,
        'cost_usd': {'google': 0, 'haiku': 0, 'review': 0, 'total': 0},
      });
      expect(estimacion.caracteres, 165270);
      expect(estimacion.motor, 'google');
      expect(estimacion.tramoRestante, 284730);
      expect(textoCosto(estimacion.costoUsd), 'Gratis');
    });

    test('costo, motor y números para el usuario', () {
      expect(textoCosto(0), 'Gratis');
      expect(textoCosto(0.004), 'Menos de 1 centavo de dólar');
      expect(textoCosto(0.0438), '≈ US\$ 0,04');
      expect(textoCosto(1.5), '≈ US\$ 1,50');
      expect(nombreMotor('google'), 'Google Translate');
      expect(nombreMotor('haiku'), 'Claude (Haiku)');
      expect(conMiles(165270), '165.270');
      expect(conMiles(999), '999');
      expect(conMiles(1000000), '1.000.000');
    });
  });
}
