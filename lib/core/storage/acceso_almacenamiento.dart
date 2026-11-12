import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../database/preferencias_repository.dart';
import 'plataforma_android.dart';

enum EstadoPermiso {
  concedido,
  denegado,

  /// Android 8–10: el usuario marcó "No volver a preguntar"; solo se puede
  /// conceder desde los ajustes de la app.
  denegadoPermanente,
}

/// Situación del acceso a los libros del dispositivo.
class EstadoAcceso {
  const EstadoAcceso({
    required this.permiso,
    required this.usaAccesoTotal,
    required this.onboardingCompletado,
    required this.soloCarpetas,
  });

  final EstadoPermiso permiso;

  /// true en Android 11+ (permiso "Acceso a todos los archivos");
  /// false en Android 8–10 (permiso de lectura clásico).
  final bool usaAccesoTotal;

  /// El usuario ya pasó por la pantalla de bienvenida.
  final bool onboardingCompletado;

  /// El usuario prefirió añadir carpetas a mano en vez de dar el permiso.
  final bool soloCarpetas;

  bool get permisoConcedido => permiso == EstadoPermiso.concedido;

  /// Se puede entrar a la app: hay permiso o se eligió trabajar con carpetas.
  bool get puedeEntrar => permisoConcedido || soloCarpetas;

  /// El diálogo de permiso ya no aparece; hay que ir a los ajustes de la app.
  bool get requiereAjustesDeApp =>
      !usaAccesoTotal && permiso == EstadoPermiso.denegadoPermanente;

  EstadoAcceso copiarCon({
    EstadoPermiso? permiso,
    bool? onboardingCompletado,
    bool? soloCarpetas,
  }) {
    return EstadoAcceso(
      permiso: permiso ?? this.permiso,
      usaAccesoTotal: usaAccesoTotal,
      onboardingCompletado: onboardingCompletado ?? this.onboardingCompletado,
      soloCarpetas: soloCarpetas ?? this.soloCarpetas,
    );
  }
}

/// Gestiona el permiso de almacenamiento según la versión de Android.
class AccesoAlmacenamiento extends AsyncNotifier<EstadoAcceso> {
  late Permission _permiso;
  bool _solicitando = false;

  @override
  Future<EstadoAcceso> build() async {
    final preferencias = ref.watch(preferenciasRepositoryProvider);
    final sdk = await ref.watch(plataformaProvider).sdkInt();
    final usaAccesoTotal = sdk >= 30;
    _permiso = usaAccesoTotal
        ? Permission.manageExternalStorage
        : Permission.storage;

    return EstadoAcceso(
      permiso: _aEstado(await _permiso.status),
      usaAccesoTotal: usaAccesoTotal,
      onboardingCompletado: await preferencias.leerBool(
        ClavesPreferencias.onboardingCompletado,
      ),
      soloCarpetas: await preferencias.leerBool(
        ClavesPreferencias.soloCarpetas,
      ),
    );
  }

  /// Pide el permiso. En Android 11+ abre la pantalla de ajustes del sistema;
  /// en Android 8–10 muestra el diálogo, o abre los ajustes de la app si el
  /// diálogo ya no puede aparecer.
  Future<void> solicitarPermiso() async {
    final actual = state.value;
    if (actual == null || _solicitando) return;
    _solicitando = true;
    try {
      if (actual.requiereAjustesDeApp) {
        // El resultado se recoge en comprobarPermiso() al volver a la app.
        await openAppSettings();
        return;
      }
      final resultado = await _permiso.request();
      await ref
          .read(preferenciasRepositoryProvider)
          .guardarBool(ClavesPreferencias.onboardingCompletado, true);
      state = AsyncData(
        state.requireValue.copiarCon(
          permiso: _aEstado(resultado),
          onboardingCompletado: true,
        ),
      );
    } finally {
      _solicitando = false;
    }
  }

  /// Vuelve a leer el permiso; se llama cada vez que la app pasa a primer plano.
  Future<void> comprobarPermiso() async {
    if (state.value == null) return;
    final concedido = (await _permiso.status).isGranted;
    final actual = state.value;
    // Si sigue sin concederse se conserva el estado anterior, porque `status`
    // no distingue "denegado" de "denegado permanentemente".
    if (actual == null || concedido == actual.permisoConcedido) return;
    state = AsyncData(
      actual.copiarCon(
        permiso: concedido ? EstadoPermiso.concedido : EstadoPermiso.denegado,
      ),
    );
  }

  /// El usuario elige trabajar solo con las carpetas que añada a mano.
  Future<void> usarSoloCarpetas() async {
    if (state.value == null) return;
    final preferencias = ref.read(preferenciasRepositoryProvider);
    await preferencias.guardarBool(ClavesPreferencias.soloCarpetas, true);
    await preferencias.guardarBool(
      ClavesPreferencias.onboardingCompletado,
      true,
    );
    state = AsyncData(
      state.requireValue.copiarCon(
        soloCarpetas: true,
        onboardingCompletado: true,
      ),
    );
  }

  EstadoPermiso _aEstado(PermissionStatus estado) {
    if (estado.isGranted) return EstadoPermiso.concedido;
    if (estado.isPermanentlyDenied) return EstadoPermiso.denegadoPermanente;
    return EstadoPermiso.denegado;
  }
}

final accesoProvider =
    AsyncNotifierProvider<AccesoAlmacenamiento, EstadoAcceso>(
      AccesoAlmacenamiento.new,
    );
