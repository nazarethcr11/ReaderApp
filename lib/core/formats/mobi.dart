import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Datos de la cabecera de un archivo MOBI o AZW3 (KF8).
class InfoMobi {
  const InfoMobi({
    this.titulo,
    this.autor,
    this.portada,
    this.tieneDrm = false,
  });

  final String? titulo;
  final String? autor;

  /// Imagen de portada tal como viene en el archivo.
  final Uint8List? portada;

  /// El texto está cifrado (DRM de Amazon o Mobipocket) y no se puede leer.
  final bool tieneDrm;
}

/// Lee la cabecera de un MOBI/AZW3: título, autor, portada y si tiene DRM.
///
/// Solo lee la tabla de registros, el primer registro y, si existe, el de la
/// portada; nunca el libro entero. Devuelve null si el archivo no tiene la
/// estructura esperada.
///
/// Formato (todos los números en big endian):
/// - Cabecera PalmDB: firma `BOOKMOBI` en el byte 60 y número de registros en
///   el 76, seguida de la tabla con el desplazamiento de cada registro.
/// - Registro 0: cabecera PalmDOC (cifrado en el byte 12), cabecera `MOBI` y,
///   opcionalmente, bloque `EXTH` con los metadatos.
InfoMobi? leerInfoMobi(String ruta) {
  final RandomAccessFile archivo;
  try {
    archivo = File(ruta).openSync();
  } on FileSystemException {
    return null;
  }
  try {
    return _leer(archivo);
  } on FileSystemException {
    return null;
  } on RangeError {
    return null; // Archivo truncado o con desplazamientos incoherentes.
  } finally {
    archivo.closeSync();
  }
}

const _sinValor = 0xFFFFFFFF;
const _limitePortada = 20 * 1024 * 1024;

int _u16(Uint8List b, int i) => (b[i] << 8) | b[i + 1];

int _u32(Uint8List b, int i) =>
    (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];

bool _esFirma(Uint8List b, int desde, String firma) {
  if (b.length < desde + firma.length) return false;
  for (var i = 0; i < firma.length; i++) {
    if (b[desde + i] != firma.codeUnitAt(i)) return false;
  }
  return true;
}

InfoMobi? _leer(RandomAccessFile archivo) {
  final tamano = archivo.lengthSync();
  final cabecera = archivo.readSync(78);
  if (!_esFirma(cabecera, 60, 'BOOKMOBI')) return null;
  final numRegistros = _u16(cabecera, 76);
  if (numRegistros == 0) return null;
  final tabla = archivo.readSync(numRegistros * 8);
  if (tabla.length < numRegistros * 8) return null;

  Uint8List registro(int indice) {
    final inicio = _u32(tabla, indice * 8);
    final fin = indice + 1 < numRegistros
        ? _u32(tabla, (indice + 1) * 8)
        : tamano;
    if (fin <= inicio || fin > tamano) return Uint8List(0);
    archivo.setPositionSync(inicio);
    return archivo.readSync(fin - inicio);
  }

  final r0 = registro(0);
  if (r0.length < 16) return null;
  // 0 = sin cifrar, 1 = Mobipocket antiguo, 2 = DRM de Mobipocket/Amazon.
  final tieneDrm = _u16(r0, 12) != 0;
  if (!_esFirma(r0, 16, 'MOBI') || r0.length < 132) {
    return InfoMobi(tieneDrm: tieneDrm);
  }

  final largoCabecera = _u32(r0, 20);
  final utf8Declarado = _u32(r0, 28) == 65001;
  String texto(Uint8List bytes) => utf8Declarado
      ? utf8.decode(bytes, allowMalformed: true)
      : latin1.decode(bytes);

  // Nombre completo del libro, guardado al final del registro 0.
  String? titulo;
  final inicioNombre = _u32(r0, 84);
  final largoNombre = _u32(r0, 88);
  if (largoNombre > 0 && inicioNombre + largoNombre <= r0.length) {
    titulo = texto(r0.sublist(inicioNombre, inicioNombre + largoNombre));
  }

  final primeraImagen = _u32(r0, 108);
  String? autor;
  int? indicePortada;

  final inicioExth = 16 + largoCabecera;
  final tieneExth = (_u32(r0, 128) & 0x40) != 0;
  if (tieneExth && _esFirma(r0, inicioExth, 'EXTH')) {
    final numEntradas = _u32(r0, inicioExth + 8);
    var p = inicioExth + 12;
    for (var i = 0; i < numEntradas && p + 8 <= r0.length; i++) {
      final tipo = _u32(r0, p);
      final largo = _u32(r0, p + 4);
      if (largo < 8 || p + largo > r0.length) break;
      final datos = r0.sublist(p + 8, p + largo);
      switch (tipo) {
        case 100: // Autor.
          autor ??= texto(datos);
        case 503: // Título actualizado: es más fiable que el nombre completo.
          titulo = texto(datos);
        case 201: // Posición de la portada entre las imágenes.
          if (datos.length >= 4 && _u32(datos, 0) != _sinValor) {
            indicePortada = _u32(datos, 0);
          }
      }
      p += largo;
    }
  }

  Uint8List? portada;
  if (indicePortada != null && primeraImagen != _sinValor) {
    final indice = primeraImagen + indicePortada;
    if (indice < numRegistros) {
      final imagen = registro(indice);
      if (imagen.isNotEmpty && imagen.length < _limitePortada) portada = imagen;
    }
  }

  String? limpio(String? valor) {
    final recortado = valor?.replaceAll('\u0000', '').trim();
    return recortado == null || recortado.isEmpty ? null : recortado;
  }

  return InfoMobi(
    titulo: limpio(titulo),
    autor: limpio(autor),
    portada: portada,
    tieneDrm: tieneDrm,
  );
}
