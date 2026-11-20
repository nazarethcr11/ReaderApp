import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/reglas_seguimiento.dart';

/// Resultado de guardar un período: su id y los otros períodos del mismo
/// libro con los que se solapa. Solapar no impide guardar; la interfaz
/// avisa.
typedef PeriodoGuardado = ({int id, List<PeriodoLectura> solapados});

/// Alta, edición y borrado manual de los períodos de lectura. Los períodos
/// automáticos (al cambiar el estado) los crea `ServicioEstadoLectura`.
class PeriodosRepository {
  PeriodosRepository(this._db);

  final AppDatabase _db;

  /// Períodos de un libro, del más reciente al más antiguo.
  Stream<List<PeriodoLectura>> observar(int libroId) {
    return (_db.select(_db.periodosLectura)
          ..where((p) => p.libroId.equals(libroId))
          ..orderBy([(p) => OrderingTerm.desc(p.inicio)]))
        .watch();
  }

  /// Comprueba fechas y que no haya otro período abierto. Lanza
  /// [PeriodoInvalido]; si todo está bien, devuelve los solapes.
  Future<List<PeriodoLectura>> _validar({
    required int libroId,
    required DateTime inicio,
    required DateTime? fin,
    int? excepto,
  }) async {
    final error = validarPeriodo(inicio, fin);
    if (error != null) throw PeriodoInvalido(error);

    final otros =
        await (_db.select(_db.periodosLectura)..where(
              (p) =>
                  p.libroId.equals(libroId) &
                  (excepto == null
                      ? const Constant(true)
                      : p.id.equals(excepto).not()),
            ))
            .get();
    if (fin == null && otros.any((p) => p.fin == null)) {
      throw const PeriodoInvalido(
        'Este libro ya tiene un período en curso. Ciérralo antes de abrir '
        'otro.',
      );
    }
    final nuevo = (inicio: inicio, fin: fin);
    return [
      for (final p in otros)
        if (seSolapan(nuevo, (inicio: p.inicio, fin: p.fin))) p,
    ];
  }

  Future<PeriodoGuardado> crear({
    required int libroId,
    required DateTime inicio,
    DateTime? fin,
    bool esRelectura = false,
    String? nota,
  }) {
    return _db.transaction(() async {
      final solapados = await _validar(
        libroId: libroId,
        inicio: inicio,
        fin: fin,
      );
      final id = await _db
          .into(_db.periodosLectura)
          .insert(
            PeriodosLecturaCompanion.insert(
              libroId: libroId,
              inicio: inicio,
              fin: Value(fin),
              esRelectura: Value(esRelectura),
              nota: Value(_limpiar(nota)),
            ),
          );
      return (id: id, solapados: solapados);
    });
  }

  /// Sustituye fechas, relectura y nota del período [id].
  Future<PeriodoGuardado> editar(
    int id, {
    required DateTime inicio,
    required DateTime? fin,
    required bool esRelectura,
    required String? nota,
  }) {
    return _db.transaction(() async {
      final actual = await (_db.select(
        _db.periodosLectura,
      )..where((p) => p.id.equals(id))).getSingle();
      final solapados = await _validar(
        libroId: actual.libroId,
        inicio: inicio,
        fin: fin,
        excepto: id,
      );
      await (_db.update(
        _db.periodosLectura,
      )..where((p) => p.id.equals(id))).write(
        PeriodosLecturaCompanion(
          inicio: Value(inicio),
          fin: Value(fin),
          esRelectura: Value(esRelectura),
          nota: Value(_limpiar(nota)),
        ),
      );
      return (id: id, solapados: solapados);
    });
  }

  Future<void> eliminar(int id) {
    return (_db.delete(
      _db.periodosLectura,
    )..where((p) => p.id.equals(id))).go();
  }

  /// Vuelve a poner un período borrado tal como era (mismo id y uuid), para
  /// deshacer [eliminar]. La hora de cambio es la de ahora: así la
  /// reposición gana al borrado en un respaldo o en otro dispositivo.
  Future<void> reponer(PeriodoLectura periodo) {
    return _db
        .into(_db.periodosLectura)
        .insert(
          periodo.copyWith(
            actualizadoMs: DateTime.now().millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  static String? _limpiar(String? texto) {
    final limpio = texto?.trim();
    return limpio == null || limpio.isEmpty ? null : limpio;
  }
}

final periodosRepositoryProvider = Provider<PeriodosRepository>(
  (ref) => PeriodosRepository(ref.watch(appDatabaseProvider)),
);

final periodosProvider = StreamProvider.family<List<PeriodoLectura>, int>(
  (ref, libroId) => ref.watch(periodosRepositoryProvider).observar(libroId),
);
