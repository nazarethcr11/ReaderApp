import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/preferencias_repository.dart';
import '../../../library/data/biblioteca_repository.dart';
import '../../data/engines/foliate/foliate_reader_engine.dart';
import '../guardado_posicion.dart';
import '../widgets/marco_lector.dart';

/// Lector de libros de texto adaptable (EPUB, MOBI, AZW3, FB2): une el motor
/// [FoliateReaderEngine], el WebView que ejecuta foliate-js y el marco común.
class LectorFoliate extends ConsumerStatefulWidget {
  const LectorFoliate({
    super.key,
    required this.libro,
    required this.modoInicial,
  });

  final Libro libro;
  final ModoTexto modoInicial;

  @override
  ConsumerState<LectorFoliate> createState() => _LectorFoliateState();
}

class _LectorFoliateState extends ConsumerState<LectorFoliate> {
  FoliateReaderEngine? _motor;
  late final GuardadoPosicion _guardado;
  late final PreferenciasRepository _preferencias;
  late final Widget _vista;
  // El libro se abre a pantalla completa; tocar el centro muestra las barras.
  final _barrasVisibles = ValueNotifier<bool>(false);

  static String _css(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // El texto usa los colores del tema; si cambia (claro/oscuro) se
    // vuelven a aplicar sin recargar el libro.
    final tema = Theme.of(context);
    final estilo = EstiloLectura(
      colorFondo: _css(tema.colorScheme.surface),
      colorTexto: _css(tema.colorScheme.onSurface),
      oscuro: tema.brightness == Brightness.dark,
    );
    final motor = _motor;
    if (motor != null) {
      motor.aplicarEstilo(estilo);
      return;
    }

    // Primera vez: aquí y no en initState porque hace falta el tema.
    _preferencias = ref.read(preferenciasRepositoryProvider);
    final nuevo = FoliateReaderEngine(modo: widget.modoInicial, estilo: estilo)
      ..alTocarCentro = (() => _barrasVisibles.value = !_barrasVisibles.value)
      ..open(widget.libro.ruta, posicionInicial: widget.libro.posicion);
    _motor = nuevo;
    _guardado = GuardadoPosicion(
      repositorio: ref.read(bibliotecaRepositoryProvider),
      libroId: widget.libro.id,
      engine: nuevo,
    );
    _vista = _VistaFoliate(motor: nuevo);
  }

  @override
  void dispose() {
    _guardado.dispose();
    _motor?.dispose();
    _barrasVisibles.dispose();
    super.dispose();
  }

  void _alternarModo() {
    final motor = _motor!;
    final nuevo = motor.modo.value == ModoTexto.paginado
        ? ModoTexto.desplazamiento
        : ModoTexto.paginado;
    motor.cambiarModo(nuevo);
    _preferencias.guardar(ClavesPreferencias.lectorTextoModo, nuevo.name);
  }

  @override
  Widget build(BuildContext context) {
    final motor = _motor!;
    return ValueListenableBuilder<String?>(
      valueListenable: motor.error,
      builder: (context, error, _) {
        if (error != null) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.libro.titulo)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(error, textAlign: TextAlign.center),
              ),
            ),
          );
        }
        return MarcoLector(
          engine: motor,
          titulo: widget.libro.titulo,
          vista: _vista,
          barrasVisibles: _barrasVisibles,
          acciones: [
            ValueListenableBuilder<ModoTexto>(
              valueListenable: motor.modo,
              builder: (context, modo, _) => IconButton(
                icon: Icon(
                  modo == ModoTexto.paginado
                      ? Icons.swap_vert
                      : Icons.auto_stories_outlined,
                ),
                tooltip: modo == ModoTexto.paginado
                    ? 'Cambiar a desplazamiento continuo'
                    : 'Cambiar a página a página',
                onPressed: _alternarModo,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// WebView que ejecuta foliate-js. Se crea una sola vez.
class _VistaFoliate extends StatelessWidget {
  const _VistaFoliate({required this.motor});

  final FoliateReaderEngine motor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: InAppWebView(
        initialUrlRequest: URLRequest(url: FoliateReaderEngine.paginaLector),
        initialSettings: InAppWebViewSettings(
          // Todo el contenido se sirve desde dentro de la app; el WebView no
          // puede leer archivos del dispositivo por su cuenta ni usar la red.
          webViewAssetLoader: WebViewAssetLoader(
            domain: FoliateReaderEngine.dominio,
            pathHandlers: [
              AssetsPathHandler(path: '/assets/'),
              motor.manejadorLibro,
            ],
          ),
          blockNetworkLoads: true,
          allowFileAccess: false,
          allowContentAccess: false,
          supportZoom: false,
          transparentBackground: true,
          verticalScrollBarEnabled: false,
          horizontalScrollBarEnabled: false,
          isInspectable: kDebugMode,
        ),
        // El WebView se queda con los gestos: deslizar pasa de página.
        gestureRecognizers: {
          Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
        },
        onWebViewCreated: motor.conectar,
        onConsoleMessage: (_, mensaje) {
          if (kDebugMode) debugPrint('Lector (JS): ${mensaje.message}');
        },
      ),
    );
  }
}
