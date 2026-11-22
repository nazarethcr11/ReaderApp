// Reglas de la sincronización con la nube. Dart puro.
//
// En la nube hay un documento por libro (identificado por su hash parcial)
// con sus datos en el formato de la copia de seguridad, y un documento de
// catálogo con colecciones, categorías, metas y marcas de borrado. Se
// combinan con las mismas reglas que al importar una copia, pero en un
// empate gana la nube: así todos los dispositivos llegan al mismo
// resultado en vez de pisarse por turnos.
//
// Para no subir lo que no cambió, se guarda la "huella" de lo último que
// se vio en la nube de cada libro y se compara con la de los datos locales.
// La huella ignora lo que es propio de cada dispositivo (ruta, nombre del
// archivo, título leído del archivo) y el orden de las listas.

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../core/utils/formato.dart';
import '../../respaldo/domain/respaldo.dart';

/// Los datos del libro tal como se guardan en la nube: sin la ruta, que
/// solo vale en el dispositivo que la escribió.
LibroRespaldo paraLaNube(LibroRespaldo libro) => LibroRespaldo(
  hash: libro.hash,
  ruta: null,
  nombreArchivo: libro.nombreArchivo,
  titulo: libro.titulo,
  campos: libro.campos,
  marcas: libro.marcas,
  ultimaLecturaMs: libro.ultimaLecturaMs,
  progreso: libro.progreso,
  periodos: libro.periodos,
  anotaciones: libro.anotaciones,
  sesiones: libro.sesiones,
);

/// [libro] con otra portada (el formato de [CamposLibro.portada]).
LibroRespaldo conPortada(LibroRespaldo libro, Map<String, Object?>? portada) =>
    LibroRespaldo(
      hash: libro.hash,
      ruta: libro.ruta,
      nombreArchivo: libro.nombreArchivo,
      titulo: libro.titulo,
      campos: {...libro.campos, CamposLibro.portada: portada},
      marcas: libro.marcas,
      ultimaLecturaMs: libro.ultimaLecturaMs,
      progreso: libro.progreso,
      periodos: libro.periodos,
      anotaciones: libro.anotaciones,
      sesiones: libro.sesiones,
    );

/// Si el usuario hizo algo con el libro: los que no, no se suben (una
/// biblioteca grande llenaría la nube de documentos vacíos). La portada no
/// se mira aquí porque no se lee al comparar; ver `Sincronizador`.
bool tieneDatosDelUsuario(LibroRespaldo libro) {
  if (libro.marcas.values.any((ms) => ms != 0) ||
      libro.ultimaLecturaMs != null ||
      libro.progreso != null ||
      libro.periodos.isNotEmpty ||
      libro.anotaciones.isNotEmpty ||
      libro.sesiones.isNotEmpty) {
    return true;
  }
  // Datos de antes de la v8 (sin marca).
  for (final MapEntry(key: campo, :value) in libro.campos.entries) {
    final vacio = switch (value) {
      null || false => true,
      List(isEmpty: true) => true,
      _ => false,
    };
    if (!vacio && campo != CamposLibro.portada) return true;
  }
  return false;
}

/// Lo que queda en la nube al subir [local]: combinado con lo que ya
/// había ([enNube], null si es la primera vez). En un empate gana la nube.
LibroRespaldo combinarParaSubir(
  LibroRespaldo? enNube,
  LibroRespaldo local,
  MapaBorrados borrados,
) =>
    paraLaNube(enNube == null ? local : combinarLibro(enNube, local, borrados));

/// Solo el catálogo de [respaldo]: colecciones, categorías, metas y
/// borrados (sin libros ni ajustes).
Respaldo catalogoDe(Respaldo respaldo) => Respaldo(
  creadoMs: respaldo.creadoMs,
  libros: const [],
  colecciones: respaldo.colecciones,
  categorias: respaldo.categorias,
  metas: respaldo.metas,
  borrados: respaldo.borrados,
  ajustes: const {},
);

/// Combina el catálogo de la nube con el local. En un empate gana la nube.
Respaldo combinarCatalogos(Respaldo nube, Respaldo local) {
  final borrados = unirBorrados(nube.borrados, local.borrados);
  final categorias = <String, CategoriaRespaldo>{
    for (final c in nube.categorias) claveNombre(c.nombre): c,
  };
  for (final c in local.categorias) {
    categorias.putIfAbsent(claveNombre(c.nombre), () => c);
  }
  return Respaldo(
    creadoMs: local.creadoMs,
    libros: const [],
    colecciones: combinarColecciones(
      nube.colecciones,
      local.colecciones,
      borrados,
      claveNombre,
    ),
    categorias: categorias.values.toList(),
    metas: combinarMetas(nube.metas, local.metas, borrados),
    borrados: borrados,
    ajustes: const {},
  );
}

/// Huella de los datos de un libro que se sincronizan. Dos libros con la
/// misma huella no necesitan subirse. La portada cuenta solo por su marca
/// (cambiarla siempre la actualiza), para no tener que leerla.
String huellaLibro(LibroRespaldo libro) {
  final campos = <String, Object?>{};
  for (final campo in CamposLibro.todos) {
    if (campo == CamposLibro.portada) continue;
    final valor = libro.campos[campo];
    campos[campo] = valor is List
        ? ([for (final n in valor) claveNombre(n as String)]..sort())
        : valor;
  }
  final marcas = libro.marcas.entries.where((e) => e.value != 0).toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  return _sha1({
    'campos': campos,
    'marcas': [
      for (final e in marcas) [e.key, e.value],
    ],
    'ultimaLecturaMs': libro.ultimaLecturaMs,
    'progreso': libro.progreso?.toJson(),
    'periodos': _ordenados(libro.periodos, (p) => p.uuid, (p) => p.toJson()),
    'anotaciones': _ordenados(
      libro.anotaciones,
      (a) => a.uuid,
      (a) => a.toJson(),
    ),
    'sesiones': _ordenados(libro.sesiones, (s) => s.uuid, (s) => s.toJson()),
  });
}

/// Huella del catálogo. Las colecciones y categorías cuentan por su clave:
/// el nombre exacto, la fecha de creación y el origen pueden variar entre
/// dispositivos sin que haga falta subir nada.
String huellaCatalogo(Respaldo catalogo) {
  final borrados = [
    for (final MapEntry(key: (tabla, clave), value: ms)
        in catalogo.borrados.entries)
      '$tabla|$clave|$ms',
  ]..sort();
  final metas = [...catalogo.metas]..sort((a, b) => a.anio.compareTo(b.anio));
  return _sha1({
    'colecciones': [for (final c in catalogo.colecciones) claveNombre(c.nombre)]
      ..sort(),
    'categorias': [for (final c in catalogo.categorias) claveNombre(c.nombre)]
      ..sort(),
    'metas': [
      for (final m in metas) [m.anio, m.meta, m.actualizadoMs],
    ],
    'borrados': borrados,
  });
}

List<Object?> _ordenados<T>(
  List<T> lista,
  String Function(T) clave,
  Object? Function(T) json,
) {
  final copia = [...lista]..sort((a, b) => clave(a).compareTo(clave(b)));
  return [for (final e in copia) json(e)];
}

String _sha1(Object datos) =>
    sha1.convert(utf8.encode(jsonEncode(datos))).toString();
