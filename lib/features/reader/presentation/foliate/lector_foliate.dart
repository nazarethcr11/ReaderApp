import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/database/preferencias_repository.dart';
import '../../../../core/storage/plataforma_android.dart';
import '../../../library/data/biblioteca_repository.dart';
import '../../data/anotaciones_repository.dart';
import '../../data/engines/foliate/foliate_reader_engine.dart';
import '../../data/preferencias_lector.dart';
import '../guardado_posicion.dart';
import '../widgets/marco_lector.dart';
import '../widgets/panel_anotaciones.dart';

/// Lector de libros de texto adaptable (EPUB, MOBI, AZW3, FB2): une el motor
/// [FoliateReaderEngine], el WebView que ejecuta foliate-js y el marco común.
/// También gestiona lo propio de estos formatos: el menú al seleccionar texto
/// y los subrayados.
class LectorFoliate extends ConsumerStatefulWidget {
  const LectorFoliate({
    super.key,
    required this.libro,
    required this.modoInicial,
    required this.ajustesIniciales,
    required this.directorioFuentes,
    this.posicionInicial,
  });

  final Libro libro;

  /// CFI donde se quedó la lectura; null si nunca se ha abierto.
  final String? posicionInicial;
  final ModoTexto modoInicial;
  final EstadoAjustes ajustesIniciales;

  /// Carpeta con las fuentes que cargó el usuario.
  final String directorioFuentes;

  @override
  ConsumerState<LectorFoliate> createState() => _LectorFoliateState();
}

class _LectorFoliateState extends ConsumerState<LectorFoliate> {
  late final FoliateReaderEngine _motor;
  late final ControlAjustes _control;
  late final GuardadoPosicion _guardado;
  late final PreferenciasRepository _preferencias;
  late final AnotacionesRepository _anotaciones;
  late final PlataformaAndroid _plataforma;
  late final Widget _vista;

  // El libro se abre a pantalla completa; tocar el centro muestra las barras.
  final _barrasVisibles = ValueNotifier<bool>(false);

  /// Subrayados del libro, para saber cuál se ha tocado.
  List<Anotacion> _subrayados = const [];

  @override
  void initState() {
    super.initState();
    // Se guardan aquí porque `ref` no se puede usar más tarde, al cerrar.
    _preferencias = ref.read(preferenciasRepositoryProvider);
    _anotaciones = ref.read(anotacionesRepositoryProvider);
    _plataforma = ref.read(plataformaProvider);
    final biblioteca = ref.read(bibliotecaRepositoryProvider);

    _control = ControlAjustes(
      preferencias: _preferencias,
      biblioteca: biblioteca,
      libroId: widget.libro.id,
      inicial: widget.ajustesIniciales,
    );
    _motor =
        FoliateReaderEngine(
            modo: widget.modoInicial,
            ajustes: widget.ajustesIniciales.ajustes,
            directorioFuentes: widget.directorioFuentes,
          )
          ..alTocarCentro = (() =>
              _barrasVisibles.value = !_barrasVisibles.value)
          ..alTocarSubrayado = _alTocarSubrayado
          ..open(widget.libro.ruta, posicionInicial: widget.posicionInicial);
    _guardado = GuardadoPosicion(
      repositorio: biblioteca,
      libroId: widget.libro.id,
      engine: _motor,
    );
    _vista = _VistaFoliate(motor: _motor, menu: _menuDeSeleccion());

    // Los subrayados guardados se dibujan sobre el texto, y se vuelven a
    // dibujar cada vez que se añade, cambia o borra uno.
    ref.listenManual(anotacionesProvider(widget.libro.id), (_, anotaciones) {
      _subrayados = [
        for (final a in anotaciones.value ?? const <Anotacion>[])
          if (a.tipo == TipoAnotacion.subrayado) a,
      ];
      _motor.ponerSubrayados([
        for (final s in _subrayados)
          (cfi: s.localizador, color: s.color ?? coloresSubrayado.first),
      ]);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _guardado.dispose();
    _motor.dispose();
    _control.dispose();
    _barrasVisibles.dispose();
    super.dispose();
  }

  /// Menú que aparece al mantener pulsada una palabra o seleccionar texto.
  ContextMenu _menuDeSeleccion() {
    ContextMenuItem opcion(
      int id,
      String titulo,
      Future<void> Function(SeleccionTexto seleccion) accion,
    ) {
      return ContextMenuItem(
        id: id,
        title: titulo,
        action: () async {
          final seleccion = await _motor.seleccionActual();
          if (seleccion == null) return;
          await accion(seleccion);
          await _motor.limpiarSeleccion();
        },
      );
    }

    return ContextMenu(
      settings: ContextMenuSettings(hideDefaultSystemContextMenuItems: true),
      menuItems: [
        opcion(
          1,
          'Copiar',
          (s) => Clipboard.setData(ClipboardData(text: s.texto)),
        ),
        opcion(2, 'Subrayar', _subrayar),
        opcion(3, 'Nota', (s) => _subrayar(s, conNota: true)),
        opcion(4, 'Buscar en la web', (s) => _enviar('buscar', s.texto)),
        opcion(5, 'Traducir', (s) => _enviar('traducir', s.texto)),
        opcion(6, 'Compartir', (s) => _enviar('compartir', s.texto)),
      ],
    );
  }

  Future<void> _subrayar(
    SeleccionTexto seleccion, {
    bool conNota = false,
  }) async {
    final id = await _anotaciones.crear(
      libroId: widget.libro.id,
      tipo: TipoAnotacion.subrayado,
      localizador: seleccion.cfi,
      texto: seleccion.texto,
      color: coloresSubrayado.first,
    );
    if (!conNota || !mounted) return;
    await editarAnotacion(
      context,
      _anotaciones,
      Anotacion(
        id: id,
        libroId: widget.libro.id,
        tipo: TipoAnotacion.subrayado,
        localizador: seleccion.cfi,
        texto: seleccion.texto,
        nota: null,
        color: coloresSubrayado.first,
        creadaEn: DateTime.now(),
      ),
    );
  }

  Future<void> _enviar(String accion, String texto) async {
    final mensajes = ScaffoldMessenger.of(context);
    if (!await _plataforma.accionTexto(accion, texto)) {
      mensajes.showSnackBar(
        const SnackBar(content: Text('No hay ninguna app que pueda hacerlo.')),
      );
    }
  }

  /// Tocar un subrayado abre su nota para editarla o eliminarlo.
  void _alTocarSubrayado(String cfi) {
    for (final subrayado in _subrayados) {
      if (subrayado.localizador == cfi) {
        editarAnotacion(context, _anotaciones, subrayado);
        return;
      }
    }
  }

  void _alternarModo() {
    final nuevo = _motor.modo.value == ModoTexto.paginado
        ? ModoTexto.desplazamiento
        : ModoTexto.paginado;
    _motor.cambiarModo(nuevo);
    _preferencias.guardar(ClavesPreferencias.lectorTextoModo, nuevo.name);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: _motor.error,
      builder: (context, error, _) {
        if (error != null) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.libro.tituloVisible)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(error, textAlign: TextAlign.center),
              ),
            ),
          );
        }
        return MarcoLector(
          engine: _motor,
          libro: widget.libro,
          vista: _vista,
          barrasVisibles: _barrasVisibles,
          control: _control,
          tipografia: true,
          acciones: [
            ValueListenableBuilder<ModoTexto>(
              valueListenable: _motor.modo,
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
  const _VistaFoliate({required this.motor, required this.menu});

  final FoliateReaderEngine motor;
  final ContextMenu menu;

  @override
  Widget build(BuildContext context) {
    return InAppWebView(
      initialUrlRequest: URLRequest(url: FoliateReaderEngine.paginaLector),
      initialSettings: InAppWebViewSettings(
        // Todo el contenido se sirve desde dentro de la app; el WebView no
        // puede leer archivos del dispositivo por su cuenta ni usar la red.
        webViewAssetLoader: WebViewAssetLoader(
          domain: FoliateReaderEngine.dominio,
          pathHandlers: motor.manejadores,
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
      contextMenu: menu,
      // El WebView se queda con los gestos: deslizar pasa de página.
      gestureRecognizers: {
        Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
      },
      onWebViewCreated: motor.conectar,
      onConsoleMessage: (_, mensaje) {
        if (kDebugMode) debugPrint('Lector (JS): ${mensaje.message}');
      },
    );
  }
}
