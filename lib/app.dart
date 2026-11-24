import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/router/rutas.dart';
import 'core/storage/acceso_almacenamiento.dart';
import 'core/storage/archivo_recibido.dart';
import 'core/storage/plataforma_android.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/modo_tema_provider.dart';
import 'features/sincronizacion/presentation/control_sincronizacion.dart';
import 'features/traduccion/presentation/control_traducciones.dart';

/// La app solo está en español: fechas, selectores de fecha y textos internos
/// de Material (tooltips, "Atrás"…) salen en español aunque el sistema esté
/// en otro idioma. Los delegados de material_ui incluyen los de Cupertino y
/// Widgets de flutter_localizations.
const _idioma = Locale('es');
const _delegadosIdioma = GlobalMaterialLocalizations.delegates;

/// Raíz de la app: tema, navegación y escucha de archivos recibidos.
class MiLectorApp extends ConsumerStatefulWidget {
  const MiLectorApp({super.key});

  @override
  ConsumerState<MiLectorApp> createState() => _MiLectorAppState();
}

class _MiLectorAppState extends ConsumerState<MiLectorApp>
    with WidgetsBindingObserver {
  StreamSubscription<ArchivoRecibido>? _suscripcionArchivos;
  Timer? _sincronizacionInicial;

  /// El router solo existe cuando ya se conoce el estado del permiso.
  bool _routerListo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Archivos que llegan por "Abrir con…" con la app ya abierta.
    _suscripcionArchivos = ref
        .read(plataformaProvider)
        .archivosRecibidos
        .listen((archivo) {
          if (!_routerListo) return;
          ref.read(routerProvider).push(Rutas.archivoRecibido, extra: archivo);
        });
    // Trae lo de otros dispositivos poco después de arrancar, sin competir
    // con la carga de la biblioteca.
    _sincronizacionInicial = Timer(const Duration(seconds: 5), () {
      unawaited(ref.read(controlSincronizacionProvider.notifier).automatica());
      // Traducciones que seguían en curso al cerrar la app (si no hay
      // ninguna pendiente, no carga Firebase).
      unawaited(ref.read(controlTraduccionesProvider.notifier).reanudar());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _suscripcionArchivos?.cancel();
    _sincronizacionInicial?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver de los ajustes del sistema el permiso puede haber cambiado.
    if (state == AppLifecycleState.resumed) {
      ref.read(accesoProvider.notifier).comprobarPermiso();
    }
    ref.read(controlSincronizacionProvider.notifier).alCambiarCiclo(state);
    ref.read(controlTraduccionesProvider.notifier).alCambiarCiclo(state);
  }

  @override
  Widget build(BuildContext context) {
    final modoTema = ref.watch(modoTemaProvider);
    final accesoListo = ref.watch(accesoProvider.select((a) => a.hasValue));
    final errorAcceso = ref.watch(
      accesoProvider.select((a) => a.hasValue ? null : a.error),
    );
    final archivoInicial = ref.watch(archivoInicialProvider);

    _routerListo = accesoListo && !archivoInicial.isLoading;

    if (!_routerListo) {
      return MaterialApp(
        title: 'MiLector',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.claro(),
        darkTheme: AppTheme.oscuro(),
        themeMode: modoTema,
        locale: _idioma,
        supportedLocales: const [_idioma],
        localizationsDelegates: _delegadosIdioma,
        home: _PantallaArranque(
          error: errorAcceso,
          alReintentar: () => ref.invalidate(accesoProvider),
        ),
      );
    }

    return MaterialApp.router(
      title: 'MiLector',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro(),
      darkTheme: AppTheme.oscuro(),
      themeMode: modoTema,
      locale: _idioma,
      supportedLocales: const [_idioma],
      localizationsDelegates: _delegadosIdioma,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

/// Se muestra un instante mientras se consulta el permiso de almacenamiento.
class _PantallaArranque extends StatelessWidget {
  const _PantallaArranque({required this.error, required this.alReintentar});

  final Object? error;
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: error == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 16),
                    const Text(
                      'No se pudo comprobar el acceso al almacenamiento.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: alReintentar,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
