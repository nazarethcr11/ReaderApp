import 'dart:convert';
import 'dart:typed_data';

import 'package:book_reader/features/library/data/escaner/extractor_metadatos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  group('FB2', () {
    test('lee título, autor y portada', () {
      final portada = base64.encode([1, 2, 3, 4]);
      final metadatos = ExtractorMetadatos.fb2DesdeTexto('''
<?xml version="1.0" encoding="utf-8"?>
<FictionBook xmlns:l="http://www.w3.org/1999/xlink">
 <description><title-info>
  <author><first-name>Benito</first-name><last-name>Pérez Galdós</last-name></author>
  <book-title>Fortunata &amp; Jacinta</book-title>
  <coverpage><image l:href="#cover.jpg"/></coverpage>
 </title-info></description>
 <body><section><p>Texto</p></section></body>
 <binary id="cover.jpg" content-type="image/jpeg">$portada</binary>
</FictionBook>''');

      expect(metadatos.titulo, 'Fortunata & Jacinta');
      expect(metadatos.autor, 'Benito Pérez Galdós');
      expect(metadatos.portada, [1, 2, 3, 4]);
    });

    test('sin title-info devuelve campos nulos', () {
      final metadatos = ExtractorMetadatos.fb2DesdeTexto('<FictionBook/>');
      expect(metadatos.titulo, isNull);
      expect(metadatos.autor, isNull);
      expect(metadatos.portada, isNull);
    });

    test('decodifica Windows-1251', () {
      final bytes = Uint8List.fromList([
        ...'<?xml version="1.0" encoding="windows-1251"?><a>'.codeUnits,
        0xCF, 0xF0, 0xE8, // "При"
        ...'</a>'.codeUnits,
      ]);
      expect(ExtractorMetadatos.decodificarXml(bytes), contains('<a>При</a>'));
    });
  });

  group('detección de codificación', () {
    Uint8List xml(String declaracion, List<int> cuerpo) =>
        Uint8List.fromList([...declaracion.codeUnits, ...cuerpo]);

    test('UTF-8 declarado', () {
      final bytes = xml(
        '<?xml version="1.0" encoding="UTF-8"?>',
        utf8.encode('<a>Ñandú</a>'),
      );
      expect(ExtractorMetadatos.decodificarXml(bytes), contains('Ñandú'));
    });

    test('sin declaración se asume UTF-8', () {
      final bytes = Uint8List.fromList(utf8.encode('<a>camión</a>'));
      expect(ExtractorMetadatos.decodificarXml(bytes), '<a>camión</a>');
    });

    test('otras codificaciones de un byte se leen como Latin-1', () {
      final bytes = xml(
        '<?xml version="1.0" encoding="ISO-8859-1"?>',
        latin1.encode('<a>señor</a>'),
      );
      expect(ExtractorMetadatos.decodificarXml(bytes), contains('señor'));
    });

    test('UTF-8 mal formado no lanza errores', () {
      final bytes = xml('<?xml version="1.0"?>', [0x3C, 0x61, 0x3E, 0xFF]);
      expect(() => ExtractorMetadatos.decodificarXml(bytes), returnsNormally);
    });
  });

  group('PDF', () {
    test('lee cadenas literales con escapes y hexadecimales UTF-16', () {
      const pdf =
          '1 0 obj\n'
          r'<< /Title (Don Quijote \(parte 1\)) '
          '/Author <FEFF00430065007200760061006E007400650073> >>\n'
          'endobj\n'
          'trailer\n<< /Root 2 0 R /Info 1 0 R >>';
      expect(ExtractorMetadatos.infoPdf(pdf), (
        'Don Quijote (parte 1)',
        'Cervantes',
      ));
    });

    test('un PDF cifrado o sin Info no da metadatos', () {
      expect(ExtractorMetadatos.infoPdf('trailer << /Root 1 0 R >>'), (
        null,
        null,
      ));
      expect(
        ExtractorMetadatos.infoPdf(
          '1 0 obj << /Title (x) >> endobj trailer '
          '<< /Info 1 0 R /Encrypt 3 0 R >>',
        ),
        (null, null),
      );
    });
  });

  group('miniatura', () {
    test('reduce la portada al ancho de miniatura', () {
      final original = img.encodePng(img.Image(width: 600, height: 900));
      final miniatura = ExtractorMetadatos.miniatura(original);

      final decodificada = img.decodeJpg(miniatura!)!;
      expect(decodificada.width, ExtractorMetadatos.anchoMiniatura);
      expect(decodificada.height, 450);
    });

    test('devuelve null si no es una imagen', () {
      expect(
        ExtractorMetadatos.miniatura(Uint8List.fromList([1, 2, 3])),
        isNull,
      );
    });
  });
}
