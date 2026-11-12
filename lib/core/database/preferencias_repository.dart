import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Claves usadas en la tabla de preferencias.
abstract final class ClavesPreferencias {
  static const onboardingCompletado = 'onboarding_completado';
  static const soloCarpetas = 'solo_carpetas';
  static const modoTema = 'modo_tema';
}

/// Lectura y escritura de ajustes clave-valor.
class PreferenciasRepository {
  PreferenciasRepository(this._db);

  final AppDatabase _db;

  Future<String?> leer(String clave) async {
    final consulta = _db.select(_db.preferencias)
      ..where((p) => p.clave.equals(clave));
    final fila = await consulta.getSingleOrNull();
    return fila?.valor;
  }

  Future<bool> leerBool(String clave) async => await leer(clave) == 'true';

  Future<void> guardar(String clave, String valor) {
    return _db
        .into(_db.preferencias)
        .insertOnConflictUpdate(
          PreferenciasCompanion.insert(clave: clave, valor: valor),
        );
  }

  Future<void> guardarBool(String clave, bool valor) =>
      guardar(clave, valor.toString());
}

final preferenciasRepositoryProvider = Provider<PreferenciasRepository>(
  (ref) => PreferenciasRepository(ref.watch(appDatabaseProvider)),
);
