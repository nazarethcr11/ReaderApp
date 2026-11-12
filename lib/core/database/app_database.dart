import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

/// Carpetas que el usuario añadió con el selector del sistema (SAF).
@DataClassName('Carpeta')
class Carpetas extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// URI de árbol (content://…) con permiso de lectura persistente.
  TextColumn get uri => text().unique()();

  TextColumn get nombre => text()();

  DateTimeColumn get anadidaEn => dateTime().withDefault(currentDateAndTime)();
}

/// Ajustes simples en formato clave-valor.
@DataClassName('Preferencia')
class Preferencias extends Table {
  TextColumn get clave => text()();

  TextColumn get valor => text()();

  @override
  Set<Column<Object>> get primaryKey => {clave};
}

/// Base de datos local de MiLector.
///
/// Tras cambiar las tablas hay que regenerar el código con
/// `dart run build_runner build` y subir [schemaVersion] con su migración.
@DriftDatabase(tables: [Carpetas, Preferencias])
class AppDatabase extends _$AppDatabase {
  /// [ejecutor] permite usar una base de datos en memoria en las pruebas.
  AppDatabase([QueryExecutor? ejecutor])
    : super(ejecutor ?? driftDatabase(name: 'milector'));

  @override
  int get schemaVersion => 1;
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
