import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/router/rutas.dart';
import '../../../../core/storage/plataforma_android.dart';
import '../../../../core/widgets/dialogos_seguimiento.dart';
import '../../../seguimiento/data/estadisticas_repository.dart';
import '../../../seguimiento/domain/reglas_seguimiento.dart';
import '../../../seguimiento/domain/servicio_estado_lectura.dart';
import '../../data/anotaciones_repository.dart';
import '../../data/preferencias_lector.dart';
import '../../domain/ajustes_lectura.dart';
import '../../domain/reader_engine.dart';
import 'barra_estado_lector.dart';
import 'panel_ajustes.dart';
import 'panel_anotaciones.dart';

/// Marco común de todos los lectores.
///
/// Pone alrededor del contenido: la barra superior (título, búsqueda, panel
/// lateral y acciones del formato), la inferior (progreso, "ir a página",
/// marcador y ajustes), el panel lateral (índice y anotaciones) y la barra de
/// estado. También aplica los ajustes de lectura (brillo, luz cálida,
/// pantalla encendida), atiende los botones de volumen y anota la sesión para
/// las estadísticas.
///
/// Solo depende de [ReaderEngine], así que sirve para cualquier formato.
class MarcoLector extends ConsumerStatefulWidget {
  const MarcoLector({
    super.key,
    required this.engine,
    required this.libro,
    required this.vista,
    required this.barrasVisibles,
    required this.control,
    this.tipografia = false,
    this.acciones = const [],
  });

  final ReaderEngine engine;
  final Libro libro;

  /// Widget que dibuja el contenido del libro.
  final Widget vista;

  /// La vista lo alterna cuando el usuario toca el centro de la pantalla.
  final ValueNotifier<bool> barrasVisibles;

  /// Ajustes de lectura del libro abierto.
  final ControlAjustes control;

  /// El formato admite ajustes de tipografía (fuente, tamaños, márgenes).
  final bool tipografia;

  /// Botones propios del formato, a la derecha de la barra superior.
  final List<Widget> acciones;

  @override
  ConsumerState<MarcoLector> createState() => _MarcoLectorState();
}

class _MarcoLectorState extends ConsumerState<MarcoLector>
    with WidgetsBindingObserver {
  /// Sesiones más cortas no cuentan para las estadísticas.
  static const _sesionMinima = Duration(seconds: 10);

  final _claveScaffold = GlobalKey<ScaffoldState>();
  final _campoBusqueda = TextEditingController();
  final _focoBusqueda = FocusNode();
  bool _buscando = false;

  /// Valor del deslizador mientras se arrastra (aún sin aplicar).
  double? _valorArrastrado;

  /// Brillo que se muestra mientras se desliza por el borde izquierdo.
  double? _brilloArrastrado;

  late final PlataformaAndroid _plataforma;
  late final AnotacionesRepository _anotaciones;
  late final EstadisticasRepository _estadisticas;
  late final ServicioEstadoLectura _servicioEstado;
  late final Listenable _cambios;

  // "¿Terminaste el libro?": se pregunta una vez por sesión, al llegar a la
  // última página.
  bool? _anteriorEraFinal;
  bool _preguntadoFin = false;
  StreamSubscription<int>? _teclasVolumen;

  // Sesión de lectura, para las estadísticas.
  static const _intervaloSesion = Duration(seconds: 60);
  final _inicio = DateTime.now();
  final _tiempoLeyendo = Stopwatch()..start();
  int? _indiceInicial;
  int _indiceMaximo = 0;
  Timer? _temporizadorSesion;

  /// Fila de `sesiones_lectura` de esta sesión, una vez creada.
  int? _sesionId;

  /// Los guardados van en cola: así el segundo no crea otra fila mientras el
  /// primero aún la está insertando.
  Future<void> _colaSesion = Future.value();

  ReaderEngine get _motor => widget.engine;
  AjustesLectura get _ajustes => widget.control.value.ajustes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Se guardan aquí porque `ref` no se puede usar dentro de dispose().
    _plataforma = ref.read(plataformaProvider);
    _anotaciones = ref.read(anotacionesRepositoryProvider);
    _estadisticas = ref.read(estadisticasRepositoryProvider);
    _servicioEstado = ref.read(servicioEstadoLecturaProvider);
    _cambios = Listenable.merge([widget.barrasVisibles, widget.control]);

    widget.barrasVisibles.addListener(_ajustarBarrasDelSistema);
    _ajustarBarrasDelSistema();
    widget.control.addListener(_aplicarAjustes);
    _aplicarAjustes();
    _motor.currentPosition.addListener(_anotarAvance);
    // La sesión se guarda cada minuto, por si Android cierra la app.
    _temporizadorSesion = Timer.periodic(
      _intervaloSesion,
      (_) => _guardarSesion(),
    );

    // Botones de volumen: Android solo los entrega a la app mientras el
    // lector está abierto y la opción de Ajustes está activada.
    _teclasVolumen = _plataforma.teclasVolumen.listen(
      (sentido) => sentido > 0 ? _motor.nextPage() : _motor.previousPage(),
    );
    ref.listenManual(
      teclasVolumenProvider,
      (_, activo) => _plataforma.capturarVolumen(activo.value ?? true),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _teclasVolumen?.cancel();
    widget.barrasVisibles.removeListener(_ajustarBarrasDelSistema);
    widget.control.removeListener(_aplicarAjustes);
    _motor.currentPosition.removeListener(_anotarAvance);

    // Al salir del lector todo vuelve a como estaba en el resto de la app.
    _plataforma
      ..capturarVolumen(false)
      ..fijarBrillo(null)
      ..mantenerPantalla(false);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _temporizadorSesion?.cancel();
    _tiempoLeyendo.stop();
    _guardarSesion();

    _campoBusqueda.dispose();
    _focoBusqueda.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Solo cuenta como lectura el tiempo con la app en primer plano.
    if (state == AppLifecycleState.resumed) {
      _tiempoLeyendo.start();
    } else {
      _tiempoLeyendo.stop();
      // Al perder el primer plano se guarda: Android puede cerrar la app
      // después sin que llegue a ejecutarse dispose().
      if (state == AppLifecycleState.inactive ||
          state == AppLifecycleState.paused) {
        _guardarSesion();
      }
    }
  }

  void _anotarAvance() {
    final posicion = _motor.currentPosition.value;
    if (posicion == null) return;
    final indice = posicion.indice;
    _indiceInicial ??= indice;
    if (indice > _indiceMaximo) _indiceMaximo = indice;

    final anterior = _anteriorEraFinal;
    _anteriorEraFinal = posicion.esFinal;
    if (hayQuePreguntarSiTermino(
      anteriorEraFinal: anterior,
      esFinal: posicion.esFinal,
      yaPreguntado: _preguntadoFin,
      estado: widget.libro.estado,
    )) {
      _preguntadoFin = true;
      // Fuera del aviso del motor, que puede llegar en mitad de un frame.
      Future.microtask(_preguntarSiTermino);
    }
  }

  /// Al llegar al final: el libro solo pasa a "Terminado" si el usuario lo
  /// confirma, y entonces se ofrece puntuarlo.
  Future<void> _preguntarSiTermino() async {
    if (!mounted) return;
    final libro = widget.libro;
    if (!await preguntarSiTermino(context, libro.tituloVisible)) return;
    final resultado = await _servicioEstado.cambiarEstado(
      libro.id,
      EstadoLectura.terminado,
    );
    if (resultado != ResultadoCambioEstado.pedirPuntaje || !mounted) return;
    final puntaje = await pedirPuntaje(
      context,
      titulo: libro.tituloVisible,
      inicial: libro.puntaje,
    );
    if (puntaje != null) {
      await _servicioEstado.guardarPuntaje(libro.id, puntaje);
    }
  }

  /// Crea la fila de la sesión la primera vez y después la actualiza.
  void _guardarSesion() {
    if (_tiempoLeyendo.elapsed < _sesionMinima) return;
    final inicial = _indiceInicial;
    final segundos = _tiempoLeyendo.elapsed.inSeconds;
    final unidades = inicial == null || _indiceMaximo < inicial
        ? 0
        : _indiceMaximo - inicial;
    // Se copia ya: el guardado puede terminar después de dispose().
    final libroId = widget.libro.id;
    _colaSesion = _colaSesion.then((_) async {
      try {
        _sesionId = await _estadisticas.guardarSesion(
          id: _sesionId,
          libroId: libroId,
          inicio: _inicio,
          segundos: segundos,
          unidades: unidades,
        );
      } catch (_) {
        // Sin estadística de esta vez; se reintenta en el siguiente guardado.
      }
    });
  }

  /// Lectura a pantalla completa: sin las barras del lector tampoco se ven
  /// la barra de estado ni la de navegación de Android.
  void _ajustarBarrasDelSistema() {
    SystemChrome.setEnabledSystemUIMode(
      widget.barrasVisibles.value
          ? SystemUiMode.edgeToEdge
          : SystemUiMode.immersiveSticky,
    );
  }

  /// Aplica los ajustes de lectura cada vez que cambian.
  void _aplicarAjustes() {
    final ajustes = _ajustes;
    _motor.applySettings(ajustes);
    _plataforma
      ..fijarBrillo(ajustes.brillo)
      ..mantenerPantalla(ajustes.pantallaEncendida);
  }

  void _abrirBusqueda() {
    widget.barrasVisibles.value = true;
    setState(() => _buscando = true);
    // La vista del libro suele tener el foco del teclado; se pide de forma
    // explícita para el campo en cuanto exista.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focoBusqueda.requestFocus();
    });
  }

  void _cerrarBusqueda() {
    setState(() => _buscando = false);
    _campoBusqueda.clear();
    _motor.search('');
  }

  Future<void> _irAPagina(PosicionLectura posicion) async {
    final pagina = await showDialog<int>(
      context: context,
      builder: (_) => _DialogoIrA(total: posicion.total),
    );
    if (pagina != null) await _motor.goToIndex(pagina);
  }

  Future<void> _anadirMarcador() async {
    final posicion = _motor.currentPosition.value;
    if (posicion == null || posicion.localizador.isEmpty) return;
    final mensajes = ScaffoldMessenger.of(context);
    final capitulo = posicion.capitulo;
    final lugar = 'Página ${posicion.indice} de ${posicion.total}';
    await _anotaciones.crear(
      libroId: widget.libro.id,
      tipo: TipoAnotacion.marcador,
      localizador: posicion.localizador,
      texto: capitulo == null ? lugar : '$capitulo · $lugar',
    );
    mensajes
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Marcador añadido')));
  }

  /// Deslizar por el borde izquierdo cambia el brillo.
  void _alDeslizarBrillo(DragUpdateDetails detalles) {
    final actual = _brilloArrastrado ?? _ajustes.brillo ?? 0.5;
    // Recorrer unos 300 px equivale a todo el rango de brillo.
    final nuevo = (actual - detalles.delta.dy / 300).clamp(0.02, 1.0);
    setState(() => _brilloArrastrado = nuevo);
    _plataforma.fijarBrillo(nuevo);
  }

  void _alSoltarBrillo(DragEndDetails _) {
    final brillo = _brilloArrastrado;
    setState(() => _brilloArrastrado = null);
    if (brillo != null) {
      widget.control.cambiar(_ajustes.copiarCon(brillo: brillo));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // "Atrás" cierra primero la búsqueda.
      canPop: !_buscando,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _cerrarBusqueda();
      },
      child: Scaffold(
        key: _claveScaffold,
        // El gesto de borde se reserva para pasar página.
        endDrawerEnableOpenDragGesture: false,
        endDrawer: Drawer(
          child: PanelLateral(motor: _motor, libro: widget.libro),
        ),
        body: ListenableBuilder(
          listenable: _cambios,
          // La vista va como `child` para no reconstruirse con cada cambio.
          child: Positioned.fill(child: widget.vista),
          builder: (context, vista) {
            final ajustes = _ajustes;
            final mostrar = widget.barrasVisibles.value || _buscando;
            final brillo = _brilloArrastrado;
            return Stack(
              children: [
                vista!,
                if (ajustes.luzCalida > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: const Color(0xFFFF8F00)
                            .withValues(alpha: ajustes.luzCalida * 0.3),
                      ),
                    ),
                  ),
                // Franja del borde izquierdo: deslizar cambia el brillo y
                // tocar vuelve a la página anterior (como el resto del borde).
                Positioned(
                  left: 0,
                  top: 96,
                  bottom: 96,
                  width: 28,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _motor.previousPage,
                    onVerticalDragUpdate: _alDeslizarBrillo,
                    onVerticalDragEnd: _alSoltarBrillo,
                  ),
                ),
                if (brillo != null)
                  Center(
                    child: Chip(
                      avatar: const Icon(Icons.brightness_6, size: 18),
                      label: Text('Brillo ${(brillo * 100).round()} %'),
                    ),
                  ),
                if (!mostrar && ajustes.muestraBarraEstado)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: BarraEstadoLector(
                        motor: _motor,
                        ajustes: ajustes,
                        leerBateria: _plataforma.nivelBateria,
                      ),
                    ),
                  ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _BarraDeslizante(
                    visible: mostrar,
                    // Algo más que su altura, para que no asome la sombra.
                    oculta: const Offset(0, -1.2),
                    child: _buscando ? _barraBusqueda() : _barraSuperior(),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _BarraDeslizante(
                    visible: mostrar && !_buscando,
                    oculta: const Offset(0, 1.2),
                    child: _barraInferior(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _barraSuperior() {
    return _FondoBarra(
      arriba: true,
      child: Row(
        children: [
          const BackButton(),
          Expanded(
            // Tocar el título abre la ficha del libro.
            child: Tooltip(
              message: 'Información del libro',
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => context.push(
                  Rutas.libro(widget.libro.id, desdeLector: true),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    widget.libro.tituloVisible,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Buscar en el documento',
            onPressed: _abrirBusqueda,
          ),
          IconButton(
            icon: const Icon(Icons.toc),
            tooltip: 'Índice, marcadores y notas',
            onPressed: () => _claveScaffold.currentState?.openEndDrawer(),
          ),
          ...widget.acciones,
        ],
      ),
    );
  }

  Widget _barraBusqueda() {
    return _FondoBarra(
      arriba: true,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Cerrar búsqueda',
            onPressed: _cerrarBusqueda,
          ),
          Expanded(
            child: TextField(
              controller: _campoBusqueda,
              focusNode: _focoBusqueda,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Buscar en el documento',
                border: InputBorder.none,
              ),
              onSubmitted: _motor.search,
            ),
          ),
          ValueListenableBuilder<EstadoBusqueda>(
            valueListenable: _motor.searchState,
            builder: (context, estado, _) {
              final String contador;
              if (estado.consulta.isEmpty) {
                contador = '';
              } else if (estado.total == 0) {
                contador = estado.buscando ? 'Buscando…' : 'Sin resultados';
              } else {
                contador = '${(estado.actual ?? 0) + 1}/${estado.total}';
              }
              final hayResultados = estado.total > 0;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(contador),
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_up),
                    tooltip: 'Resultado anterior',
                    onPressed: hayResultados ? _motor.searchPrevious : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down),
                    tooltip: 'Resultado siguiente',
                    onPressed: hayResultados ? _motor.searchNext : null,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _barraInferior() {
    return _FondoBarra(
      arriba: false,
      child: ValueListenableBuilder<PosicionLectura?>(
        valueListenable: _motor.currentPosition,
        builder: (context, posicion, _) {
          final total = posicion?.total ?? 1;
          final valor = (_valorArrastrado ?? (posicion?.indice ?? 1).toDouble())
              .clamp(1.0, total.toDouble());
          return Row(
            children: [
              const SizedBox(width: 4),
              if (posicion != null)
                Tooltip(
                  message: 'Ir a página',
                  child: TextButton(
                    onPressed: () => _irAPagina(posicion),
                    child: Text('${valor.round()} / $total'),
                  ),
                ),
              Expanded(
                child: total > 1
                    ? Slider(
                        min: 1,
                        max: total.toDouble(),
                        value: valor,
                        // Mientras se arrastra solo cambia el número; se
                        // navega al soltar para no renderizar de paso.
                        onChanged: (v) => setState(() => _valorArrastrado = v),
                        onChangeEnd: (v) {
                          setState(() => _valorArrastrado = null);
                          _motor.goToIndex(v.round());
                        },
                      )
                    : const SizedBox.shrink(),
              ),
              IconButton(
                icon: const Icon(Icons.bookmark_add_outlined),
                tooltip: 'Añadir marcador aquí',
                onPressed: _anadirMarcador,
              ),
              IconButton(
                icon: const Icon(Icons.tune),
                tooltip: 'Ajustes de lectura',
                onPressed: () => mostrarPanelAjustes(
                  context,
                  control: widget.control,
                  tipografia: widget.tipografia,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Fondo de una barra del lector, respetando los recortes de la pantalla.
class _FondoBarra extends StatelessWidget {
  const _FondoBarra({required this.arriba, required this.child});

  final bool arriba;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      elevation: 3,
      child: SafeArea(
        top: arriba,
        bottom: !arriba,
        child: SizedBox(height: 56, child: child),
      ),
    );
  }
}

/// Barra que entra y sale deslizándose. Oculta no recibe toques.
class _BarraDeslizante extends StatelessWidget {
  const _BarraDeslizante({
    required this.visible,
    required this.oculta,
    required this.child,
  });

  final bool visible;

  /// Desplazamiento, en fracciones de su tamaño, cuando no se ve.
  final Offset oculta;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : oculta,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: child,
      ),
    );
  }
}

class _DialogoIrA extends StatefulWidget {
  const _DialogoIrA({required this.total});

  final int total;

  @override
  State<_DialogoIrA> createState() => _DialogoIrAState();
}

class _DialogoIrAState extends State<_DialogoIrA> {
  final _numero = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _numero.dispose();
    super.dispose();
  }

  void _aceptar() {
    final pagina = int.tryParse(_numero.text.trim());
    if (pagina == null || pagina < 1 || pagina > widget.total) {
      setState(() => _error = 'Escribe un número entre 1 y ${widget.total}');
      return;
    }
    Navigator.of(context).pop(pagina);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ir a página'),
      content: TextField(
        controller: _numero,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: 'Página (1–${widget.total})',
          errorText: _error,
        ),
        onSubmitted: (_) => _aceptar(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _aceptar, child: const Text('Ir')),
      ],
    );
  }
}
