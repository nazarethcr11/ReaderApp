import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/funciones_sql.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Base de datos en memoria con las mismas funciones SQL que la de la app
/// (ver `database_provider.dart`).
AppDatabase baseDePrueba() => AppDatabase(
  NativeDatabase.memory(
    setup: (db) => db.createFunction(
      functionName: funcionNormalizar,
      function: normalizarSql,
      deterministic: true,
    ),
  ),
);

var _siguiente = 0;

/// Inserta un libro con valores por defecto razonables y devuelve su id.
Future<int> insertarLibro(
  AppDatabase db,
  String titulo, {
  String? autor,
  FormatoLibro formato = FormatoLibro.epub,
  DateTime? anadido,
  int modificadoMs = 0,
  DateTime? ultimaLectura,
  String? tituloPersonalizado,
  String? autorPersonalizado,
  bool quitado = false,
  DateTime? noDisponible,
  String? hash,
  int tamano = 1024,
  String? archivo,
}) {
  _siguiente++;
  final nombre = archivo ?? 'libro$_siguiente.${formato.extension}';
  return db
      .into(db.libros)
      .insert(
        LibrosCompanion.insert(
          ruta: '/libros/$_siguiente/$nombre',
          carpeta: '/libros/$_siguiente',
          nombreArchivo: nombre,
          formato: formato,
          tamano: tamano,
          modificadoMs: modificadoMs,
          titulo: titulo,
          autor: Value(autor),
          anadidoEn: Value(anadido ?? DateTime(2026, 1, 1)),
          ultimaLectura: Value(ultimaLectura),
          tituloPersonalizado: Value(tituloPersonalizado),
          autorPersonalizado: Value(autorPersonalizado),
          quitado: Value(quitado),
          noDisponibleDesde: Value(noDisponible),
          hashParcial: Value(hash),
        ),
      );
}
