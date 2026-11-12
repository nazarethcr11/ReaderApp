import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/preferencias_repository.dart';
import 'escaner/modelos_escaneo.dart';

/// Opciones del escáner guardadas en preferencias. Todas activas por defecto.
class ConfigEscaneoNotifier extends AsyncNotifier<ConfigEscaneo> {
  @override
  Future<ConfigEscaneo> build() async {
    final preferencias = ref.watch(preferenciasRepositoryProvider);
    Future<bool> activa(String clave) async =>
        await preferencias.leer(clave) != 'false';

    return ConfigEscaneo(
      excluirOcultas: await activa(ClavesPreferencias.escaneoExcluirOcultas),
      excluirNomedia: await activa(ClavesPreferencias.escaneoExcluirNomedia),
      excluirAndroid: await activa(ClavesPreferencias.escaneoExcluirAndroid),
      ignorarTxtPequenos: await activa(
        ClavesPreferencias.escaneoIgnorarTxtPequenos,
      ),
    );
  }

  /// Los cambios se aplican en el siguiente escaneo.
  Future<void> cambiar(ConfigEscaneo nueva) async {
    state = AsyncData(nueva);
    final preferencias = ref.read(preferenciasRepositoryProvider);
    await preferencias.guardarBool(
      ClavesPreferencias.escaneoExcluirOcultas,
      nueva.excluirOcultas,
    );
    await preferencias.guardarBool(
      ClavesPreferencias.escaneoExcluirNomedia,
      nueva.excluirNomedia,
    );
    await preferencias.guardarBool(
      ClavesPreferencias.escaneoExcluirAndroid,
      nueva.excluirAndroid,
    );
    await preferencias.guardarBool(
      ClavesPreferencias.escaneoIgnorarTxtPequenos,
      nueva.ignorarTxtPequenos,
    );
  }
}

final configEscaneoProvider =
    AsyncNotifierProvider<ConfigEscaneoNotifier, ConfigEscaneo>(
      ConfigEscaneoNotifier.new,
    );
