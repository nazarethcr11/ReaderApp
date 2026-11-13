import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/plataforma_android.dart';
import '../../data/preferencias_lector.dart';
import '../../domain/reader_engine.dart';

/// Marco común de todos los lectores: barra superior (título, búsqueda,
/// índice y acciones propias del formato), barra inferior (progreso e "ir a
/// página") y panel lateral con el índice.
///
/// También hace que los botones de volumen pasen de página, si está activado
/// en Ajustes.
///
/// Solo depende de [ReaderEngine], así que sirve para cualquier formato.
class MarcoLector extends ConsumerStatefulWidget {
  const MarcoLector({
    super.key,
    required this.engine,
    required this.titulo,
    required this.vista,
    required this.barrasVisibles,
    this.acciones = const [],
  });

  final ReaderEngine engine;
  final String titulo;

  /// Widget que dibuja el contenido del libro.
  final Widget vista;

  /// La vista lo alterna cuando el usuario toca el centro de la pantalla.
  final ValueNotifier<bool> barrasVisibles;

  /// Botones propios del formato, a la derecha de la barra superior.
  final List<Widget> acciones;

  @override
  ConsumerState<MarcoLector> createState() => _MarcoLectorState();
}

class _MarcoLectorState extends ConsumerState<MarcoLector> {
  late final PlataformaAndroid _plataforma;
  StreamSubscription<int>? _teclasVolumen;
  final _claveScaffold = GlobalKey<ScaffoldState>();
  final _campoBusqueda = TextEditingController();
  final _focoBusqueda = FocusNode();
  bool _buscando = false;

  /// Valor del deslizador mientras se arrastra (aún sin aplicar).
  double? _valorArrastrado;

  ReaderEngine get _motor => widget.engine;

  @override
  void initState() {
    super.initState();
    widget.barrasVisibles.addListener(_ajustarBarrasDelSistema);
    _ajustarBarrasDelSistema();

    // Botones de volumen: Android solo los entrega a la app mientras el
    // lector está abierto y la opción de Ajustes está activada.
    _plataforma = ref.read(plataformaProvider);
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
    _teclasVolumen?.cancel();
    _plataforma.capturarVolumen(false);
    widget.barrasVisibles.removeListener(_ajustarBarrasDelSistema);
    // Al salir del lector vuelven las barras del sistema.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _campoBusqueda.dispose();
    _focoBusqueda.dispose();
    super.dispose();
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
        endDrawer: Drawer(child: _PanelIndice(motor: _motor)),
        body: ValueListenableBuilder<bool>(
          valueListenable: widget.barrasVisibles,
          // La vista va como `child` para no reconstruirse al alternar barras.
          child: Positioned.fill(child: widget.vista),
          builder: (context, visibles, vista) {
            final mostrar = visibles || _buscando;
            return Stack(
              children: [
                vista!,
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _BarraDeslizante(
                    visible: mostrar,
                    // Algo más que su altura, para que tampoco asome la sombra.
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
            child: Text(
              widget.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Buscar en el documento',
            onPressed: _abrirBusqueda,
          ),
          IconButton(
            icon: const Icon(Icons.toc),
            tooltip: 'Índice',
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
          if (posicion == null) return const SizedBox.shrink();
          final total = posicion.total;
          final valor = (_valorArrastrado ?? posicion.indice.toDouble()).clamp(
            1.0,
            total.toDouble(),
          );
          return Row(
            children: [
              const SizedBox(width: 4),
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

class _PanelIndice extends StatefulWidget {
  const _PanelIndice({required this.motor});

  final ReaderEngine motor;

  @override
  State<_PanelIndice> createState() => _PanelIndiceState();
}

class _PanelIndiceState extends State<_PanelIndice> {
  late final Future<List<EntradaIndice>> _indice = widget.motor.toc();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Índice', style: tema.textTheme.titleLarge),
          ),
          Expanded(
            child: FutureBuilder<List<EntradaIndice>>(
              future: _indice,
              builder: (context, datos) {
                if (datos.hasError) {
                  return const _MensajeIndice('No se pudo leer el índice.');
                }
                final entradas = datos.data;
                if (entradas == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (entradas.isEmpty) {
                  return const _MensajeIndice(
                    'Este documento no tiene índice.',
                  );
                }
                return ListView.builder(
                  itemCount: entradas.length,
                  itemBuilder: (context, i) {
                    final entrada = entradas[i];
                    final destino = entrada.localizador;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.only(
                        left: 16.0 + 16 * entrada.nivel,
                        right: 16,
                      ),
                      title: Text(
                        entrada.titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      enabled: destino != null,
                      onTap: destino == null
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              widget.motor.goTo(destino);
                            },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MensajeIndice extends StatelessWidget {
  const _MensajeIndice(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(16), child: Text(texto));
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
