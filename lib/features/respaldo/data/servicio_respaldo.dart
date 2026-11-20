import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/plataforma_android.dart';
import '../domain/respaldo.dart';
import 'respaldo_repository.dart';

/// Pasa la copia a JSON en otro isolate (con portadas puede ocupar varios
/// MB). El cierre se crea aquí, en una función de nivel superior, para que
/// no arrastre ningún objeto de quien la llama.
Future<String> codificarRespaldo(Respaldo respaldo) =>
    Isolate.run(() => jsonEncode(respaldo.toJson()));

/// Lee una copia desde su JSON en otro isolate. Lanza [RespaldoInvalido].
Future<Respaldo> decodificarRespaldo(String texto) => Isolate.run(() {
  final Object? json;
  try {
    json = jsonDecode(texto);
  } on FormatException {
    throw const RespaldoInvalido(
      'El archivo no es una copia de seguridad de MiLector.',
    );
  }
  return Respaldo.fromJson(json);
});

/// Nombre que se propone al guardar: `milector-respaldo-2026-11-20.json`.
String nombreArchivoRespaldo(DateTime fecha) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return 'milector-respaldo-${fecha.year}-${dos(fecha.month)}-'
      '${dos(fecha.day)}.json';
}

/// Exportar e importar la copia de seguridad en un archivo que el usuario
/// elige con el selector del sistema.
class ServicioRespaldo {
  ServicioRespaldo(this._repositorio, this._plataforma);

  final RespaldoRepository _repositorio;
  final PlataformaAndroid _plataforma;

  /// Crea la copia y deja elegir dónde guardarla. Devuelve cuántos libros
  /// lleva, o null si el usuario canceló.
  Future<int?> exportar() async {
    final respaldo = await _repositorio.crearRespaldo();
    final texto = await codificarRespaldo(respaldo);
    final directorio = (await _plataforma.infoAlmacenamiento()).directorioDatos;
    final temporal = File('$directorio/respaldo_salida.json');
    try {
      await temporal.writeAsString(texto, flush: true);
      final guardado = await _plataforma.guardarDocumento(
        ruta: temporal.path,
        nombre: nombreArchivoRespaldo(DateTime.now()),
      );
      return guardado ? respaldo.libros.length : null;
    } finally {
      if (await temporal.exists()) await temporal.delete();
    }
  }

  /// Deja elegir un archivo y lo lee. Devuelve null si el usuario canceló;
  /// lanza [RespaldoInvalido] si no es una copia válida.
  Future<Respaldo?> leerArchivo() async {
    final ruta = await _plataforma.abrirDocumento();
    if (ruta == null) return null;
    final archivo = File(ruta);
    try {
      final String texto;
      try {
        texto = await archivo.readAsString();
      } on FileSystemException {
        throw const RespaldoInvalido('No se pudo leer el archivo.');
      } on FormatException {
        // No es texto UTF-8.
        throw const RespaldoInvalido(
          'El archivo no es una copia de seguridad de MiLector.',
        );
      }
      return await decodificarRespaldo(texto);
    } finally {
      if (await archivo.exists()) await archivo.delete();
    }
  }
}

final servicioRespaldoProvider = Provider<ServicioRespaldo>(
  (ref) => ServicioRespaldo(
    ref.watch(respaldoRepositoryProvider),
    ref.watch(plataformaProvider),
  ),
);
