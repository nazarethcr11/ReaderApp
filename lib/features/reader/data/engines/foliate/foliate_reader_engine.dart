import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../domain/reader_engine.dart';

/// Forma de presentar un libro de texto adaptable.
enum ModoTexto {
  /// Hoja a hoja, con animación de deslizamiento.
  paginado,

  /// Capítulo continuo con desplazamiento vertical.
  desplazamiento,
}

/// Aspecto del texto. Hoy solo se usan los colores del tema; los demás campos
/// son los puntos de enganche de la futura personalización tipográfica (la
/// página del lector ya sabe aplicarlos, ver `assets/lector/puente.js`).
class EstiloLectura {
  const EstiloLectura({
    required this.colorFondo,
    required this.colorTexto,
    required this.oscuro,
    this.tamanoFuente,
    this.interlineado,
    this.familia,
    this.justificar,
  });

  /// Colores en formato CSS (`#rrggbb`).
  final String colorFondo;
  final String colorTexto;

  final bool oscuro;

  /// Tamaño de letra en píxeles. Null: el del libro.
  final double? tamanoFuente;

  /// Altura de línea como múltiplo del tamaño de letra. Null: la del libro.
  final double? interlineado;

  /// Familia tipográfica CSS. Null: la del libro.
  final String? familia;

  /// Justificar el texto. Null: lo que diga el libro.
  final bool? justificar;

  Map<String, Object?> aMapa() => {
    'colorFondo': colorFondo,
    'colorTexto': colorTexto,
    'oscuro': oscuro,
    'tamanoFuente': tamanoFuente,
    'interlineado': interlineado,
    'familia': familia,
    'justificar': justificar,
  };
}

/// Entrega el archivo del libro a la página del lector cuando esta lo pide.
class _ManejadorLibro extends CustomPathHandler {
  _ManejadorLibro(this._leer) : super(path: FoliateReaderEngine.rutaLibro);

  final Future<Uint8List?> Function() _leer;

  @override
  Future<WebResourceResponse?> handle(String path) async {
    // Con `data` nulo la página recibe un 404.
    return WebResourceResponse(
      contentType: 'application/octet-stream',
      data: await _leer(),
    );
  }
}

/// Motor de lectura para EPUB, MOBI, AZW3 y FB2 sobre foliate-js, que se
/// ejecuta dentro de un WebView.
///
/// Cómo llegan los archivos al WebView, sin internet: el WebView no carga
/// nada de la red. Todas sus peticiones van a un dominio reservado
/// ([dominio]) que Android intercepta dentro de la propia app
/// (`WebViewAssetLoader`): `/assets/` devuelve los archivos empaquetados
/// (foliate-js y la página del lector) y [rutaLibro] devuelve el libro
/// abierto. Se eligió esto frente a un servidor local en loopback porque no
/// abre ningún puerto (otra app no puede pedir el libro), no necesita el
/// permiso de internet y da a la página un origen `https`, imprescindible
/// para que funcionen los módulos de JavaScript de foliate-js.
class FoliateReaderEngine implements ReaderEngine {
  FoliateReaderEngine({
    ModoTexto modo = ModoTexto.paginado,
    required this._estilo,
  }) : modo = ValueNotifier(modo);

  /// Dominio que `WebViewAssetLoader` reserva para contenido local.
  static const dominio = 'appassets.androidplatform.net';
  static const rutaLibro = '/libro/';

  /// Los assets de Flutter se empaquetan bajo `flutter_assets/`.
  static final paginaLector = WebUri(
    'https://$dominio/assets/flutter_assets/assets/lector/index.html',
  );

  final ValueNotifier<ModoTexto> modo;

  /// Motivo por el que no se pudo abrir el libro; null si todo va bien.
  final error = ValueNotifier<String?>(null);

  /// Se llama al tocar el centro de la pantalla.
  VoidCallback? alTocarCentro;

  late final PathHandler manejadorLibro = _ManejadorLibro(_leerLibro);

  final _posicion = ValueNotifier<PosicionLectura?>(null);
  final _busqueda = ValueNotifier<EstadoBusqueda>(EstadoBusqueda.vacio);
  final _listo = Completer<void>();

  InAppWebViewController? _web;
  EstiloLectura _estilo;
  List<EntradaIndice> _indice = const [];
  String? _ruta;
  String? _posicionInicial;
  bool _abierto = false;
  bool _cerrado = false;

  // -------------------------------------------------------- ReaderEngine

  @override
  Future<void> open(String ruta, {String? posicionInicial}) {
    _ruta = ruta;
    _posicionInicial = posicionInicial;
    return _listo.future;
  }

  @override
  ValueListenable<PosicionLectura?> get currentPosition => _posicion;

  @override
  double get totalProgress => _posicion.value?.progreso ?? 0;

  @override
  ValueListenable<EstadoBusqueda> get searchState => _busqueda;

  @override
  Future<void> goTo(String localizador) =>
      _js('await window.lector.irA(destino);', {'destino': localizador});

  @override
  Future<void> goToIndex(int indice) {
    final total = _posicion.value?.total ?? 1;
    return _js('await window.lector.irAFraccion(fraccion);', {
      'fraccion': (indice - 1) / math.max(1, total),
    });
  }

  @override
  Future<void> nextPage() => _js('await window.lector.pasar(1);');

  @override
  Future<void> previousPage() => _js('await window.lector.pasar(-1);');

  @override
  Future<List<EntradaIndice>> toc() async {
    await _listo.future;
    return _indice;
  }

  @override
  void search(String consulta) {
    // No se espera: los resultados llegan por el aviso `busqueda`.
    _js('window.lector.buscar(consulta);', {'consulta': consulta.trim()});
  }

  @override
  Future<void> searchNext() => _js('await window.lector.moverBusqueda(1);');

  @override
  Future<void> searchPrevious() =>
      _js('await window.lector.moverBusqueda(-1);');

  @override
  void dispose() {
    _cerrado = true;
    _web = null;
    if (!_listo.isCompleted) _listo.complete();
    modo.dispose();
    error.dispose();
    _posicion.dispose();
    _busqueda.dispose();
  }

  // ----------------------------------------------------- Propias del motor

  Future<void> cambiarModo(ModoTexto nuevo) {
    modo.value = nuevo;
    return _js('window.lector.cambiarModo(modo);', {'modo': nuevo.name});
  }

  /// Cambia el aspecto del texto (punto de enganche de la tipografía).
  Future<void> aplicarEstilo(EstiloLectura estilo) {
    _estilo = estilo;
    return _js('window.lector.aplicarEstilo(estilo);', {
      'estilo': estilo.aMapa(),
    });
  }

  /// Parámetro `onWebViewCreated` del WebView: registra los avisos que envía
  /// la página del lector.
  void conectar(InAppWebViewController web) {
    if (_cerrado) return;
    _web = web;
    web
      ..addJavaScriptHandler(
        handlerName: 'listo',
        callback: (List<dynamic> _) {
          _abrirLibro();
        },
      )
      ..addJavaScriptHandler(
        handlerName: 'ubicacion',
        callback: (List<dynamic> datos) {
          _alReubicar(datos.first as Map<dynamic, dynamic>);
        },
      )
      ..addJavaScriptHandler(
        handlerName: 'toque',
        callback: (List<dynamic> _) {
          alTocarCentro?.call();
        },
      )
      ..addJavaScriptHandler(
        handlerName: 'busqueda',
        callback: (List<dynamic> datos) {
          _alCambiarBusqueda(datos.first as Map<dynamic, dynamic>);
        },
      );
  }

  // ------------------------------------------------------------ Internos

  Future<Uint8List?> _leerLibro() async {
    final ruta = _ruta;
    if (ruta == null) return null;
    try {
      return await File(ruta).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  Future<void> _abrirLibro() async {
    final web = _web;
    final ruta = _ruta;
    if (_cerrado || web == null || ruta == null || _abierto) return;
    try {
      final resultado = await web.callAsyncJavaScript(
        functionBody: 'return await window.lector.abrir(opciones);',
        arguments: {
          'opciones': {
            // El nombre lleva la extensión: foliate-js la usa para
            // distinguir algunos formatos (p. ej. `.fb2.zip`).
            'url': '${rutaLibro}archivo',
            'nombre': ruta.substring(ruta.lastIndexOf('/') + 1).toLowerCase(),
            'posicion': _posicionInicial,
            'modo': modo.value.name,
            'estilo': _estilo.aMapa(),
          },
        },
      );
      if (_cerrado) return;
      if (resultado == null || resultado.error != null) {
        _fallar(resultado?.error);
        return;
      }
      final datos = resultado.value as Map<dynamic, dynamic>;
      _indice = [
        for (final entrada in datos['indice'] as List<dynamic>)
          EntradaIndice(
            titulo: (entrada as Map<dynamic, dynamic>)['titulo'] as String,
            nivel: (entrada['nivel'] as num).toInt(),
            localizador: entrada['destino'] as String?,
          ),
      ];
      _abierto = true;
      if (!_listo.isCompleted) _listo.complete();
    } catch (e) {
      // El canal con el WebView puede fallar de formas que no controlamos
      // (página destruida, respuesta inesperada): se muestra como error.
      if (!_cerrado) _fallar('$e');
    }
  }

  void _fallar(String? detalle) {
    error.value = detalle == null || detalle.isEmpty
        ? 'No se pudo abrir el libro.'
        : 'No se pudo abrir el libro.\n\n$detalle';
    if (!_listo.isCompleted) _listo.complete();
  }

  void _alReubicar(Map<dynamic, dynamic> datos) {
    if (_cerrado) return;
    final total = math.max(1, (datos['total'] as num).toInt());
    final fraccion = (datos['fraccion'] as num).toDouble();
    // foliate-js numera las ubicaciones desde 0. Al final del libro la
    // fracción llega a 1 aunque la ubicación se quede una unidad antes.
    final indice = fraccion >= 0.999
        ? total
        : ((datos['actual'] as num).toInt() + 1).clamp(1, total);
    _posicion.value = PosicionLectura(
      localizador: datos['cfi'] as String? ?? '',
      indice: indice,
      total: total,
    );
  }

  void _alCambiarBusqueda(Map<dynamic, dynamic> datos) {
    if (_cerrado) return;
    final actual = (datos['actual'] as num).toInt();
    _busqueda.value = EstadoBusqueda(
      consulta: datos['consulta'] as String? ?? '',
      total: (datos['total'] as num).toInt(),
      actual: actual < 0 ? null : actual,
      buscando: datos['buscando'] as bool? ?? false,
    );
  }

  /// Ejecuta JavaScript en la página del lector, si hay un libro abierto.
  Future<void> _js(
    String cuerpo, [
    Map<String, dynamic> argumentos = const {},
  ]) async {
    final web = _web;
    if (_cerrado || web == null || !_abierto) return;
    try {
      await web.callAsyncJavaScript(
        functionBody: cuerpo,
        arguments: argumentos,
      );
    } catch (e) {
      // El WebView se cerró a mitad de la llamada: no hay nada que hacer.
      debugPrint('Lector: llamada a la página descartada ($e)');
    }
  }
}
