import 'dart:typed_data';

import 'package:book_reader/core/formats/detector_formato.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cabecera de 128 bytes con [firma] colocada en [desde].
Uint8List cabecera(List<int> firma, {int desde = 0, int relleno = 0x20}) {
  return Uint8List(128)
    ..fillRange(0, 128, relleno)
    ..setAll(desde, firma);
}

void main() {
  final zip = cabecera([0x50, 0x4B, 0x03, 0x04]);
  final rar = cabecera([0x52, 0x61, 0x72, 0x21, 0x1A, 0x07]);
  final texto = cabecera('Hola, esto es texto.'.codeUnits);

  group('DetectorFormato.porNombre', () {
    test('no distingue mayúsculas y reconoce .fb2.zip', () {
      expect(DetectorFormato.porNombre('Libro.EPUB'), FormatoLibro.epub);
      expect(DetectorFormato.porNombre('novela.FB2.ZIP'), FormatoLibro.fb2);
      expect(DetectorFormato.porNombre('fotos.zip'), isNull);
      expect(DetectorFormato.porNombre('foto.jpg'), isNull);
    });

    test('tituloDesdeNombre quita la extensión', () {
      expect(DetectorFormato.tituloDesdeNombre('Mi.libro.epub'), 'Mi.libro');
      expect(DetectorFormato.tituloDesdeNombre('novela.fb2.zip'), 'novela');
    });
  });

  group('DetectorFormato.validar', () {
    test('acepta contenido que corresponde a la extensión', () {
      expect(
        DetectorFormato.validar(FormatoLibro.epub, zip),
        FormatoLibro.epub,
      );
      expect(
        DetectorFormato.validar(
          FormatoLibro.pdf,
          cabecera('%PDF-1.7'.codeUnits),
        ),
        FormatoLibro.pdf,
      );
      expect(
        DetectorFormato.validar(
          FormatoLibro.azw3,
          cabecera('BOOKMOBI'.codeUnits, desde: 60),
        ),
        FormatoLibro.azw3,
      );
      expect(
        DetectorFormato.validar(FormatoLibro.chm, cabecera('ITSF'.codeUnits)),
        FormatoLibro.chm,
      );
      expect(
        DetectorFormato.validar(
          FormatoLibro.fb2,
          cabecera('<?xml version="1.0"?>'.codeUnits),
        ),
        FormatoLibro.fb2,
      );
      expect(DetectorFormato.validar(FormatoLibro.fb2, zip), FormatoLibro.fb2);
      expect(
        DetectorFormato.validar(FormatoLibro.txt, texto),
        FormatoLibro.txt,
      );
    });

    test('rechaza contenido que no corresponde', () {
      expect(DetectorFormato.validar(FormatoLibro.epub, texto), isNull);
      expect(DetectorFormato.validar(FormatoLibro.pdf, texto), isNull);
      expect(DetectorFormato.validar(FormatoLibro.doc, zip), isNull);
      expect(DetectorFormato.validar(FormatoLibro.mobi, texto), isNull);
      expect(DetectorFormato.validar(FormatoLibro.epub, Uint8List(0)), isNull);
    });

    test('un .txt binario se descarta', () {
      expect(
        DetectorFormato.validar(FormatoLibro.txt, cabecera([], relleno: 0)),
        isNull,
      );
    });

    test('los cómics se clasifican por su contenido real', () {
      expect(DetectorFormato.validar(FormatoLibro.cbz, rar), FormatoLibro.cbr);
      expect(DetectorFormato.validar(FormatoLibro.cbr, zip), FormatoLibro.cbz);
      expect(DetectorFormato.validar(FormatoLibro.cbz, texto), isNull);
    });
  });
}
