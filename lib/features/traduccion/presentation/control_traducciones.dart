import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/servicio_traduccion.dart';
import '../data/traducciones_pendientes.dart';
import '../domain/traduccion.dart';

/// Lo que la interfaz sabe de una traducción lanzada desde este dispositivo.
class SeguimientoTraduccion {
  const SeguimientoTraduccion({
    required this.pendiente,
    this.trabajo,
    this.libroNuevoId,
    this.problema,
    this.guardando = false,
  });

  final TraduccionPendiente pendiente;

  /// Último estado leído de `jobs/{jobId}` (null hasta la primera lectura).
  final TrabajoTraduccion? trabajo;

  /// El libro traducido, ya en la biblioteca.
  final int? libroNuevoId;

  /// Algo impidió seguirla o guardarla (sin red…). La traducción sigue en el
  /// servidor y se retoma con [ControlTraducciones.reanudar].
  final String? problema;

  /// Descargando y guardando en la biblioteca.
  final bool guardando;

  String get titulo => pendiente.titulo;
  bool get guardada => libroNuevoId != null;
  bool get fallida => trabajo?.etapa == EtapaTraduccion.fallido;

  SeguimientoTraduccion copiar({
    TrabajoTraduccion? trabajo,
    int? libroNuevoId,
    String? problema,
    bool limpiarProblema = false,
    bool? guardando,
  }) => SeguimientoTraduccion(
    pendiente: pendiente,
    trabajo: trabajo ?? this.trabajo,
    libroNuevoId: libroNuevoId ?? this.libroNuevoId,
    problema: limpiarProblema ? null : problema ?? this.problema,
    guardando: guardando ?? this.guardando,
  );
}

/// Sigue en tiempo real las traducciones lanzadas desde este dispositivo y
/// guarda en la biblioteca las que terminan. Las pendientes viven en
/// preferencias, así que se retoman tras cerrar la app ([reanudar]).
class ControlTraducciones extends Notifier<Map<String, SeguimientoTraduccion>> {
  final _suscripciones = <String, StreamSubscription<TrabajoTraduccion>>{};
  final _guardando = <String>{};

  @override
  Map<String, SeguimientoTraduccion> build() {
    ref.onDispose(() {
      for (final suscripcion in _suscripciones.values) {
        suscripcion.cancel();
      }
      _suscripciones.clear();
    });
    return const {};
  }

  ServicioTraduccion get _servicio => ref.read(servicioTraduccionProvider);

  /// Retoma las pendientes guardadas que no se estén siguiendo ya: al
  /// arrancar, al volver a primer plano y al abrir la lista. Si no hay
  /// ninguna no toca Firebase.
  Future<void> reanudar() async {
    final pendientes = await ref.read(traduccionesPendientesProvider).leer();
    if (!ref.mounted) return;
    for (final pendiente in pendientes) {
      if (!_suscripciones.containsKey(pendiente.jobId) &&
          !_guardando.contains(pendiente.jobId)) {
        seguir(pendiente);
      }
    }
  }

  /// Empieza a seguir [pendiente] (recién lanzada o guardada).
  void seguir(TraduccionPendiente pendiente) {
    final id = pendiente.jobId;
    _poner(
      (state[id] ?? SeguimientoTraduccion(pendiente: pendiente)).copiar(
        limpiarProblema: true,
      ),
    );
    unawaited(_suscripciones.remove(id)?.cancel());
    _suscripciones[id] = _servicio
        .seguir(id)
        .listen(
          (trabajo) => _alCambiar(pendiente, trabajo),
          onError: (Object error) => _alFallar(id, error),
          onDone: () => _suscripciones.remove(id),
          cancelOnError: true,
        );
  }

  void _alCambiar(TraduccionPendiente pendiente, TrabajoTraduccion trabajo) {
    final id = pendiente.jobId;
    final actual = state[id];
    if (actual == null) return; // Descartada mientras llegaba el cambio.
    _poner(actual.copiar(trabajo: trabajo, limpiarProblema: true));
    if (!trabajo.terminado) return;

    unawaited(_suscripciones.remove(id)?.cancel());
    if (trabajo.etapa == EtapaTraduccion.listo) {
      unawaited(_guardar(pendiente, trabajo));
    } else if (trabajo.cancelado) {
      // Cancelada a propósito: no hay nada que enseñar ni que retomar.
      unawaited(_servicio.olvidar(pendiente));
    }
    // Las fallidas quedan hasta que el usuario las descarta.
  }

  Future<void> _guardar(
    TraduccionPendiente pendiente,
    TrabajoTraduccion trabajo,
  ) async {
    final id = pendiente.jobId;
    if (!_guardando.add(id)) return;
    _actualizar(id, (s) => s.copiar(guardando: true, limpiarProblema: true));
    try {
      final libroId = await _servicio.completar(pendiente, trabajo);
      _actualizar(id, (s) => s.copiar(libroNuevoId: libroId, guardando: false));
    } on ErrorTraduccion catch (e) {
      _actualizar(id, (s) => s.copiar(problema: e.mensaje, guardando: false));
    } on Object catch (e, pila) {
      debugPrint('Traducción: no se guardó $id: $e\n$pila');
      _actualizar(
        id,
        (s) => s.copiar(
          problema: 'No se pudo guardar el libro traducido. Se reintentará.',
          guardando: false,
        ),
      );
    } finally {
      _guardando.remove(id);
    }
  }

  void _alFallar(String id, Object error) {
    _suscripciones.remove(id);
    final mensaje = error is ErrorTraduccion
        ? error.mensaje
        : 'No se pudo seguir la traducción. Se reintentará.';
    if (error is! ErrorTraduccion) debugPrint('Traducción $id: $error');
    _actualizar(id, (s) => s.copiar(problema: mensaje));
  }

  /// Pide cancelarla al servidor. Devuelve el problema, o null si se pidió.
  Future<String?> cancelar(String jobId) async {
    try {
      await _servicio.cancelar(jobId);
      return null;
    } on ErrorTraduccion catch (e) {
      return e.mensaje;
    }
  }

  /// Quita una traducción de la lista: una fallida se olvida (y se borra su
  /// subida); una guardada ya no estaba pendiente.
  Future<void> descartar(String jobId) async {
    final seguimiento = state[jobId];
    unawaited(_suscripciones.remove(jobId)?.cancel());
    state = {...state}..remove(jobId);
    if (seguimiento != null && !seguimiento.guardada) {
      await _servicio.olvidar(seguimiento.pendiente);
    }
  }

  /// Al volver a primer plano se retoma lo que se cortó (red, reinicio…).
  void alCambiarCiclo(AppLifecycleState ciclo) {
    if (ciclo == AppLifecycleState.resumed) unawaited(reanudar());
  }

  void _poner(SeguimientoTraduccion seguimiento) {
    if (!ref.mounted) return;
    state = {...state, seguimiento.pendiente.jobId: seguimiento};
  }

  void _actualizar(
    String id,
    SeguimientoTraduccion Function(SeguimientoTraduccion) cambio,
  ) {
    final actual = state[id];
    if (actual != null) _poner(cambio(actual));
  }
}

final controlTraduccionesProvider =
    NotifierProvider<ControlTraducciones, Map<String, SeguimientoTraduccion>>(
      ControlTraducciones.new,
    );
