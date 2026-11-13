import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/preferencias_repository.dart';
import '../../library/data/biblioteca_repository.dart';
import '../domain/ajustes_lectura.dart';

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

/// Ajustes de lectura en uso y si son los propios del libro.
typedef EstadoAjustes = ({AjustesLectura ajustes, bool propios});

/// Ajustes de lectura del libro abierto.
///
/// Los ajustes son globales salvo que el usuario active "usar ajustes propios
/// para este libro"; en ese caso los cambios solo afectan a ese libro. Avisa
/// a quien escuche (el lector) cada vez que cambian y los guarda solo.
class ControlAjustes extends ValueNotifier<EstadoAjustes> {
  ControlAjustes({
    required this._preferencias,
    required this._biblioteca,
    required this.libroId,
    required EstadoAjustes inicial,
  }) : super(inicial);

  final PreferenciasRepository _preferencias;
  final BibliotecaRepository _biblioteca;
  final int libroId;

  Timer? _guardado;

  /// Ajustes con los que debe abrirse [libro].
  static Future<EstadoAjustes> cargar(
    PreferenciasRepository preferencias,
    Libro libro,
  ) async {
    final propios = libro.ajustesPropios;
    if (propios != null) {
      return (ajustes: AjustesLectura.desdeTexto(propios), propios: true);
    }
    final globales = await preferencias.leer(ClavesPreferencias.lectorAjustes);
    return (ajustes: AjustesLectura.desdeTexto(globales), propios: false);
  }

  void cambiar(AjustesLectura ajustes) {
    value = (ajustes: ajustes, propios: value.propios);
    // Los deslizadores cambian el valor muchas veces por segundo: se guarda
    // cuando el usuario se detiene.
    _guardado?.cancel();
    _guardado = Timer(const Duration(milliseconds: 400), _guardar);
  }

  /// Activa o desactiva los ajustes propios del libro. Al activarlos parte de
  /// los que hay; al desactivarlos vuelve a los globales.
  Future<void> usarPropios(bool propios) async {
    _guardado?.cancel();
    if (propios) {
      value = (ajustes: value.ajustes, propios: true);
      await _guardar();
      return;
    }
    await _biblioteca.guardarAjustesPropios(libroId, null);
    final globales = await _preferencias.leer(ClavesPreferencias.lectorAjustes);
    value = (ajustes: AjustesLectura.desdeTexto(globales), propios: false);
  }

  Future<void> _guardar() {
    final texto = value.ajustes.aTexto();
    return value.propios
        ? _biblioteca.guardarAjustesPropios(libroId, texto)
        : _preferencias.guardar(ClavesPreferencias.lectorAjustes, texto);
  }

  @override
  void dispose() {
    if (_guardado?.isActive ?? false) {
      _guardado!.cancel();
      _guardar();
    }
    super.dispose();
  }
}
