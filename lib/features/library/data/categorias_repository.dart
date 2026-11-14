import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/formato.dart';

/// Clave que hace única una categoría (ver [claveNombre]).
String claveCategoria(String nombre) => claveNombre(nombre);

/// Categorías (géneros o temas) y qué libros tiene cada una.
class CategoriasRepository {
  CategoriasRepository(this._db);

  final AppDatabase _db;

  /// Todas, por nombre.
  Stream<List<Categoria>> observar() {
    return (_db.select(
      _db.categorias,
    )..orderBy([(c) => OrderingTerm.asc(c.clave)])).watch();
  }

  Stream<List<Categoria>> observarDeLibro(int libroId) {
    final consulta =
        _db.select(_db.categorias).join([
            innerJoin(
              _db.librosCategorias,
              _db.librosCategorias.categoriaId.equalsExp(_db.categorias.id),
            ),
          ])
          ..where(_db.librosCategorias.libroId.equals(libroId))
          ..orderBy([OrderingTerm.asc(_db.categorias.clave)]);
    return consulta.watch().map(
      (filas) => [for (final f in filas) f.readTable(_db.categorias)],
    );
  }

  /// Id de la categoría con ese nombre (sin distinguir mayúsculas); si no
  /// existe, la crea tal como se escribió. Lanza [ArgumentError] si el
  /// nombre está vacío.
  Future<int> obtenerOCrear(
    String nombre, {
    OrigenCategoria origen = OrigenCategoria.manual,
  }) async {
    final clave = claveCategoria(nombre);
    if (clave.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'No puede estar vacío');
    }
    await _db
        .into(_db.categorias)
        .insert(
          CategoriasCompanion.insert(
            nombre: nombre.trim().replaceAll(RegExp(r'\s+'), ' '),
            clave: clave,
            origen: Value(origen),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final categoria = await (_db.select(
      _db.categorias,
    )..where((c) => c.clave.equals(clave))).getSingle();
    return categoria.id;
  }

  Future<void> asignar(int libroId, int categoriaId, bool dentro) {
    if (dentro) {
      return _db
          .into(_db.librosCategorias)
          .insert(
            LibrosCategoriasCompanion.insert(
              libroId: libroId,
              categoriaId: categoriaId,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    return (_db.delete(_db.librosCategorias)..where(
          (r) => r.libroId.equals(libroId) & r.categoriaId.equals(categoriaId),
        ))
        .go();
  }

  /// Borra la categoría y la quita de todos sus libros.
  Future<void> eliminar(int id) {
    return (_db.delete(_db.categorias)..where((c) => c.id.equals(id))).go();
  }
}

final categoriasRepositoryProvider = Provider<CategoriasRepository>(
  (ref) => CategoriasRepository(ref.watch(appDatabaseProvider)),
);

final categoriasProvider = StreamProvider<List<Categoria>>(
  (ref) => ref.watch(categoriasRepositoryProvider).observar(),
);

final categoriasDeLibroProvider = StreamProvider.family<List<Categoria>, int>(
  (ref, libroId) =>
      ref.watch(categoriasRepositoryProvider).observarDeLibro(libroId),
);
