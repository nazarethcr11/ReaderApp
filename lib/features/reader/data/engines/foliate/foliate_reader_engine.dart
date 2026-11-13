import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../domain/ajustes_lectura.dart';
import '../../../domain/reader_engine.dart';

/// Forma de presentar un libro de texto adaptable.
enum ModoTexto {
  /// Hoja a hoja.
  paginado,

  /// Capítulo continuo con desplazamiento vertical.
  desplazamiento,
}

/// Texto seleccionado por el usuario y su posición en el libro.
typedef SeleccionTexto = ({String cfi, String texto});

/// Subrayado que debe verse en pantalla.
typedef SubrayadoVisible = ({String cfi, int color});

/// Entrega un archivo a la página del lector cuando esta lo pide.
class _ManejadorArchivos extends CustomPathHandler {
  _ManejadorArchivos(String ruta, this._leer) : super(path: ruta);

  /// Recibe la parte de la URL que sigue a la ruta registrada.
  final Future<Uint8List?> Function(String resto) _leer;

  @override
  Future<WebResourceResponse?> handle(String path) async {
    // Con `data` nulo la página recibe un 404.
    return WebResourceResponse(
      contentType: 'application/octet-stream',
      data: await _leer(path),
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
/// (foliate-js, la página del lector y las fuentes incluidas), [rutaLibro]
/// el libro abierto y [rutaFuentes] las fuentes cargadas por el usuario. Se
/// eligió esto frente a un servidor local en loopback porque no abre ningún
/// puerto (otra app no puede pedir el libro), no necesita el permiso de
/// internet y da a la página un origen `https`, imprescindible para que
/// funcionen los módulos de JavaScript de foliate-js.
class FoliateReaderEngine implements ReaderEngine {
  FoliateReaderEngine({
    ModoTexto modo = ModoTexto.paginado,
    required this._ajustes,
    required this.directorioFuentes,
  }) : modo = ValueNotifier(modo);

  /// Dominio que `WebViewAssetLoader` reserva para contenido local.
  static const dominio = 'appassets.androidplatform.net';
  static const rutaLibro = '/libro/';
  static const rutaFuentes = '/fuentes/';

  /// Los assets de Flutter se empaquetan bajo `flutter_assets/`.
  static const _assets = '/assets/flutter_assets/assets';
  static final paginaLector = WebUri(
    'https://$dominio$_assets/lector/index.html',
  );

  /// Carpeta privada con las fuentes `.ttf`/`.otf` que cargó el usuario.
  final String directorioFuentes;

  final ValueNotifier<ModoTexto> modo;

  /// Motivo por el que no se pudo abrir el libro; null si todo va bien.
  final error = ValueNotifier<String?>(null);

  /// Se llama al tocar el centro de la pantalla.
  VoidCallback? alTocarCentro;

  /// Se llama al tocar un subrayado, con su CFI.
  void Function(String cfi)? alTocarSubrayado;

  late final List<PathHandler> manejadores = [
    AssetsPathHandler(path: '/assets/'),
    _ManejadorArchivos(rutaLibro, (_) => _leer(_ruta)),
    _ManejadorArchivos(rutaFuentes, (resto) {
      // Solo el nombre del archivo: nunca una ruta fuera de la carpeta.
      final nombre = Uri.decodeComponent(resto).split('/').last;
      return _leer('$directorioFuentes/$nombre');
    }),
  ];

  final _posicion = ValueNotifier<PosicionLectura?>(null);
  final _busqueda = ValueNotifier<EstadoBusqueda>(EstadoBusqueda.vacio);
  final _listo = Completer<void>();

  static const _tiempoAgotado = 'tiempo agotado';

  /// Mide cuánto tarda en abrirse el libro (se anota en el registro).
  final _cronometro = Stopwatch();

  /// Milisegundos que tardó el WebView en cargar la página del lector.
  int _msPaginaLista = 0;
  Timer? _limite;

  InAppWebViewController? _web;
  AjustesLectura _ajustes;
  List<SubrayadoVisible> _subrayados = const [];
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
    _cronometro.start();
    // Si el WebView no llega a abrir el libro, se avisa en vez de dejar la
    // pantalla en blanco para siempre.
    _limite = Timer(const Duration(seconds: 40), () {
      if (!_abierto && !_cerrado && error.value == null) {
        _fallar(_tiempoAgotado);
      }
    });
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
  Future<void> applySettings(AjustesLectura ajustes) {
    _ajustes = ajustes;
    return _js('window.lector.aplicarAjustes(ajustes);', {
      'ajustes': _paraLaPagina(ajustes),
    });
  }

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
    _limite?.cancel();
    // Sin esta referencia, el WebView y la memoria del libro se liberan al
    // desmontarse el widget.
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

  /// Texto que el usuario tiene seleccionado, o null.
  Future<SeleccionTexto?> seleccionActual() async {
    final datos = await _jsConValor('return window.lector.seleccionActual();');
    if (datos is! Map) return null;
    final cfi = datos['cfi'] as String?;
    final texto = (datos['texto'] as String?)?.trim();
    if (cfi == null || texto == null || texto.isEmpty) return null;
    return (cfi: cfi, texto: texto);
  }

  Future<void> limpiarSeleccion() => _js('window.lector.limpiarSeleccion();');

  /// Deja en pantalla exactamente estos subrayados.
  Future<void> ponerSubrayados(List<SubrayadoVisible> subrayados) {
    _subrayados = subrayados;
    return _js('window.lector.sincronizarSubrayados(lista);', {
      'lista': [
        for (final s in subrayados) {'cfi': s.cfi, 'color': _css(s.color)},
      ],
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
      )
      ..addJavaScriptHandler(
        handlerName: 'subrayado',
        callback: (List<dynamic> datos) {
          alTocarSubrayado?.call(datos.first as String);
        },
      );
  }

  // ------------------------------------------------------------ Internos

  static String _css(int argb) =>
      '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  /// Traduce los ajustes a lo que entiende `aplicarAjustes` en `puente.js`.
  Map<String, Object?> _paraLaPagina(AjustesLectura a) {
    String? familia;
    var fuentes = const <Map<String, String>>[];
    if (a.fuente.startsWith(FuenteLectura.prefijoPropia)) {
      final archivo = a.fuente.substring(FuenteLectura.prefijoPropia.length);
      familia = 'Fuente propia';
      fuentes = [
        {
          'url': '$rutaFuentes${Uri.encodeComponent(archivo)}',
          'peso': 'normal',
          'estilo': 'normal',
        },
      ];
    } else {
      for (final fuente in FuenteLectura.incluidas) {
        if (fuente.id != a.fuente) continue;
        familia = fuente.nombre;
        fuentes = [
          for (final f in fuente.archivos)
            {
              'url': '$_assets/fuentes/${f.archivo}',
              'peso': f.peso,
              'estilo': f.estilo,
            },
        ];
      }
    }
    return {
      'colorFondo': _css(a.colorFondo),
      'colorTexto': _css(a.colorTexto),
      'oscuro': a.esOscuro,
      'tamanoFuente': a.tamanoFuente,
      'interlineado': a.interlineado,
      'margen': a.margen,
      'justificar': a.justificar,
      'sangria': a.sangria,
      'espaciado': a.espaciadoParrafos,
      'animacion': a.animacion.name,
      'familia': familia,
      'fuentes': fuentes,
    };
  }

  Future<Uint8List?> _leer(String? ruta) async {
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
    _msPaginaLista = _cronometro.elapsedMilliseconds;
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
            'ajustes': _paraLaPagina(_ajustes),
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
      _limite?.cancel();
      debugPrint(
        'Lector: libro abierto en ${_cronometro.elapsedMilliseconds} ms '
        '(página lista a los $_msPaginaLista ms; ${datos['tiempos']})',
      );
      if (!_listo.isCompleted) _listo.complete();
      // Los subrayados pudieron llegar antes de que el libro estuviera listo.
      if (_subrayados.isNotEmpty) await ponerSubrayados(_subrayados);
    } catch (e) {
      // El canal con el WebView puede fallar de formas que no controlamos
      // (página destruida, respuesta inesperada): se muestra como error.
      if (!_cerrado) _fallar('$e');
    }
  }

  /// Muestra un mensaje comprensible en lugar del error técnico.
  void _fallar(String? detalle) {
    _limite?.cancel();
    final tecnico = detalle ?? '';
    final String causa;
    if (tecnico.contains('not supported') ||
        tecnico.contains('File not found')) {
      causa = 'El archivo no tiene un formato de libro reconocible.';
    } else if (tecnico == _tiempoAgotado) {
      causa =
          'El libro tarda demasiado en abrirse. Puede ser demasiado '
          'grande para este dispositivo.';
    } else {
      causa = 'El archivo puede estar dañado o incompleto.';
    }
    error.value =
        'No se pudo abrir el libro.\n\n$causa'
        '${tecnico.isEmpty || tecnico == _tiempoAgotado ? '' : '\n\nDetalle: $tecnico'}';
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
      capitulo: datos['capitulo'] as String?,
      fraccionCapitulo: (datos['fraccionCapitulo'] as num?)?.toDouble(),
      minutosCapitulo: (datos['minutosCapitulo'] as num?)?.toDouble(),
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
    await _jsConValor(cuerpo, argumentos);
  }

  Future<Object?> _jsConValor(
    String cuerpo, [
    Map<String, dynamic> argumentos = const {},
  ]) async {
    final web = _web;
    if (_cerrado || web == null || !_abierto) return null;
    try {
      final resultado = await web.callAsyncJavaScript(
        functionBody: cuerpo,
        arguments: argumentos,
      );
      return resultado?.value as Object?;
    } catch (e) {
      // El WebView se cerró a mitad de la llamada: no hay nada que hacer.
      debugPrint('Lector: llamada a la página descartada ($e)');
      return null;
    }
  }
}
