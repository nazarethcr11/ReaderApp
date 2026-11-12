import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/preferencias_repository.dart';

/// Modo de tema elegido por el usuario (sistema, claro u oscuro), persistente.
class ModoTema extends Notifier<ThemeMode> {
  bool _cambiadoPorUsuario = false;

  @override
  ThemeMode build() {
    _cargar();
    return ThemeMode.system;
  }

  Future<void> _cargar() async {
    final guardado = await ref
        .read(preferenciasRepositoryProvider)
        .leer(ClavesPreferencias.modoTema);
    final modo = ThemeMode.values.asNameMap()[guardado];
    // Si el usuario cambió el tema antes de terminar la lectura, gana su elección.
    if (modo != null && ref.mounted && !_cambiadoPorUsuario) state = modo;
  }

  Future<void> cambiar(ThemeMode modo) async {
    _cambiadoPorUsuario = true;
    state = modo;
    await ref
        .read(preferenciasRepositoryProvider)
        .guardar(ClavesPreferencias.modoTema, modo.name);
  }
}

final modoTemaProvider = NotifierProvider<ModoTema, ThemeMode>(ModoTema.new);
