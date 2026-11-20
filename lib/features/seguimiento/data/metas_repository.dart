import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

/// Cuántos libros quiere terminar el usuario cada año.
class MetasRepository {
  MetasRepository(this._db);

  final AppDatabase _db;

  /// Meta de [anio], o null si no hay.
  Stream<int?> observar(int anio) {
    return (_db.select(_db.metasLectura)..where((m) => m.anio.equals(anio)))
        .watchSingleOrNull()
        .map((fila) => fila?.meta);
  }

  /// Fija la meta de [anio]; null la quita. Lanza [ArgumentError] si no es
  /// positiva.
  Future<void> guardar(int anio, int? meta) {
    if (meta == null) {
      return (_db.delete(
        _db.metasLectura,
      )..where((m) => m.anio.equals(anio))).go();
    }
    if (meta <= 0) {
      throw ArgumentError.value(meta, 'meta', 'Debe ser mayor que 0');
    }
    return _db
        .into(_db.metasLectura)
        .insertOnConflictUpdate(
          MetasLecturaCompanion.insert(
            anio: Value(anio),
            meta: meta,
            actualizadoMs: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
  }
}

final metasRepositoryProvider = Provider<MetasRepository>(
  (ref) => MetasRepository(ref.watch(appDatabaseProvider)),
);

final metaAnualProvider = StreamProvider.family<int?, int>(
  (ref, anio) => ref.watch(metasRepositoryProvider).observar(anio),
);
