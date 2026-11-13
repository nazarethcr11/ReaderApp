import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../library/data/biblioteca_repository.dart';
import '../domain/reader_engine.dart';

/// Guarda en la biblioteca la posición de lectura de un motor.
///
/// Escribe poco después de que la posición deje de cambiar, para no tocar la
/// base de datos en cada página de un desplazamiento rápido, y una última vez
/// al cerrar el lector o pasar a segundo plano. Sirve para cualquier
/// [ReaderEngine].
class GuardadoPosicion {
  GuardadoPosicion({
    required this.repositorio,
    required this.libroId,
    required this.engine,
  }) {
    engine.currentPosition.addListener(_alCambiar);
    // Si Android cierra la app en segundo plano, dispose() no llega a
    // ejecutarse: se guarda ya al perder el primer plano.
    _ciclo = AppLifecycleListener(
      onInactive: _alSalirDePrimerPlano,
      onPause: _alSalirDePrimerPlano,
    );
  }

  static const _espera = Duration(milliseconds: 700);

  final BibliotecaRepository repositorio;
  final int libroId;
  final ReaderEngine engine;

  late final AppLifecycleListener _ciclo;
  Timer? _temporizador;
  PosicionLectura? _sinGuardar;

  void _alSalirDePrimerPlano() {
    _temporizador?.cancel();
    _guardar();
    repositorio.anotarUltimaLectura(libroId);
  }

  void _alCambiar() {
    final posicion = engine.currentPosition.value;
    if (posicion == null) return;
    _sinGuardar = posicion;
    _temporizador?.cancel();
    _temporizador = Timer(_espera, _guardar);
  }

  void _guardar() {
    final posicion = _sinGuardar;
    if (posicion == null) return;
    _sinGuardar = null;
    repositorio.guardarProgreso(
      libroId,
      posicion: posicion.localizador,
      progreso: posicion.progreso,
      terminado: posicion.esFinal,
    );
  }

  /// Guarda lo pendiente. Hay que llamarlo antes de `engine.dispose()`.
  void dispose() {
    _ciclo.dispose();
    _temporizador?.cancel();
    engine.currentPosition.removeListener(_alCambiar);
    _guardar();
    repositorio.anotarUltimaLectura(libroId);
  }
}
