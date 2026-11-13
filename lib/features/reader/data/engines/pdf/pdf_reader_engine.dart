import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../domain/ajustes_lectura.dart';
import '../../../domain/reader_engine.dart';
import 'disposicion_pdf.dart';
import 'recorte_margenes.dart';

/// Controlador del visor que deja al motor decidir cómo se muestra una zona
/// (lo usa la búsqueda de pdfrx para ir a cada coincidencia).
class _ControladorPdf extends PdfViewerController {
  /// Si devuelve un futuro, sustituye al comportamiento normal.
  Future<void>? Function(Rect zona)? interceptarVisible;

  @override
  Future<void> ensureVisible(
    Rect rect, {
    Duration duration = const Duration(milliseconds: 200),
    double margin = 0,
  }) {
    return interceptarVisible?.call(rect) ??
        super.ensureVisible(rect, duration: duration, margin: margin);
  }
}

/// Motor de lectura de PDF sobre pdfrx (PDFium).
///
/// pdfrx dibuja mediante un widget (`PdfViewer`), así que este motor es el
/// "cerebro" de ese widget: decide dónde va cada página, cómo se navega y
/// cómo responden los gestos. El widget lo crea `LectorPdf` pasándole los
/// métodos de esta clase como parámetros.
///
/// Rendimiento: pdfrx solo renderiza las páginas visibles y las vecinas (una
/// pantalla de margen) y libera el resto al superar su límite de memoria, por
/// lo que el coste no depende del número de páginas del documento.
class PdfReaderEngine implements ReaderEngine {
  PdfReaderEngine({
    ModoPdf modo = ModoPdf.pagina,
    bool recortarMargenes = false,
  }) : modo = ValueNotifier(modo),
       recortar = ValueNotifier(recortarMargenes) {
    _controlador.interceptarVisible = _alMostrarCoincidencia;
  }

  static const escalaMaxima = 8.0;
  static const _duracion = Duration(milliseconds: 220);
  static const _factorDobleToque = 2.5;

  /// Ancho en píxeles de la imagen con la que se miden los márgenes.
  static const _anchoMuestra = 96;

  final _controlador = _ControladorPdf();
  final ValueNotifier<ModoPdf> modo;
  final ValueNotifier<bool> recortar;

  /// Páginas con los colores invertidos (temas oscuros).
  final invertirColores = ValueNotifier<bool>(false);

  /// Se llama al tocar el centro de la pantalla (muestra u oculta las barras).
  VoidCallback? alTocarCentro;

  final _posicion = ValueNotifier<PosicionLectura?>(null);
  final _busqueda = ValueNotifier<EstadoBusqueda>(EstadoBusqueda.vacio);
  final _listo = Completer<void>();

  /// Mide cuánto tarda en abrirse el PDF (se anota en el registro).
  final _cronometro = Stopwatch();

  /// Zona con contenido de cada página ya medida, en fracciones de página.
  /// Un valor null significa "medida, sin márgenes que recortar".
  final _recortes = <int, Rect?>{};

  /// Destinos del índice; su posición es el número del localizador `dest:N`.
  final _destinos = <PdfDest>[];

  Future<List<EntradaIndice>>? _indice;
  PdfTextSearcher? _buscador;
  String _consulta = '';
  Size _vista = Size.zero;
  int _paginaAlEmpezarGesto = 1;
  bool _cerrado = false;

  String? _ruta;
  int _paginaInicial = 1;

  // ---------------------------------------------------------------- Datos

  PdfViewerController get controlador => _controlador;

  String get ruta => _ruta!;

  int get paginaInicial => _paginaInicial;

  /// En modo página el zoom mínimo es el de página entera; en continuo se
  /// permite alejar para ver una página alta completa.
  double get escalaMinima => modo.value == ModoPdf.pagina ? 1.0 : 0.3;

  bool get _preparado => !_cerrado && _controlador.isReady && !_vista.isEmpty;

  int get _total => _controlador.pageCount;

  int get _pagina => _controlador.pageNumber ?? _paginaInicial;

  Rect _rectDe(int pagina) => _controlador.layout.pageLayouts[pagina - 1];

  // -------------------------------------------------------- ReaderEngine

  @override
  Future<void> open(String ruta, {String? posicionInicial}) {
    _cronometro.start();
    _ruta = ruta;
    _paginaInicial = math.max(1, int.tryParse(posicionInicial ?? '') ?? 1);
    return _listo.future;
  }

  @override
  ValueListenable<PosicionLectura?> get currentPosition => _posicion;

  @override
  double get totalProgress => _posicion.value?.progreso ?? 0;

  @override
  ValueListenable<EstadoBusqueda> get searchState => _busqueda;

  @override
  Future<void> goTo(String localizador) async {
    if (!_preparado) return;
    if (localizador.startsWith('dest:')) {
      final i = int.tryParse(localizador.substring('dest:'.length));
      if (i == null || i < 0 || i >= _destinos.length) return;
      final destino = _destinos[i];
      if (modo.value == ModoPdf.pagina) {
        await _irAPagina(destino.pageNumber);
      } else {
        // En continuo se respeta la altura exacta dentro de la página.
        await _controlador.goToDest(destino);
      }
      return;
    }
    final pagina = int.tryParse(localizador);
    if (pagina != null) await _irAPagina(pagina);
  }

  @override
  Future<void> goToIndex(int indice) => _irAPagina(indice);

  @override
  Future<void> nextPage() => pasarPagina(1);

  @override
  Future<void> previousPage() => pasarPagina(-1);

  /// De los ajustes de lectura, un PDF solo usa el tema: con fondo oscuro se
  /// invierten los colores de las páginas.
  @override
  Future<void> applySettings(AjustesLectura ajustes) async {
    if (!_cerrado) invertirColores.value = ajustes.esOscuro;
  }

  @override
  Future<List<EntradaIndice>> toc() => _indice ??= _cargarIndice();

  Future<List<EntradaIndice>> _cargarIndice() async {
    await _listo.future;
    final entradas = <EntradaIndice>[];
    void recorrer(List<PdfOutlineNode> nodos, int nivel) {
      for (final nodo in nodos) {
        String? localizador;
        final destino = nodo.dest;
        if (destino != null) {
          localizador = 'dest:${_destinos.length}';
          _destinos.add(destino);
        }
        entradas.add(
          EntradaIndice(
            titulo: nodo.title,
            nivel: nivel,
            localizador: localizador,
          ),
        );
        recorrer(nodo.children, nivel + 1);
      }
    }

    if (_cerrado || !_controlador.isReady) return entradas;
    recorrer(await _controlador.document.loadOutline(), 0);
    return entradas;
  }

  @override
  void search(String consulta) {
    _consulta = consulta.trim();
    final buscador = _buscador;
    if (buscador == null) return;
    if (_consulta.isEmpty) {
      buscador.resetTextSearch();
      _busqueda.value = EstadoBusqueda.vacio;
    } else {
      buscador.startTextSearch(_consulta, caseInsensitive: true);
    }
  }

  @override
  Future<void> searchNext() async => _buscador?.goToNextMatch();

  @override
  Future<void> searchPrevious() async => _buscador?.goToPrevMatch();

  @override
  void dispose() {
    _cerrado = true;
    // Quien esperase al documento (p. ej. el índice) no debe quedar colgado
    // si el PDF nunca llegó a abrirse.
    if (!_listo.isCompleted) _listo.complete();
    _buscador
      ?..removeListener(_alCambiarBusqueda)
      ..dispose();
    modo.dispose();
    recortar.dispose();
    invertirColores.dispose();
    _posicion.dispose();
    _busqueda.dispose();
  }

  // ------------------------------------------- Enlaces con el `PdfViewer`

  /// Parámetro `layoutPages` del visor.
  PdfPageLayout disponerPaginas(List<PdfPage> paginas, PdfViewerParams _) {
    final disposicion = calcularDisposicion(
      paginas: [for (final p in paginas) Size(p.width, p.height)],
      vista: _vista,
      modo: modo.value,
    );
    return PdfPageLayout(
      pageLayouts: disposicion.paginas,
      documentSize: disposicion.documento,
    );
  }

  /// Tamaño del visor. Se llama al construir, antes de que el visor calcule
  /// su disposición; tras un giro de pantalla recoloca la página actual.
  void alCambiarVista(Size vista) {
    if (vista == _vista) return;
    final primeraVez = _vista.isEmpty;
    _vista = vista;
    if (primeraVez || !_controlador.isReady) return;
    final pagina = _pagina;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _irAPagina(pagina, animar: false, zoomContinuo: _baseContinuo().zoom);
    });
  }

  /// Parámetro `onViewerReady`.
  void alEstarListo(PdfDocument documento, PdfViewerController _) {
    if (_cerrado) return;
    _buscador ??= PdfTextSearcher(_controlador)
      ..addListener(_alCambiarBusqueda);
    _actualizarPosicion(_pagina);
    if (!_listo.isCompleted) {
      debugPrint(
        'Lector: PDF abierto en ${_cronometro.elapsedMilliseconds} ms',
      );
      _listo.complete();
    }
    _irAPagina(_paginaInicial, animar: false, zoomContinuo: 1);
  }

  /// Parámetro `onPageChanged`.
  void alCambiarPagina(int? pagina) {
    if (pagina != null) _actualizarPosicion(pagina);
  }

  void _actualizarPosicion(int pagina) {
    if (_cerrado || !_controlador.isReady) return;
    _posicion.value = PosicionLectura(
      localizador: '$pagina',
      indice: pagina,
      total: _total,
    );
  }

  /// Parámetro `pagePaintCallbacks`: resalta las coincidencias de búsqueda.
  void pintarCoincidencias(Canvas lienzo, Rect rectPagina, PdfPage pagina) {
    _buscador?.pageTextMatchPaintCallback(lienzo, rectPagina, pagina);
  }

  void _alCambiarBusqueda() {
    final buscador = _buscador;
    if (_cerrado || buscador == null) return;
    _busqueda.value = EstadoBusqueda(
      consulta: _consulta,
      total: buscador.matches.length,
      actual: buscador.currentIndex,
      buscando: buscador.isSearching,
    );
  }

  /// La búsqueda pide mostrar una coincidencia. En modo página se va a la
  /// página que la contiene, bien encuadrada, en vez de desplazar lo justo.
  Future<void>? _alMostrarCoincidencia(Rect zona) {
    if (!_preparado || modo.value != ModoPdf.pagina) return null;
    return _irAPagina((zona.center.dx / _vista.width).floor() + 1);
  }

  /// Parámetro `onGeneralTap`. Bordes: pasar página; centro: barras;
  /// doble toque: ampliar o volver al ajuste.
  bool alTocar(
    BuildContext _,
    PdfViewerController _,
    PdfViewerGeneralTapHandlerDetails detalles,
  ) {
    switch (detalles.type) {
      case PdfViewerGeneralTapType.doubleTap:
        _alDobleToque(detalles.localPosition);
      case PdfViewerGeneralTapType.tap:
        final x = _vista.isEmpty
            ? 0.5
            : detalles.localPosition.dx / _vista.width;
        if (x < 0.25) {
          pasarPagina(-1);
        } else if (x > 0.75) {
          pasarPagina(1);
        } else {
          alTocarCentro?.call();
        }
      case PdfViewerGeneralTapType.longPress:
      case PdfViewerGeneralTapType.secondaryTap:
        break;
    }
    return true; // El visor no debe hacer nada más con el toque.
  }

  /// Parámetro `onInteractionStart`.
  void alEmpezarGesto(ScaleStartDetails _) {
    if (_preparado) _paginaAlEmpezarGesto = _pagina;
  }

  /// Parámetro `onInteractionEnd`. En modo página, al soltar el dedo la vista
  /// se encaja en una página, como al pasar una hoja.
  void alTerminarGesto(ScaleEndDetails detalles) {
    if (!_preparado || modo.value != ModoPdf.pagina) return;
    final origen = _paginaAlEmpezarGesto.clamp(1, _total);
    // Con la página ampliada el dedo la mueve libremente, sin cambiar de hoja.
    if (_controlador.currentZoom > _zoomInicioPagina(origen) * 1.05) return;

    final velocidad = detalles.velocity.pixelsPerSecond.dx;
    final int destino;
    if (velocidad.abs() > 350) {
      // Gesto rápido: basta para pasar aunque se haya arrastrado poco.
      destino = origen + (velocidad < 0 ? 1 : -1);
    } else {
      // Gesto lento: gana la página que ocupa el centro de la pantalla.
      destino = (_controlador.centerPosition.dx / _vista.width).floor() + 1;
    }
    final pagina = destino.clamp(origen - 1, origen + 1);
    // El visor arranca su inercia justo después de este aviso. Se espera a
    // que lo haga para detenerla; si no, la inercia pisaría el encaje.
    scheduleMicrotask(() => _irAPagina(pagina));
  }

  // -------------------------------------------------- Acciones del lector

  /// Avanza ([delta] = 1) o retrocede (-1). En continuo se mueve casi una
  /// pantalla, para no perder el hilo de la lectura.
  Future<void> pasarPagina(int delta) async {
    if (!_preparado) return;
    if (modo.value == ModoPdf.pagina) {
      await _irAPagina(_pagina + delta);
      return;
    }
    final zoom = _controlador.currentZoom;
    final salto = Offset(0, delta * 0.85 * _vista.height / zoom);
    await _ir(
      _controlador.calcMatrixFor(
        _controlador.centerPosition + salto,
        zoom: zoom,
      ),
    );
  }

  Future<void> cambiarModo(ModoPdf nuevo) async {
    if (!_preparado || nuevo == modo.value) return;
    final pagina = _pagina;
    modo.value = nuevo;
    // El visor se reconstruye con el nuevo modo; después se recoloca.
    await WidgetsBinding.instance.endOfFrame;
    if (_cerrado) return;
    _controlador.invalidate();
    await WidgetsBinding.instance.endOfFrame;
    await _irAPagina(pagina, animar: false, zoomContinuo: 1);
    if (nuevo == ModoPdf.continuo && recortar.value) {
      await _aplicarBaseContinuo(animar: false);
    }
  }

  /// Activa o desactiva el recorte de márgenes (zoom a la zona con contenido).
  Future<void> cambiarRecorte(bool activo) async {
    recortar.value = activo;
    if (!_preparado) return;
    if (modo.value == ModoPdf.pagina) {
      await _irAPagina(_pagina);
    } else {
      await _aplicarBaseContinuo();
    }
  }

  Future<void> ajustarAncho() async {
    if (!_preparado) return;
    if (modo.value == ModoPdf.continuo) {
      await _aplicarBaseContinuo();
      return;
    }
    final rect = _rectDe(_pagina);
    final zoom = (_vista.width / rect.width).clamp(1.0, escalaMaxima);
    await _ir(
      _controlador.calcMatrixFor(
        Offset(rect.center.dx, rect.top + _vista.height / (2 * zoom)),
        zoom: zoom,
      ),
    );
  }

  Future<void> ajustarPagina() async {
    if (!_preparado) return;
    final pagina = _pagina;
    if (modo.value == ModoPdf.pagina) {
      await _ir(_controlador.calcMatrixFor(_centroRanura(pagina), zoom: 1));
      return;
    }
    final rect = _rectDe(pagina);
    final zoom = math.min(1.0, _vista.height / rect.height);
    await _ir(
      _controlador.calcMatrixFor(
        Offset(_vista.width / 2, rect.center.dy),
        zoom: math.max(zoom, escalaMinima),
      ),
    );
  }

  // ------------------------------------------------------------ Internos

  Future<void> _ir(Matrix4 matriz, {bool animar = true}) async {
    if (_cerrado) return;
    _controlador.stopInteractiveViewerAnimation();
    await _controlador.goTo(
      _controlador.makeMatrixInSafeRange(matriz, forceClamp: true),
      duration: animar ? _duracion : Duration.zero,
    );
  }

  /// Va a [pagina]. En modo página la encuadra (entera o recortada); en
  /// continuo coloca su borde superior arriba, con [zoomContinuo] o, si no se
  /// indica, con el zoom que haya.
  Future<void> _irAPagina(
    int pagina, {
    bool animar = true,
    double? zoomContinuo,
  }) async {
    if (!_preparado) return;
    pagina = pagina.clamp(1, _total);
    if (modo.value == ModoPdf.pagina) {
      if (recortar.value) await _medirRecorte(pagina);
      if (!_preparado) return;
      await _ir(_matrizInicioPagina(pagina), animar: animar);
      return;
    }
    final zoom = zoomContinuo ?? _controlador.currentZoom;
    final centroX = zoomContinuo == null
        ? _controlador.centerPosition.dx
        : _vista.width / 2;
    await _ir(
      _controlador.calcMatrixFor(
        Offset(centroX, _rectDe(pagina).top + _vista.height / (2 * zoom)),
        zoom: zoom,
      ),
      animar: animar,
    );
  }

  Offset _centroRanura(int pagina) =>
      Offset((pagina - 0.5) * _vista.width, _vista.height / 2);

  /// Vista de reposo de una página en modo página: entera, o ampliada sobre
  /// su zona con contenido si el recorte está activo.
  Matrix4 _matrizInicioPagina(int pagina) {
    final recorte = recortar.value ? _recortes[pagina] : null;
    if (recorte == null) {
      return _controlador.calcMatrixFor(_centroRanura(pagina), zoom: 1);
    }
    final rect = _rectDe(pagina);
    return _controlador.calcMatrixForRect(
      Rect.fromLTRB(
        rect.left + recorte.left * rect.width,
        rect.top + recorte.top * rect.height,
        rect.left + recorte.right * rect.width,
        rect.top + recorte.bottom * rect.height,
      ),
    );
  }

  double _zoomInicioPagina(int pagina) => _matrizInicioPagina(pagina).zoom;

  /// Zoom y centro horizontal de reposo en modo continuo: ancho completo, o
  /// el ancho del contenido de la página actual si el recorte está activo.
  ({double zoom, double centroX}) _baseContinuo() {
    final recorte = recortar.value ? _recortes[_pagina] : null;
    if (recorte == null || recorte.width <= 0) {
      return (zoom: 1, centroX: _vista.width / 2);
    }
    return (
      zoom: (1 / recorte.width).clamp(1.0, escalaMaxima),
      centroX: recorte.center.dx * _vista.width,
    );
  }

  Future<void> _aplicarBaseContinuo({bool animar = true}) async {
    if (recortar.value) await _medirRecorte(_pagina);
    if (!_preparado) return;
    final base = _baseContinuo();
    // Se conserva lo que había en el borde superior de la pantalla.
    final arriba = _controlador.visibleRect.top;
    await _ir(
      _controlador.calcMatrixFor(
        Offset(base.centroX, arriba + _vista.height / (2 * base.zoom)),
        zoom: base.zoom,
      ),
      animar: animar,
    );
  }

  /// Renderiza la página en miniatura y mide dónde hay contenido.
  Future<void> _medirRecorte(int pagina) async {
    if (_recortes.containsKey(pagina)) return;
    Rect? contenido;
    try {
      final p = _controlador.pages[pagina - 1];
      final alto = math.max(1, (_anchoMuestra * p.height / p.width).round());
      final imagen = await p.render(
        width: _anchoMuestra,
        height: alto,
        fullWidth: _anchoMuestra.toDouble(),
        fullHeight: alto.toDouble(),
      );
      if (imagen != null) {
        try {
          contenido = detectarContenido(
            imagen.pixels,
            imagen.width,
            imagen.height,
          );
        } finally {
          imagen.dispose();
        }
      }
    } catch (_) {
      // Si la página no se puede renderizar, se muestra sin recortar.
    }
    _recortes[pagina] = contenido;
  }

  void _alDobleToque(Offset posicion) {
    if (!_preparado) return;
    final zoom = _controlador.currentZoom;
    if (modo.value == ModoPdf.pagina) {
      final inicio = _zoomInicioPagina(_pagina);
      if (zoom > inicio * 1.05) {
        _irAPagina(_pagina);
      } else {
        _ampliar(posicion, inicio);
      }
      return;
    }
    final base = _baseContinuo().zoom;
    if (zoom > base * 1.05) {
      _aplicarBaseContinuo();
    } else {
      _ampliar(posicion, base);
    }
  }

  void _ampliar(Offset posicion, double zoomBase) {
    _controlador.zoomOnLocalPosition(
      localPosition: posicion,
      newZoom: math.min(zoomBase * _factorDobleToque, escalaMaxima),
    );
  }
}
