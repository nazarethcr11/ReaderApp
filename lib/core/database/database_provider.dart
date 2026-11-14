import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'funciones_sql.dart';

/// Base de datos de la app, en el archivo `milector.sqlite`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(
    driftDatabase(
      name: 'milector',
      native: DriftNativeOptions(
        // Funciones de Dart para las consultas (ver funciones_sql.dart).
        setup: (db) => db.createFunction(
          functionName: funcionNormalizar,
          function: normalizarSql,
          deterministic: true,
        ),
      ),
    ),
  );
  ref.onDispose(db.close);
  return db;
});
