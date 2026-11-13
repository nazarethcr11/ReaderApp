import 'dart:ui';

import 'package:book_reader/features/reader/data/engines/pdf/disposicion_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const vertical = Size(300, 450);
  const apaisada = Size(450, 300);
  const vista = Size(360, 720);

  group('calcularDisposicion', () {
    test('modo página: cada página cabe entera y centrada en su ranura', () {
      final d = calcularDisposicion(
        paginas: [vertical, apaisada],
        vista: vista,
        modo: ModoPdf.pagina,
      );

      // La vertical se ajusta al ancho (escala 1,2) y queda centrada en alto.
      expect(d.paginas[0], const Rect.fromLTWH(0, 90, 360, 540));
      // La apaisada (escala 0,8) va en la segunda ranura.
      expect(d.paginas[1], const Rect.fromLTWH(360, 240, 360, 240));
      expect(d.documento, const Size(720, 720));
    });

    test('modo continuo: todas las páginas ocupan el ancho de la vista', () {
      final d = calcularDisposicion(
        paginas: [vertical, apaisada],
        vista: vista,
        modo: ModoPdf.continuo,
      );

      expect(d.paginas[0], const Rect.fromLTWH(0, 0, 360, 540));
      expect(d.paginas[1], const Rect.fromLTWH(0, 548, 360, 240));
      expect(d.documento, const Size(360, 788));
    });

    test('sin tamaño de vista usa el tamaño natural de las páginas', () {
      final d = calcularDisposicion(
        paginas: [vertical, apaisada],
        vista: Size.zero,
        modo: ModoPdf.pagina,
      );

      expect(d.paginas[0], const Rect.fromLTWH(0, 0, 300, 450));
      expect(d.paginas[1], const Rect.fromLTWH(0, 458, 450, 300));
      expect(d.documento, const Size(450, 758));
    });

    test('un documento sin páginas no produce tamaños nulos', () {
      for (final modo in ModoPdf.values) {
        final d = calcularDisposicion(paginas: [], vista: vista, modo: modo);
        expect(d.paginas, isEmpty);
        expect(d.documento.isEmpty, isFalse);
      }
    });
  });
}
