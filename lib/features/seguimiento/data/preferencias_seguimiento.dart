import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/preferencias_repository.dart';

/// "Marcar como leyendo al abrir": si abrir un libro por leer o sin estado
/// lo pasa a "Leyendo". Activado por defecto; se cambia en Ajustes.
class MarcarLeyendoAlAbrir extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final valor = await ref
        .watch(preferenciasRepositoryProvider)
        .leer(ClavesPreferencias.seguimientoLeyendoAlAbrir);
    return valor != 'false';
  }

  Future<void> cambiar(bool activo) async {
    state = AsyncData(activo);
    await ref
        .read(preferenciasRepositoryProvider)
        .guardarBool(ClavesPreferencias.seguimientoLeyendoAlAbrir, activo);
  }
}

final marcarLeyendoAlAbrirProvider =
    AsyncNotifierProvider<MarcarLeyendoAlAbrir, bool>(MarcarLeyendoAlAbrir.new);
