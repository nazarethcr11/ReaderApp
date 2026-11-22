import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/preferencias_repository.dart';
import '../../../core/storage/plataforma_android.dart';
import '../data/almacen_nube.dart';
import '../data/cuenta.dart';
import '../data/servicio_sincronizacion.dart';

/// Estado de la sincronización para la interfaz.
class EstadoSincronizacion {
  const EstadoSincronizacion({this.enCurso = false, this.ultimaMs, this.error});

  final bool enCurso;

  /// Hora local de la última sincronización completa.
  final int? ultimaMs;

  /// Por qué falló la última, o null.
  final String? error;
}

/// Tras volver a primer plano, se sincroniza si la última fue hace más.
const _intervaloAlVolver = Duration(minutes: 15);

/// Lanza la sincronización (a mano, al arrancar y al pasar a segundo o
/// primer plano), la sesión y el estado que muestra la interfaz.
class ControlSincronizacion extends Notifier<EstadoSincronizacion> {
  Future<ResumenSincronizacion?>? _enCurso;

  @override
  EstadoSincronizacion build() {
    _cargar();
    return const EstadoSincronizacion();
  }

  Future<void> _cargar() async {
    final ultima = int.tryParse(
      await ref
              .read(preferenciasRepositoryProvider)
              .leer(ClavesPreferencias.sincUltimaMs) ??
          '',
    );
    if (ultima != null && ref.mounted && state.ultimaMs == null) {
      state = EstadoSincronizacion(
        enCurso: state.enCurso,
        ultimaMs: ultima,
        error: state.error,
      );
    }
  }

  /// Sincroniza con la cuenta actual (o con [cuenta], recién iniciada).
  /// Si ya hay una sincronización en curso, espera a esa. Los fallos quedan
  /// en [EstadoSincronizacion.error]; devuelve null si no se completó.
  Future<ResumenSincronizacion?> sincronizar({CuentaUsuario? cuenta}) =>
      _enCurso ??= _sincronizar(cuenta).whenComplete(() => _enCurso = null);

  Future<ResumenSincronizacion?> _sincronizar(CuentaUsuario? cuenta) async {
    final usuario = cuenta ?? await ref.read(cuentaProvider.future);
    if (usuario == null) return null;
    state = EstadoSincronizacion(enCurso: true, ultimaMs: state.ultimaMs);
    String? error;
    ResumenSincronizacion? resumen;
    try {
      resumen = await ref
          .read(sincronizadorProvider)
          .sincronizar(ref.read(almacenNubeProvider(usuario.uid)), usuario.uid);
    } on SinConexionNube {
      error = 'Sin conexión. Se sincronizará más tarde.';
    } on FirebaseException catch (e) {
      debugPrint('Sincronización: ${e.code} ${e.message}');
      error = e.code == 'permission-denied'
          ? 'La nube rechazó el acceso a tus datos.'
          : 'No se pudo sincronizar (${e.code}).';
    } on Object catch (e, pila) {
      debugPrint('Sincronización: $e\n$pila');
      error = 'No se pudo sincronizar.';
    }
    if (ref.mounted) {
      state = EstadoSincronizacion(
        ultimaMs: resumen != null
            ? DateTime.now().millisecondsSinceEpoch
            : state.ultimaMs,
        error: error,
      );
    }
    return resumen;
  }

  /// Sincronización en segundo plano. Solo si en este dispositivo se inició
  /// sesión alguna vez (así, quien no usa la nube no carga Firebase) y hay
  /// red.
  Future<void> automatica() async {
    final uid = await ref
        .read(preferenciasRepositoryProvider)
        .leer(ClavesPreferencias.sincUid);
    if (uid == null) return;
    try {
      if (!(await ref.read(plataformaProvider).estadoRed()).conectada) return;
    } on Object {
      return;
    }
    await sincronizar();
  }

  /// Al pasar a segundo plano se suben los cambios; al volver, se baja lo
  /// de otros dispositivos si hace rato que no se sincroniza.
  void alCambiarCiclo(AppLifecycleState ciclo) {
    switch (ciclo) {
      case AppLifecycleState.paused:
        unawaited(automatica());
      case AppLifecycleState.resumed:
        final ultima = state.ultimaMs;
        final hace = ultima == null
            ? null
            : DateTime.now().difference(
                DateTime.fromMillisecondsSinceEpoch(ultima),
              );
        if (hace == null || hace > _intervaloAlVolver) {
          unawaited(automatica());
        }
      default:
        break;
    }
  }

  /// Abre el selector de cuentas y, si se elige una, sincroniza enseguida.
  /// Lanza [ErrorCuenta]. Devuelve si se inició sesión.
  Future<bool> iniciarSesion() async {
    final cuenta = await ref.read(servicioCuentaProvider).iniciarSesion();
    if (cuenta == null) return false;
    unawaited(sincronizar(cuenta: cuenta));
    return true;
  }

  /// Cierra la sesión. Los datos del dispositivo se quedan; se olvida lo
  /// visto en la nube.
  Future<void> cerrarSesion() async {
    await _enCurso;
    await ref.read(servicioCuentaProvider).cerrarSesion();
    await ref.read(sincronizadorProvider).olvidarEstado();
    if (ref.mounted) state = const EstadoSincronizacion();
  }
}

final controlSincronizacionProvider =
    NotifierProvider<ControlSincronizacion, EstadoSincronizacion>(
      ControlSincronizacion.new,
    );
