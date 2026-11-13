import 'dart:typed_data';
import 'dart:ui';

import 'package:book_reader/features/reader/data/engines/pdf/recorte_margenes.dart';
import 'package:flutter_test/flutter_test.dart';

/// Imagen BGRA blanca de 100×100 con un bloque negro en [bloque] (píxeles).
Uint8List imagen({Rect? bloque}) {
  final bytes = Uint8List(100 * 100 * 4)..fillRange(0, 100 * 100 * 4, 255);
  if (bloque != null) {
    for (var y = bloque.top.toInt(); y < bloque.bottom; y++) {
      for (var x = bloque.left.toInt(); x < bloque.right; x++) {
        final i = (y * 100 + x) * 4;
        bytes[i] = bytes[i + 1] = bytes[i + 2] = 0;
      }
    }
  }
  return bytes;
}

void main() {
  group('detectarContenido', () {
    test('devuelve la zona con contenido más una holgura', () {
      final contenido = detectarContenido(
        imagen(bloque: const Rect.fromLTRB(20, 10, 80, 90)),
        100,
        100,
      )!;

      expect(contenido.left, closeTo(0.185, 1e-9));
      expect(contenido.top, closeTo(0.085, 1e-9));
      expect(contenido.right, closeTo(0.815, 1e-9));
      expect(contenido.bottom, closeTo(0.915, 1e-9));
    });

    test('una página en blanco no se recorta', () {
      expect(detectarContenido(imagen(), 100, 100), isNull);
    });

    test('una página sin márgenes no se recorta', () {
      expect(
        detectarContenido(
          imagen(bloque: const Rect.fromLTRB(0, 0, 100, 100)),
          100,
          100,
        ),
        isNull,
      );
    });

    test('datos incompletos no provocan errores', () {
      expect(detectarContenido(Uint8List(10), 100, 100), isNull);
      expect(detectarContenido(Uint8List(0), 0, 0), isNull);
    });
  });
}
