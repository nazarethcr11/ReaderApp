import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/preferencias_repository.dart';

/// Si los botones de volumen pasan de página mientras se lee.
/// Activado por defecto; se cambia en Ajustes.
class TeclasVolumen extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final valor = await ref
        .watch(preferenciasRepositoryProvider)
        .leer(ClavesPreferencias.lectorTeclasVolumen);
    return valor != 'false';
  }

  Future<void> cambiar(bool activo) async {
    state = AsyncData(activo);
    await ref
        .read(preferenciasRepositoryProvider)
        .guardarBool(ClavesPreferencias.lectorTeclasVolumen, activo);
  }
}

final teclasVolumenProvider = AsyncNotifierProvider<TeclasVolumen, bool>(
  TeclasVolumen.new,
);
