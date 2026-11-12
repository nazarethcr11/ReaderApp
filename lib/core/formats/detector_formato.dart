import 'dart:typed_data';

import 'formato_libro.dart';

/// Detecta el formato de un archivo por su nombre y lo valida con sus
/// primeros bytes ("magic bytes") cuando el formato tiene una firma conocida.
abstract final class DetectorFormato {
  static final _zip = [0x50, 0x4B, 0x03, 0x04];
  static final _zipVacio = [0x50, 0x4B, 0x05, 0x06];
  static final _rar = [0x52, 0x61, 0x72, 0x21, 0x1A, 0x07];
  static final _ole = [0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1, 0x1A, 0xE1];
  static final _pdf = '%PDF-'.codeUnits;
  static final _chm = 'ITSF'.codeUnits;
  static final _mobi = 'BOOKMOBI'.codeUnits;
  static final _palmDoc = 'TEXtREAd'.codeUnits;

  /// Formato según la extensión, sin distinguir mayúsculas.
  /// Reconoce también `.fb2.zip`. Null si no es un formato objetivo.
  static FormatoLibro? porNombre(String nombre) {
    final minusculas = nombre.toLowerCase();
    if (minusculas.endsWith('.fb2.zip')) return FormatoLibro.fb2;
    return FormatoLibro.desdeNombre(minusculas);
  }

  /// Nombre del archivo sin su extensión, como título de reserva.
  static String tituloDesdeNombre(String nombre) {
    if (nombre.toLowerCase().endsWith('.fb2.zip')) {
      return nombre.substring(0, nombre.length - '.fb2.zip'.length);
    }
    final punto = nombre.lastIndexOf('.');
    return punto > 0 ? nombre.substring(0, punto) : nombre;
  }

  /// Comprueba que el contenido corresponde a la extensión.
  ///
  /// Devuelve el formato real (un `.cbr` que en realidad es ZIP se trata como
  /// CBZ, y al revés) o null si el contenido no encaja con ningún formato
  /// compatible con esa extensión.
  static FormatoLibro? validar(FormatoLibro esperado, Uint8List cabecera) {
    if (cabecera.isEmpty) return null;
    return switch (esperado) {
      FormatoLibro.epub ||
      FormatoLibro.docx ||
      FormatoLibro.odt => esZip(cabecera) ? esperado : null,
      FormatoLibro.pdf => _contiene(cabecera, _pdf, 1024) ? esperado : null,
      FormatoLibro.doc => _empieza(cabecera, _ole) ? esperado : null,
      FormatoLibro.mobi || FormatoLibro.azw3 =>
        _empieza(cabecera, _mobi, 60) || _empieza(cabecera, _palmDoc, 60)
            ? esperado
            : null,
      FormatoLibro.chm => _empieza(cabecera, _chm) ? esperado : null,
      // Un FB2 es XML, o un ZIP que lo contiene (.fb2.zip).
      FormatoLibro.fb2 =>
        esZip(cabecera) || _pareceXml(cabecera) ? esperado : null,
      FormatoLibro.cbz || FormatoLibro.cbr =>
        esZip(cabecera)
            ? FormatoLibro.cbz
            : _empieza(cabecera, _rar)
            ? FormatoLibro.cbr
            : null,
      // El texto plano no tiene firma: solo se descarta si parece binario.
      FormatoLibro.txt => _pareceTexto(cabecera) ? esperado : null,
    };
  }

  static bool esZip(Uint8List bytes) =>
      _empieza(bytes, _zip) || _empieza(bytes, _zipVacio);

  static bool _empieza(Uint8List bytes, List<int> firma, [int desde = 0]) {
    if (bytes.length < desde + firma.length) return false;
    for (var i = 0; i < firma.length; i++) {
      if (bytes[desde + i] != firma[i]) return false;
    }
    return true;
  }

  /// Algunos PDF traen bytes sueltos antes de la firma.
  static bool _contiene(Uint8List bytes, List<int> firma, int limite) {
    final fin = (bytes.length < limite ? bytes.length : limite) - firma.length;
    for (var i = 0; i <= fin; i++) {
      if (_empieza(bytes, firma, i)) return true;
    }
    return false;
  }

  static bool _tieneBomUtf16(Uint8List bytes) =>
      bytes.length >= 2 &&
      ((bytes[0] == 0xFF && bytes[1] == 0xFE) ||
          (bytes[0] == 0xFE && bytes[1] == 0xFF));

  static bool _pareceXml(Uint8List bytes) {
    if (_tieneBomUtf16(bytes)) return true;
    var i = _empieza(bytes, [0xEF, 0xBB, 0xBF]) ? 3 : 0;
    // Salta espacios y saltos de línea iniciales.
    while (i < bytes.length && bytes[i] <= 0x20) {
      i++;
    }
    return i < bytes.length && bytes[i] == 0x3C; // '<'
  }

  static bool _pareceTexto(Uint8List bytes) {
    if (_tieneBomUtf16(bytes)) return true;
    final fin = bytes.length < 1024 ? bytes.length : 1024;
    for (var i = 0; i < fin; i++) {
      if (bytes[i] == 0) return false;
    }
    return true;
  }
}
