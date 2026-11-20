import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/utils/formato.dart';
import 'package:book_reader/features/reader/data/anotaciones_repository.dart';
import 'package:book_reader/features/reader/domain/ajustes_lectura.dart';
import 'package:flutter_test/flutter_test.dart';

Anotacion anotacion({
  required int id,
  required TipoAnotacion tipo,
  String? texto,
  String? nota,
}) {
  return Anotacion(
    id: id,
    libroId: 1,
    tipo: tipo,
    localizador: 'loc$id',
    texto: texto,
    nota: nota,
    color: null,
    creadaEn: DateTime(2026, 3, 5, 18, 7),
    uuid: 'u$id',
    actualizadoMs: 0,
  );
}

void main() {
  group('AjustesLectura', () {
    test('se guardan y se leen sin perder nada', () {
      const original = AjustesLectura(
        tamanoFuente: 22,
        interlineado: 1.8,
        margen: 9,
        justificar: false,
        sangria: 0,
        espaciadoParrafos: 1,
        fuente: 'dislexia',
        tema: TemaLectura.personalizado,
        fondoPropio: 0xFF102030,
        textoPropio: 0xFFEEDDCC,
        brillo: 0.4,
        luzCalida: 0.6,
        animacion: AnimacionPagina.fundido,
        verHora: false,
        verTiempoCapitulo: true,
        pantallaEncendida: false,
      );
      final leido = AjustesLectura.desdeTexto(original.aTexto());

      expect(leido.aTexto(), original.aTexto());
      expect(leido.fuente, 'dislexia');
      expect(leido.tema, TemaLectura.personalizado);
      expect(leido.brillo, 0.4);
      expect(leido.animacion, AnimacionPagina.fundido);
    });

    test('un texto nulo, dañado o incompleto da valores por defecto', () {
      const base = AjustesLectura();
      expect(AjustesLectura.desdeTexto(null).aTexto(), base.aTexto());
      expect(AjustesLectura.desdeTexto('no es json').aTexto(), base.aTexto());
      expect(AjustesLectura.desdeTexto('[1, 2]').aTexto(), base.aTexto());

      final parcial = AjustesLectura.desdeTexto('{"tamanoFuente": 30}');
      expect(parcial.tamanoFuente, 30);
      expect(parcial.interlineado, base.interlineado);
    });

    test('los colores dependen del tema', () {
      const sepia = AjustesLectura(tema: TemaLectura.sepia);
      expect(sepia.colorFondo, TemaLectura.sepia.fondo);
      expect(sepia.esOscuro, isFalse);

      expect(const AjustesLectura(tema: TemaLectura.negro).esOscuro, isTrue);

      const propio = AjustesLectura(
        tema: TemaLectura.personalizado,
        fondoPropio: 0xFF000033,
        textoPropio: 0xFFFFFFFF,
      );
      expect(propio.colorFondo, 0xFF000033);
      expect(propio.colorTexto, 0xFFFFFFFF);
      expect(propio.esOscuro, isTrue);
    });

    test('copiarCon puede volver el brillo al del sistema', () {
      const conBrillo = AjustesLectura(brillo: 0.7);
      expect(conBrillo.copiarCon(tamanoFuente: 20).brillo, 0.7);
      expect(conBrillo.copiarCon(brillo: null).brillo, isNull);
    });
  });

  group('exportarAnotaciones', () {
    final anotaciones = [
      anotacion(id: 1, tipo: TipoAnotacion.marcador, texto: 'Capítulo 3'),
      anotacion(
        id: 2,
        tipo: TipoAnotacion.subrayado,
        texto: 'En un lugar\n de la Mancha',
        nota: 'El comienzo',
      ),
    ];

    test('en Markdown', () {
      final texto = exportarAnotaciones(
        titulo: 'Don Quijote',
        autor: 'Cervantes',
        anotaciones: anotaciones,
        markdown: true,
      );

      expect(texto, startsWith('# Don Quijote\n*Cervantes*\n'));
      expect(texto, contains('## Marcadores'));
      expect(texto, contains('- Capítulo 3 (05/03/2026 18:07)'));
      expect(texto, contains('> En un lugar de la Mancha'));
      expect(texto, contains('**Nota:** El comienzo'));
    });

    test('en texto plano', () {
      final texto = exportarAnotaciones(
        titulo: 'Don Quijote',
        autor: null,
        anotaciones: anotaciones,
        markdown: false,
      );

      expect(texto, startsWith('Don Quijote\n'));
      expect(texto, contains('MARCADORES:'));
      expect(texto, contains('"En un lugar de la Mancha"'));
      expect(texto, contains('Nota: El comienzo'));
      expect(texto, isNot(contains('#')));
    });

    test('sin anotaciones lo dice', () {
      final texto = exportarAnotaciones(
        titulo: 'Vacío',
        autor: null,
        anotaciones: const [],
        markdown: true,
      );
      expect(texto, contains('Sin anotaciones.'));
    });
  });

  test('formatearDuracion', () {
    expect(formatearDuracion(20), 'menos de 1 min');
    expect(formatearDuracion(12 * 60), '12 min');
    expect(formatearDuracion(2 * 3600 + 5 * 60), '2 h 05 min');
  });
}
