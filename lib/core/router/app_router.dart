import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/library/presentation/biblioteca_screen.dart';
import '../../features/library/presentation/coleccion_screen.dart';
import '../../features/library/presentation/detalle/detalle_libro_screen.dart';
import '../../features/library/presentation/colecciones_screen.dart';
import '../../features/library/presentation/no_disponibles_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/permiso_denegado_screen.dart';
import '../../features/reader/presentation/archivo_recibido_screen.dart';
import '../../features/seguimiento/presentation/estadisticas_screen.dart';
import '../../features/reader/presentation/lector_screen.dart';
import '../../features/respaldo/presentation/respaldo_screen.dart';
import '../../features/settings/presentation/ajustes_screen.dart';
import '../../features/sincronizacion/presentation/sincronizacion_screen.dart';
import '../../features/traduccion/presentation/traduccion_screen.dart';
import '../../features/traduccion/presentation/traducciones_screen.dart';
import '../../features/traduccion/presentation/traducir_screen.dart';
import '../storage/acceso_almacenamiento.dart';
import '../storage/archivo_recibido.dart';
import '../storage/plataforma_android.dart';
import 'rutas.dart';
import 'shell_principal.dart';

/// Router de la app. Solo debe leerse cuando [accesoProvider] y
/// [archivoInicialProvider] ya tienen valor (lo garantiza `MiLectorApp`).
final routerProvider = Provider<GoRouter>((ref) {
  // Cada cambio en el acceso al almacenamiento vuelve a evaluar `redirect`.
  final refresco = ValueNotifier<int>(0);
  ref.listen(accesoProvider, (_, _) => refresco.value++);

  // Si la app se abrió desde "Abrir con…", arranca directamente en ese archivo.
  final archivoInicial = ref.read(archivoInicialProvider).value;

  final router = GoRouter(
    initialLocation: archivoInicial == null
        ? Rutas.biblioteca
        : Rutas.archivoRecibido,
    initialExtra: archivoInicial,
    refreshListenable: refresco,
    redirect: (context, state) {
      final acceso = ref.read(accesoProvider).value;
      if (acceso == null) return null;
      final ubicacion = state.matchedLocation;

      // Un archivo recibido se muestra siempre: trae su propio permiso.
      if (ubicacion == Rutas.archivoRecibido) {
        return state.extra is ArchivoRecibido ? null : Rutas.biblioteca;
      }

      // Pantalla que bloquea la entrada mientras no haya acceso a los libros.
      final String? puerta;
      if (acceso.puedeEntrar) {
        puerta = null;
      } else if (acceso.onboardingCompletado) {
        puerta = Rutas.permisoDenegado;
      } else {
        puerta = Rutas.onboarding;
      }

      final enPuerta =
          ubicacion == Rutas.onboarding || ubicacion == Rutas.permisoDenegado;
      if (puerta == null) return enPuerta ? Rutas.biblioteca : null;
      return ubicacion == puerta ? null : puerta;
    },
    routes: [
      GoRoute(
        path: Rutas.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Rutas.permisoDenegado,
        builder: (context, state) => const PermisoDenegadoScreen(),
      ),
      GoRoute(
        path: Rutas.archivoRecibido,
        builder: (context, state) =>
            ArchivoRecibidoScreen(archivo: state.extra! as ArchivoRecibido),
      ),
      GoRoute(
        path: Rutas.lectorPatron,
        // Un id no numérico se trata como libro inexistente (-1).
        builder: (context, state) => LectorScreen(
          libroId: int.tryParse(state.pathParameters['id']!) ?? -1,
        ),
      ),
      GoRoute(
        path: Rutas.libroPatron,
        builder: (context, state) => DetalleLibroScreen(
          libroId: int.tryParse(state.pathParameters['id']!) ?? -1,
          desdeLector: state.uri.queryParameters['desde'] == 'lector',
        ),
      ),
      GoRoute(
        path: Rutas.traducirPatron,
        builder: (context, state) => TraducirScreen(
          libroId: int.tryParse(state.pathParameters['id']!) ?? -1,
        ),
      ),
      GoRoute(
        path: Rutas.traduccionPatron,
        builder: (context, state) =>
            TraduccionScreen(jobId: state.pathParameters['jobId']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellPrincipal(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rutas.biblioteca,
                builder: (context, state) => const BibliotecaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rutas.estadisticas,
                builder: (context, state) => const EstadisticasScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rutas.colecciones,
                builder: (context, state) => const ColeccionesScreen(),
                routes: [
                  // Antes que ':id', que también encajaría.
                  GoRoute(
                    path: 'sistema/:tipo',
                    builder: (context, state) =>
                        ColeccionScreen.sistemaPorNombre(
                          state.pathParameters['tipo']!,
                        ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ColeccionScreen(
                      coleccionId:
                          int.tryParse(state.pathParameters['id']!) ?? -1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rutas.ajustes,
                builder: (context, state) => const AjustesScreen(),
                routes: [
                  GoRoute(
                    path: 'no-disponibles',
                    builder: (context, state) => const NoDisponiblesScreen(),
                  ),
                  GoRoute(
                    path: 'respaldo',
                    builder: (context, state) => const RespaldoScreen(),
                  ),
                  GoRoute(
                    path: 'sincronizacion',
                    builder: (context, state) => const SincronizacionScreen(),
                  ),
                  GoRoute(
                    path: 'traducciones',
                    builder: (context, state) => const TraduccionesScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresco.dispose();
  });
  return router;
});
