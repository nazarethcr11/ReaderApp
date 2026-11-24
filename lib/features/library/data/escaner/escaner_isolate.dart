import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../../../core/formats/detector_formato.dart';
import '../../../../core/formats/formato_libro.dart';
import 'extractor_metadatos.dart';
import 'modelos_escaneo.dart';

/// Punto de entrada del Isolate de escaneo. Recorre las raíces, procesa solo
/// los archivos nuevos o modificados y envía los resultados por
/// [PeticionEscaneo.puerto].
void ejecutarEscaneo(PeticionEscaneo peticion) {
  try {
    _Escaner(peticion).ejecutar();
  } catch (error) {
    peticion.puerto.send(ErrorEscaneo('$error'));
  }
}

/// Separador de rutas: `/` en Android, `\` al probar el escáner en Windows.
final _sep = Platform.pathSeparator;

class _Escaner {
  _Escaner(this.peticion);

  static const _tamanoLote = 10;
  static const _msEntreAvisos = 120;

  final PeticionEscaneo peticion;

  final _vistos = <String>{};
  final _raicesLeidas = <String>[];
  final _lote = <ArchivoEscaneado>[];
  final _reloj = Stopwatch()..start();

  var _revisados = 0;
  var _libros = 0;
  var _nuevos = 0;

  ConfigEscaneo get _config => peticion.config;

  void ejecutar() {
    Directory(peticion.directorioPortadas).createSync(recursive: true);
    for (final raiz in peticion.raices) {
      if (_recorrer(raiz)) _raicesLeidas.add(raiz);
    }
    _enviarLote();

    // Un libro registrado que ya no aparece pasa a "no disponible", pero solo
    // si su raíz se pudo leer: una tarjeta SD extraída no debe vaciar la
    // biblioteca. Los ya marcados conservan la fecha de la primera vez.
    final desaparecidas = [
      for (final ruta in peticion.conocidos.keys)
        if (!_vistos.contains(ruta) &&
            !peticion.noDisponibles.contains(ruta) &&
            _raicesLeidas.any((raiz) => ruta.startsWith('$raiz$_sep')))
          ruta,
    ];
    final reaparecidas = [
      for (final ruta in peticion.noDisponibles)
        if (_vistos.contains(ruta)) ruta,
    ];
    peticion.puerto.send(
      FinEscaneo(
        rutasDesaparecidas: desaparecidas,
        rutasReaparecidas: reaparecidas,
        archivosRevisados: _revisados,
        librosEncontrados: _libros,
        nuevosOModificados: _nuevos,
      ),
    );
  }

  /// Recorre [raiz] en profundidad con una pila propia (sin recursión).
  /// Devuelve false si la raíz no se pudo leer.
  bool _recorrer(String raiz) {
    final pendientes = <Directory>[Directory(raiz)];
    var raizLeida = false;

    while (pendientes.isNotEmpty) {
      final carpeta = pendientes.removeLast();
      final List<FileSystemEntity> entradas;
      try {
        entradas = carpeta.listSync(followLinks: false);
      } on FileSystemException {
        continue; // Sin permiso o desaparecida durante el escaneo.
      }
      final esRaiz = carpeta.path == raiz;
      if (esRaiz) raizLeida = true;

      if (_config.excluirNomedia &&
          !esRaiz &&
          entradas.any((e) => e is File && _nombre(e.path) == '.nomedia')) {
        continue;
      }
      _avisarProgreso(carpeta.path);

      for (final entrada in entradas) {
        final nombre = _nombre(entrada.path);
        if (_config.excluirOcultas && nombre.startsWith('.')) continue;
        if (entrada is Directory) {
          if (_config.excluirAndroid &&
              (entrada.path == '$raiz${_sep}Android${_sep}data' ||
                  entrada.path == '$raiz${_sep}Android${_sep}obb')) {
            continue;
          }
          pendientes.add(entrada);
        } else if (entrada is File) {
          _revisados++;
          _procesar(entrada, nombre);
        }
      }
    }
    return raizLeida;
  }

  void _procesar(File archivo, String nombre) {
    final porNombre = DetectorFormato.porNombre(nombre);
    if (porNombre == null) return;

    try {
      final info = archivo.statSync();
      final tamano = info.size;
      if (tamano <= 0) return;
      if (porNombre == FormatoLibro.txt &&
          _config.ignorarTxtPequenos &&
          tamano < ConfigEscaneo.tamanoMinimoTxt) {
        return;
      }
      final modificadoMs = info.modified.millisecondsSinceEpoch;
      final ruta = archivo.path;

      // Escaneo incremental: mismo tamaño y fecha significa sin cambios.
      final conocido = peticion.conocidos[ruta];
      if (conocido != null &&
          conocido.$1 == tamano &&
          conocido.$2 == modificadoMs) {
        _vistos.add(ruta);
        _libros++;
        return;
      }

      final escaneado = _describir(
        archivo,
        nombre,
        porNombre,
        tamano,
        modificadoMs,
        peticion.directorioPortadas,
      );
      // Null: la extensión no coincide con el contenido.
      if (escaneado == null) return;

      _vistos.add(ruta);
      _libros++;
      _nuevos++;
      _lote.add(escaneado);
      if (_lote.length >= _tamanoLote) _enviarLote();
    } on FileSystemException {
      // Archivo ilegible o borrado mientras se escaneaba: se ignora.
    }
  }

  void _enviarLote() {
    if (_lote.isEmpty) return;
    peticion.puerto.send(LoteEscaneado(List.of(_lote)));
    _lote.clear();
  }

  void _avisarProgreso(String carpeta) {
    if (_reloj.elapsedMilliseconds < _msEntreAvisos) return;
    _reloj.reset();
    peticion.puerto.send(
      ProgresoEscaneo(
        carpeta: carpeta,
        archivosRevisados: _revisados,
        librosEncontrados: _libros,
      ),
    );
  }

  static String _nombre(String ruta) =>
      ruta.substring(ruta.lastIndexOf(_sep) + 1);
}

/// Prepara la fila de un archivo de libro: comprueba el formato por la
/// cabecera, calcula el hash parcial y extrae metadatos y portada (la
/// miniatura va a [directorioPortadas], que debe existir). Null si no es un
/// libro o si el contenido no coincide con la extensión. Lo usan el escáner y
/// la importación de libros traducidos. Lanza [FileSystemException].
ArchivoEscaneado? describirArchivo(
  File archivo, {
  required String directorioPortadas,
}) {
  final nombre = _Escaner._nombre(archivo.path);
  final porNombre = DetectorFormato.porNombre(nombre);
  if (porNombre == null) return null;
  final info = archivo.statSync();
  if (info.size <= 0) return null;
  return _describir(
    archivo,
    nombre,
    porNombre,
    info.size,
    info.modified.millisecondsSinceEpoch,
    directorioPortadas,
  );
}

ArchivoEscaneado? _describir(
  File archivo,
  String nombre,
  FormatoLibro porNombre,
  int tamano,
  int modificadoMs,
  String directorioPortadas,
) {
  final (cabecera, cola) = _leerExtremos(archivo, tamano);
  final formato = DetectorFormato.validar(porNombre, cabecera);
  if (formato == null) return null;

  final ruta = archivo.path;
  final hash = sha1.convert([
    ...cabecera,
    ...cola,
    ...utf8.encode('$tamano'),
  ]).toString();
  final metadatos = ExtractorMetadatos.extraer(ruta, formato, tamano);

  String? rutaPortada;
  final portada = metadatos.portada;
  if (portada != null) {
    final miniatura = ExtractorMetadatos.miniatura(portada);
    if (miniatura != null) {
      rutaPortada = '$directorioPortadas/$hash.jpg';
      File(rutaPortada).writeAsBytesSync(miniatura);
    }
  }

  return ArchivoEscaneado(
    ruta: ruta,
    carpeta: archivo.parent.path,
    nombreArchivo: nombre,
    formato: formato,
    tamano: tamano,
    modificadoMs: modificadoMs,
    hashParcial: hash,
    titulo: metadatos.titulo ?? DetectorFormato.tituloDesdeNombre(nombre),
    autor: metadatos.autor,
    rutaPortada: rutaPortada,
    portadaPendiente: formato == FormatoLibro.pdf,
  );
}

/// Bytes del principio y del final que entran en el hash parcial.
const _tamanoExtremo = 64 * 1024;

/// Primeros y últimos 64 KB. En archivos pequeños la cola queda vacía.
(Uint8List cabecera, Uint8List cola) _leerExtremos(File archivo, int tamano) {
  final acceso = archivo.openSync();
  try {
    final cabecera = acceso.readSync(
      tamano < _tamanoExtremo ? tamano : _tamanoExtremo,
    );
    if (tamano <= _tamanoExtremo) return (cabecera, Uint8List(0));
    final inicioCola = tamano - _tamanoExtremo;
    acceso.setPositionSync(
      inicioCola < _tamanoExtremo ? _tamanoExtremo : inicioCola,
    );
    return (cabecera, acceso.readSync(_tamanoExtremo));
  } finally {
    acceso.closeSync();
  }
}
