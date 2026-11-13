import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import 'plataforma_android.dart';

/// Carpetas añadidas a mano con el selector del sistema (SAF).
class CarpetasRepository {
  CarpetasRepository(this._db, this._plataforma);

  final AppDatabase _db;
  final PlataformaAndroid _plataforma;

  Stream<List<Carpeta>> observar() {
    final consulta = _db.select(_db.carpetas)
      ..orderBy([(c) => OrderingTerm.asc(c.nombre)]);
    return consulta.watch();
  }

  /// Abre el selector del sistema y guarda la carpeta elegida.
  /// Devuelve false si el usuario cancela.
  Future<bool> elegirYAnadir() async {
    final elegida = await _plataforma.elegirCarpeta();
    if (elegida == null) return false;
    await _db
        .into(_db.carpetas)
        .insert(
          CarpetasCompanion.insert(uri: elegida.uri, nombre: elegida.nombre),
          // Elegir dos veces la misma carpeta no la duplica.
          mode: InsertMode.insertOrIgnore,
        );
    return true;
  }

  /// Quita la carpeta de la app y devuelve su permiso al sistema.
  Future<void> quitar(Carpeta carpeta) async {
    await (_db.delete(
      _db.carpetas,
    )..where((c) => c.id.equals(carpeta.id))).go();
    await _plataforma.liberarCarpeta(carpeta.uri);
  }
}

final carpetasRepositoryProvider = Provider<CarpetasRepository>(
  (ref) => CarpetasRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(plataformaProvider),
  ),
);

final carpetasProvider = StreamProvider<List<Carpeta>>(
  (ref) => ref.watch(carpetasRepositoryProvider).observar(),
);
