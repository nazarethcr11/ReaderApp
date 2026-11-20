import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

/// Guarda las sesiones de lectura. Las estadísticas se calculan con SQL en
/// `EstadisticasLecturaRepository`.
class EstadisticasRepository {
  EstadisticasRepository(this._db);

  final AppDatabase _db;

  /// Guarda la sesión en curso: la crea si [id] es null y si no actualiza su
  /// tiempo y avance. Devuelve el id de la sesión, para las siguientes
  /// llamadas.
  Future<int> guardarSesion({
    int? id,
    required int libroId,
    required DateTime inicio,
    required int segundos,
    required int unidades,
  }) async {
    if (id == null) {
      return _db
          .into(_db.sesionesLectura)
          .insert(
            SesionesLecturaCompanion.insert(
              libroId: libroId,
              inicio: inicio,
              segundos: segundos,
              unidades: unidades,
            ),
          );
    }
    await (_db.update(
      _db.sesionesLectura,
    )..where((s) => s.id.equals(id))).write(
      SesionesLecturaCompanion(
        segundos: Value(segundos),
        unidades: Value(unidades),
      ),
    );
    return id;
  }

  /// Segundos leídos en total de un libro (suma de sus sesiones).
  Stream<int> observarSegundosDeLibro(int libroId) {
    final total = _db.sesionesLectura.segundos.sum();
    final consulta = _db.selectOnly(_db.sesionesLectura)
      ..addColumns([total])
      ..where(_db.sesionesLectura.libroId.equals(libroId));
    return consulta.watchSingle().map((fila) => fila.read(total) ?? 0);
  }
}

final estadisticasRepositoryProvider = Provider<EstadisticasRepository>(
  (ref) => EstadisticasRepository(ref.watch(appDatabaseProvider)),
);

/// Tiempo total de lectura de un libro, en segundos.
final segundosDeLibroProvider = StreamProvider.family<int, int>(
  (ref, libroId) => ref
      .watch(estadisticasRepositoryProvider)
      .observarSegundosDeLibro(libroId),
);
