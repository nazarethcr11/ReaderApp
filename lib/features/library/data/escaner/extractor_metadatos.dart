import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../../../../core/formats/detector_formato.dart';
import '../../../../core/formats/formato_libro.dart';
import '../../../../core/formats/mobi.dart';
import '../../domain/candidatos.dart';

/// Título, autor y portada original de un libro. Cualquier campo puede faltar.
class MetadatosLibro {
  const MetadatosLibro({this.titulo, this.autor, this.portada});

  static const vacio = MetadatosLibro();

  final String? titulo;
  final String? autor;

  /// Imagen de portada tal como viene en el archivo (sin reducir).
  final Uint8List? portada;
}

/// Extrae metadatos de EPUB, FB2, CBZ y PDF. Es Dart puro y síncrono para
/// poder ejecutarse dentro del Isolate de escaneo.
abstract final class ExtractorMetadatos {
  static const anchoMiniatura = 300;

  static const _limiteFb2 = 40 * 1024 * 1024;
  static const _limitePortada = 20 * 1024 * 1024;
  static const _limitePdfCompleto = 8 * 1024 * 1024;
  static const _trozoPdf = 1024 * 1024;
  static const _extensionesImagen = {'jpg', 'jpeg', 'png', 'webp', 'gif'};

  /// Nunca lanza: un archivo dañado devuelve [MetadatosLibro.vacio] y el
  /// escáner usa el nombre del archivo.
  static MetadatosLibro extraer(String ruta, FormatoLibro formato, int tamano) {
    try {
      return switch (formato) {
        FormatoLibro.epub => _epub(ruta),
        FormatoLibro.fb2 => _fb2(ruta, tamano),
        FormatoLibro.cbz => _cbz(ruta),
        FormatoLibro.pdf => _pdf(ruta, tamano),
        FormatoLibro.mobi || FormatoLibro.azw3 => _mobi(ruta),
        _ => MetadatosLibro.vacio,
      };
    } catch (_) {
      // Los archivos mal formados fallan de muchas formas (XML inválido, ZIP
      // truncado, índices fuera de rango); ninguna debe detener el escaneo.
      return MetadatosLibro.vacio;
    }
  }

  /// Reduce la portada a [anchoMiniatura] px de ancho y la codifica en JPEG.
  /// Null si la imagen no se puede decodificar.
  static Uint8List? miniatura(Uint8List original) {
    if (original.length > _limitePortada) return null;
    try {
      final imagen = img.decodeImage(original);
      if (imagen == null) return null;
      final reducida = imagen.width > anchoMiniatura
          ? img.copyResize(
              imagen,
              width: anchoMiniatura,
              interpolation: img.Interpolation.average,
            )
          : imagen;
      return img.encodeJpg(reducida, quality: 82);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------- EPUB

  static MetadatosLibro _epub(String ruta) {
    final entrada = InputFileStream(ruta);
    try {
      final zip = ZipDecoder().decodeStream(entrada);
      final contenedor = _textoDe(zip, 'META-INF/container.xml');
      if (contenedor == null) return MetadatosLibro.vacio;
      final rutaOpf = _primero(
        XmlDocument.parse(contenedor).descendantElements,
        (e) => e.localName == 'rootfile',
      )?.getAttribute('full-path');
      if (rutaOpf == null) return MetadatosLibro.vacio;
      final opf = _textoDe(zip, rutaOpf);
      if (opf == null) return MetadatosLibro.vacio;

      final elementos = XmlDocument.parse(opf).descendantElements.toList();
      String? texto(String etiqueta) => _limpiar(
        _primero(elementos, (e) => e.localName == etiqueta)?.innerText,
      );

      final hrefPortada = _hrefPortadaEpub(elementos);
      Uint8List? portada;
      if (hrefPortada != null) {
        final rutaImagen = p.posix.normalize(
          p.posix.join(p.posix.dirname(rutaOpf), Uri.decodeFull(hrefPortada)),
        );
        portada = _bytesDe(zip, rutaImagen);
      }
      return MetadatosLibro(
        titulo: texto('title'),
        autor: texto('creator'),
        portada: portada,
      );
    } finally {
      entrada.closeSync();
    }
  }

  /// Busca la portada en el manifiesto del OPF, de la forma más fiable a la
  /// menos: EPUB 3, EPUB 2, nombre que contiene "cover", primera imagen.
  static String? _hrefPortadaEpub(List<XmlElement> elementos) {
    final items = elementos.where((e) => e.localName == 'item').toList();
    bool esImagen(XmlElement item) =>
        (item.getAttribute('media-type') ?? '').startsWith('image/');

    final epub3 = _primero(
      items,
      (i) => (i.getAttribute('properties') ?? '')
          .split(' ')
          .contains('cover-image'),
    );
    if (epub3 != null) return epub3.getAttribute('href');

    final idPortada = _primero(
      elementos,
      (e) => e.localName == 'meta' && e.getAttribute('name') == 'cover',
    )?.getAttribute('content');
    if (idPortada != null) {
      final epub2 = _primero(items, (i) => i.getAttribute('id') == idPortada);
      if (epub2 != null && esImagen(epub2)) return epub2.getAttribute('href');
    }

    final porNombre = _primero(
      items,
      (i) =>
          esImagen(i) &&
          ('${i.getAttribute('id')} ${i.getAttribute('href')}')
              .toLowerCase()
              .contains('cover'),
    );
    return (porNombre ?? _primero(items, esImagen))?.getAttribute('href');
  }

  // ----------------------------------------------------------------- FB2

  static MetadatosLibro _fb2(String ruta, int tamano) {
    if (tamano > _limiteFb2) return MetadatosLibro.vacio;
    var bytes = File(ruta).readAsBytesSync();
    if (DetectorFormato.esZip(bytes)) {
      // .fb2.zip: el libro es el primer .fb2 del archivo comprimido.
      final zip = ZipDecoder().decodeBytes(bytes);
      final interno = _primero(
        zip.files,
        (f) => f.name.toLowerCase().endsWith('.fb2'),
      );
      final contenido = interno?.readBytes();
      if (contenido == null) return MetadatosLibro.vacio;
      bytes = contenido;
    }
    return fb2DesdeTexto(decodificarXml(bytes));
  }

  /// Lee título, autor y portada de un FB2 ya decodificado.
  ///
  /// Usa expresiones regulares en lugar de un parser XML porque muchos FB2
  /// reales no son XML válido.
  static MetadatosLibro fb2DesdeTexto(String texto) {
    final info =
        RegExp(
          r'<title-info[^>]*>(.*?)</title-info>',
          dotAll: true,
        ).firstMatch(texto)?.group(1) ??
        '';
    final bloqueAutor = RegExp(
      r'<author[^>]*>(.*?)</author>',
      dotAll: true,
    ).firstMatch(info)?.group(1);

    String? autor;
    if (bloqueAutor != null) {
      final nombre = [
        _etiqueta(bloqueAutor, 'first-name'),
        _etiqueta(bloqueAutor, 'middle-name'),
        _etiqueta(bloqueAutor, 'last-name'),
      ].nonNulls.join(' ');
      autor = nombre.isNotEmpty ? nombre : _etiqueta(bloqueAutor, 'nickname');
    }

    Uint8List? portada;
    final idPortada = RegExp(
      r'''<coverpage>.*?<image[^>]*?href=["']#([^"']+)["']''',
      dotAll: true,
    ).firstMatch(info)?.group(1);
    if (idPortada != null) {
      final base64Portada = RegExp(
        '<binary[^>]*\\bid=["\']${RegExp.escape(idPortada)}["\'][^>]*>'
        '([^<]*)</binary>',
      ).firstMatch(texto)?.group(1);
      if (base64Portada != null) {
        portada = base64.decode(base64Portada.replaceAll(RegExp(r'\s'), ''));
      }
    }
    return MetadatosLibro(
      titulo: _etiqueta(info, 'book-title'),
      autor: autor,
      portada: portada,
    );
  }

  /// Decodifica un XML según la codificación que declara. Admite UTF-8 y
  /// Windows-1251 (habitual en FB2); el resto se lee como Latin-1.
  static String decodificarXml(Uint8List bytes) {
    final inicio = latin1.decode(
      bytes.sublist(0, bytes.length < 200 ? bytes.length : 200),
    );
    final codificacion =
        RegExp(r'''encoding=["']([\w-]+)["']''')
            .firstMatch(inicio)
            ?.group(1)
            ?.toLowerCase() ??
        'utf-8';
    return switch (codificacion) {
      'utf-8' || 'utf8' => utf8.decode(bytes, allowMalformed: true),
      'windows-1251' || 'cp1251' => _decodificarCp1251(bytes),
      _ => latin1.decode(bytes),
    };
  }

  /// Caracteres 0x80–0xBF de Windows-1251. De 0xC0 a 0xFF son el alfabeto
  /// cirílico seguido (U+0410–U+044F).
  static const _cp1251Alto =
      'ЂЃ‚ѓ„…†‡'
      '€‰Љ‹ЊЌЋЏ'
      'ђ‘’“”•–—'
      '�™љ›њќћџ'
      ' ЎўЈ¤Ґ¦§'
      'Ё©Є«¬­®Ї'
      '°±Ііґµ¶·'
      'ё№є»јЅѕї';

  static String _decodificarCp1251(Uint8List bytes) {
    final codigos = Uint16List(bytes.length);
    for (var i = 0; i < bytes.length; i++) {
      final b = bytes[i];
      codigos[i] = b < 0x80
          ? b
          : b < 0xC0
          ? _cp1251Alto.codeUnitAt(b - 0x80)
          : 0x0410 + (b - 0xC0);
    }
    return String.fromCharCodes(codigos);
  }

  /// Texto de la primera etiqueta [nombre], sin etiquetas internas.
  static String? _etiqueta(String texto, String nombre) {
    final contenido = RegExp(
      '<$nombre[^>]*>(.*?)</$nombre>',
      dotAll: true,
    ).firstMatch(texto)?.group(1);
    if (contenido == null) return null;
    return _limpiar(
      contenido
          .replaceAll(RegExp('<[^>]+>'), ' ')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&apos;', "'")
          .replaceAll('&amp;', '&'),
    );
  }

  // ----------------------------------------------------------------- CBZ

  /// La portada de un cómic es su primera imagen por orden alfabético.
  static MetadatosLibro _cbz(String ruta) {
    final entrada = InputFileStream(ruta);
    try {
      final zip = ZipDecoder().decodeStream(entrada);
      final imagenes =
          zip.files.where((f) {
            final nombre = f.name.toLowerCase();
            return !nombre.startsWith('__macosx') &&
                _extensionesImagen.contains(nombre.split('.').last);
          }).toList()..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
      if (imagenes.isEmpty) return MetadatosLibro.vacio;
      return MetadatosLibro(portada: imagenes.first.readBytes());
    } finally {
      entrada.closeSync();
    }
  }

  // ----------------------------------------------------------------- PDF

  /// Solo título y autor: la portada se genera aparte con el motor de PDF.
  static MetadatosLibro _pdf(String ruta, int tamano) {
    final (titulo, autor) = infoPdf(_leerPdf(ruta, tamano));
    return MetadatosLibro(titulo: titulo, autor: autor);
  }

  /// El PDF entero si es pequeño; si no, el principio y el final, donde
  /// suelen estar el diccionario de información, el XMP y el trailer.
  static String _leerPdf(String ruta, int tamano) {
    final archivo = File(ruta).openSync();
    try {
      if (tamano <= _limitePdfCompleto) {
        return latin1.decode(archivo.readSync(tamano));
      }
      final cabeza = latin1.decode(archivo.readSync(_trozoPdf));
      archivo.setPositionSync(tamano - _trozoPdf);
      return '$cabeza\n${latin1.decode(archivo.readSync(_trozoPdf))}';
    } finally {
      archivo.closeSync();
    }
  }

  // ---------------------------------------------------------------- ISBN

  /// ISBN según los metadatos del archivo: en EPUB, `dc:identifier`; en
  /// PDF, un "ISBN …" del diccionario de información o del XMP (si no están
  /// comprimidos). Null si no hay. Nunca lanza.
  static String? isbn(String ruta, FormatoLibro formato) {
    try {
      return switch (formato) {
        FormatoLibro.epub => _isbnEpub(ruta),
        FormatoLibro.pdf => _isbnPdf(ruta),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  static String? _isbnEpub(String ruta) {
    final entrada = InputFileStream(ruta);
    try {
      final zip = ZipDecoder().decodeStream(entrada);
      final contenedor = _textoDe(zip, 'META-INF/container.xml');
      if (contenedor == null) return null;
      final rutaOpf = _primero(
        XmlDocument.parse(contenedor).descendantElements,
        (e) => e.localName == 'rootfile',
      )?.getAttribute('full-path');
      if (rutaOpf == null) return null;
      final opf = _textoDe(zip, rutaOpf);
      if (opf == null) return null;

      final identificadores = XmlDocument.parse(opf).descendantElements
          .where((e) => e.localName == 'identifier' || e.localName == 'source')
          .toList();
      // Primero los que dicen ser ISBN (opf:scheme="ISBN", "urn:isbn:…").
      for (final e in identificadores) {
        final esquema = e.attributes
            .where((a) => a.localName == 'scheme')
            .map((a) => a.value)
            .join();
        final marcado = '$esquema ${e.innerText}'.toLowerCase().contains(
          'isbn',
        );
        if (marcado) {
          if (buscarIsbn(e.innerText) case final isbn?) return isbn;
        }
      }
      // Después, los que solo son números (no un UUID que por azar cuadre).
      for (final e in identificadores) {
        final texto = e.innerText.trim();
        if (RegExp(r'^[\dXx\s-]+$').hasMatch(texto)) {
          if (normalizarIsbn(texto) case final isbn?) return isbn;
        }
      }
      return null;
    } finally {
      entrada.closeSync();
    }
  }

  static String? _isbnPdf(String ruta) {
    final contenido = _leerPdf(ruta, File(ruta).lengthSync());
    final menciones = RegExp(
      r'isbn(?:-1[03])?[\s:=>]*\(?([0-9Xx][0-9Xx\s-]{8,20})',
      caseSensitive: false,
    ).allMatches(contenido);
    for (final mencion in menciones) {
      if (buscarIsbn(mencion.group(1)!) case final isbn?) return isbn;
    }
    return null;
  }

  /// Lee `/Title` y `/Author` del diccionario de información de un PDF.
  ///
  /// Devuelve nulos si el PDF está cifrado o si el diccionario está dentro de
  /// un flujo comprimido (habitual en PDF modernos): no es un error, se usa
  /// el nombre del archivo.
  static (String? titulo, String? autor) infoPdf(String contenido) {
    if (contenido.contains('/Encrypt')) return (null, null);
    final referencia = RegExp(r'/Info\s+(\d+)\s+(\d+)\s+R')
        .allMatches(contenido)
        .lastOrNull;
    if (referencia == null) return (null, null);
    final cabecera = RegExp(
      '(?:^|\\s)${referencia.group(1)}\\s+${referencia.group(2)}\\s+obj',
    ).allMatches(contenido).lastOrNull;
    if (cabecera == null) return (null, null);
    var fin = contenido.indexOf('endobj', cabecera.end);
    if (fin < 0) fin = contenido.length;
    final objeto = contenido.substring(cabecera.end, fin);
    return (
      _limpiar(_cadenaPdf(objeto, 'Title')),
      _limpiar(_cadenaPdf(objeto, 'Author')),
    );
  }

  /// Valor de cadena de [clave] en un diccionario PDF, en forma literal
  /// `(texto)` o hexadecimal `<FEFF…>`.
  static String? _cadenaPdf(String objeto, String clave) {
    final hallazgo = RegExp('/$clave(?![A-Za-z])\\s*').firstMatch(objeto);
    if (hallazgo == null || hallazgo.end >= objeto.length) return null;
    var i = hallazgo.end;
    final bytes = <int>[];

    if (objeto[i] == '(') {
      var profundidad = 1;
      i++;
      while (i < objeto.length && profundidad > 0) {
        final c = objeto.codeUnitAt(i);
        if (c == 0x5C && i + 1 < objeto.length) {
          // Secuencia de escape tras la barra invertida.
          i++;
          final e = objeto.codeUnitAt(i);
          if (e >= 0x30 && e <= 0x37) {
            // Hasta tres dígitos octales.
            var valor = 0;
            var digitos = 0;
            while (digitos < 3 &&
                i < objeto.length &&
                objeto.codeUnitAt(i) >= 0x30 &&
                objeto.codeUnitAt(i) <= 0x37) {
              valor = valor * 8 + (objeto.codeUnitAt(i) - 0x30);
              i++;
              digitos++;
            }
            bytes.add(valor & 0xFF);
            continue;
          }
          final traducido = switch (e) {
            0x6E => 0x0A, // \n
            0x72 => 0x0D, // \r
            0x74 => 0x09, // \t
            0x62 => 0x08, // \b
            0x66 => 0x0C, // \f
            0x0A || 0x0D => -1, // barra al final de línea: continuación
            _ => e,
          };
          if (traducido >= 0) bytes.add(traducido);
        } else if (c == 0x28) {
          profundidad++;
          bytes.add(c);
        } else if (c == 0x29) {
          profundidad--;
          if (profundidad > 0) bytes.add(c);
        } else {
          bytes.add(c);
        }
        i++;
      }
    } else if (objeto[i] == '<' && !objeto.startsWith('<<', i)) {
      final cierre = objeto.indexOf('>', i);
      if (cierre < 0) return null;
      var hex = objeto.substring(i + 1, cierre).replaceAll(RegExp(r'\s'), '');
      if (hex.length.isOdd) hex = '${hex}0';
      for (var j = 0; j < hex.length; j += 2) {
        bytes.add(int.parse(hex.substring(j, j + 2), radix: 16));
      }
    } else {
      return null; // Referencia a otro objeto: no se sigue.
    }

    if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
      // UTF-16 big endian.
      final codigos = <int>[
        for (var j = 2; j + 1 < bytes.length; j += 2)
          (bytes[j] << 8) | bytes[j + 1],
      ];
      return String.fromCharCodes(codigos);
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return utf8.decode(bytes.sublist(3), allowMalformed: true);
    }
    return latin1.decode(bytes);
  }

  // --------------------------------------------------------- MOBI / AZW3

  static MetadatosLibro _mobi(String ruta) {
    final info = leerInfoMobi(ruta);
    if (info == null) return MetadatosLibro.vacio;
    return MetadatosLibro(
      titulo: _limpiar(info.titulo),
      autor: _limpiar(info.autor),
      portada: info.portada,
    );
  }

  // ------------------------------------------------------------- Comunes

  static T? _primero<T>(Iterable<T> elementos, bool Function(T) cumple) {
    for (final elemento in elementos) {
      if (cumple(elemento)) return elemento;
    }
    return null;
  }

  static Uint8List? _bytesDe(Archive zip, String nombre) {
    final archivo =
        zip.find(nombre) ??
        _primero(
          zip.files,
          (f) => f.name.toLowerCase() == nombre.toLowerCase(),
        );
    return archivo?.readBytes();
  }

  static String? _textoDe(Archive zip, String nombre) {
    final bytes = _bytesDe(zip, nombre);
    return bytes == null ? null : utf8.decode(bytes, allowMalformed: true);
  }

  /// Quita caracteres de control y espacios repetidos. Null si queda vacío o
  /// es demasiado largo para ser un título o autor real.
  static String? _limpiar(String? texto) {
    if (texto == null) return null;
    final limpio = texto
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return limpio.isEmpty || limpio.length > 300 ? null : limpio;
  }
}

/// Codifica en JPEG una página de PDF ya renderizada (píxeles BGRA).
/// Función de nivel superior para poder usarla con `compute`.
Uint8List codificarMiniaturaBgra(
  (Uint8List pixeles, int ancho, int alto) datos,
) {
  final (pixeles, ancho, alto) = datos;
  final imagen = img.Image.fromBytes(
    width: ancho,
    height: alto,
    bytes: pixeles.buffer,
    numChannels: 4,
    order: img.ChannelOrder.bgra,
  );
  return img.encodeJpg(imagen, quality: 82);
}
