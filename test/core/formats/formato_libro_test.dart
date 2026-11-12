import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FormatoLibro.desdeNombre', () {
    test('reconoce los doce formatos objetivo', () {
      for (final formato in FormatoLibro.values) {
        expect(FormatoLibro.desdeNombre('libro.${formato.extension}'), formato);
      }
      expect(FormatoLibro.values, hasLength(12));
    });

    test('ignora mayúsculas y puntos intermedios', () {
      expect(FormatoLibro.desdeNombre('Mi.Libro.v2.EPUB'), FormatoLibro.epub);
    });

    test('devuelve null si no hay extensión admitida', () {
      expect(FormatoLibro.desdeNombre('notas'), isNull);
      expect(FormatoLibro.desdeNombre('notas.'), isNull);
      expect(FormatoLibro.desdeNombre('foto.jpg'), isNull);
    });
  });
}
