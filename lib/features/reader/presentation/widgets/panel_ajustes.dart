import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/plataforma_android.dart';
import '../../data/preferencias_lector.dart';
import '../../domain/ajustes_lectura.dart';

/// Abre el panel de ajustes rápidos del lector.
///
/// Con [tipografia] muestra también fuente, tamaños, márgenes y animación
/// (libros de texto adaptable); sin ella solo lo que vale para cualquier
/// formato (tema, brillo, luz cálida, barra de estado, pantalla encendida).
Future<void> mostrarPanelAjustes(
  BuildContext context, {
  required ControlAjustes control,
  required bool tipografia,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    // Fondo casi transparente: los cambios se ven en el libro al momento.
    barrierColor: Colors.black12,
    builder: (_) => _PanelAjustes(control: control, tipografia: tipografia),
  );
}

class _PanelAjustes extends ConsumerStatefulWidget {
  const _PanelAjustes({required this.control, required this.tipografia});

  final ControlAjustes control;
  final bool tipografia;

  @override
  ConsumerState<_PanelAjustes> createState() => _PanelAjustesState();
}

class _PanelAjustesState extends ConsumerState<_PanelAjustes> {
  /// Archivos de fuente cargados por el usuario.
  List<String> _fuentesPropias = const [];

  ControlAjustes get _control => widget.control;

  @override
  void initState() {
    super.initState();
    if (widget.tipografia) _listarFuentesPropias();
  }

  Future<void> _listarFuentesPropias() async {
    final info = await ref.read(plataformaProvider).infoAlmacenamiento();
    final carpeta = Directory('${info.directorioDatos}/fuentes');
    final nombres = <String>[];
    if (await carpeta.exists()) {
      await for (final entrada in carpeta.list()) {
        if (entrada is File) nombres.add(entrada.uri.pathSegments.last);
      }
    }
    nombres.sort();
    if (mounted) setState(() => _fuentesPropias = nombres);
  }

  Future<void> _cargarFuente() async {
    final mensajes = ScaffoldMessenger.of(context);
    try {
      final nombre = await ref.read(plataformaProvider).elegirFuente();
      if (nombre == null) return;
      await _listarFuentesPropias();
      _control.cambiar(
        _control.value.ajustes.copiarCon(
          fuente: '${FuenteLectura.prefijoPropia}$nombre',
        ),
      );
    } on PlatformException catch (e) {
      mensajes.showSnackBar(
        SnackBar(content: Text(e.message ?? 'No se pudo cargar la fuente.')),
      );
    }
  }

  Future<void> _elegirColor({required bool fondo}) async {
    final ajustes = _control.value.ajustes;
    final elegido = await showDialog<int>(
      context: context,
      builder: (_) => _DialogoColor(
        titulo: fondo ? 'Color de fondo' : 'Color del texto',
        inicial: fondo ? ajustes.fondoPropio : ajustes.textoPropio,
      ),
    );
    if (elegido == null) return;
    final actuales = _control.value.ajustes;
    _control.cambiar(
      fondo
          ? actuales.copiarCon(fondoPropio: elegido)
          : actuales.copiarCon(textoPropio: elegido),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.62,
      ),
      child: ValueListenableBuilder<EstadoAjustes>(
        valueListenable: _control,
        builder: (context, estado, _) {
          final a = estado.ajustes;
          void cambiar(AjustesLectura nuevos) => _control.cambiar(nuevos);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            shrinkWrap: true,
            children: [
              const _Titulo('Tema'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final tema in TemaLectura.values)
                    _MuestraTema(
                      etiqueta: tema.etiqueta,
                      fondo: tema == TemaLectura.personalizado
                          ? a.fondoPropio
                          : tema.fondo,
                      texto: tema == TemaLectura.personalizado
                          ? a.textoPropio
                          : tema.texto,
                      elegido: a.tema == tema,
                      alTocar: () => cambiar(a.copiarCon(tema: tema)),
                    ),
                ],
              ),
              if (a.tema == TemaLectura.personalizado)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _elegirColor(fondo: true),
                          icon: const Icon(Icons.format_color_fill),
                          label: const Text('Fondo'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _elegirColor(fondo: false),
                          icon: const Icon(Icons.format_color_text),
                          label: const Text('Texto'),
                        ),
                      ),
                    ],
                  ),
                ),
              const _Titulo('Luz'),
              _Deslizador(
                etiqueta: 'Brillo',
                valor: a.brillo ?? 0.5,
                minimo: 0.02,
                maximo: 1,
                texto: a.brillo == null
                    ? 'Sistema'
                    : '${(a.brillo! * 100).round()} %',
                alCambiar: (v) => cambiar(a.copiarCon(brillo: v)),
                final_: TextButton(
                  onPressed: a.brillo == null
                      ? null
                      : () => cambiar(a.copiarCon(brillo: null)),
                  child: const Text('Auto'),
                ),
              ),
              _Deslizador(
                etiqueta: 'Luz cálida',
                valor: a.luzCalida,
                minimo: 0,
                maximo: 1,
                texto: a.luzCalida == 0
                    ? 'No'
                    : '${(a.luzCalida * 100).round()} %',
                alCambiar: (v) => cambiar(a.copiarCon(luzCalida: v)),
              ),
              if (widget.tipografia) ...[
                const _Titulo('Fuente'),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Del libro'),
                      selected: a.fuente == FuenteLectura.delLibro,
                      onSelected: (_) =>
                          cambiar(a.copiarCon(fuente: FuenteLectura.delLibro)),
                    ),
                    for (final fuente in FuenteLectura.incluidas)
                      ChoiceChip(
                        label: Text(fuente.nombre),
                        selected: a.fuente == fuente.id,
                        onSelected: (_) =>
                            cambiar(a.copiarCon(fuente: fuente.id)),
                      ),
                    for (final archivo in _fuentesPropias)
                      ChoiceChip(
                        label: Text(archivo),
                        selected:
                            a.fuente ==
                            '${FuenteLectura.prefijoPropia}$archivo',
                        onSelected: (_) => cambiar(
                          a.copiarCon(
                            fuente: '${FuenteLectura.prefijoPropia}$archivo',
                          ),
                        ),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: const Text('Cargar fuente…'),
                      onPressed: _cargarFuente,
                    ),
                  ],
                ),
                _Deslizador(
                  etiqueta: 'Tamaño',
                  valor: a.tamanoFuente,
                  minimo: 12,
                  maximo: 34,
                  divisiones: 22,
                  texto: '${a.tamanoFuente.round()}',
                  alCambiar: (v) => cambiar(a.copiarCon(tamanoFuente: v)),
                ),
                _Deslizador(
                  etiqueta: 'Interlineado',
                  valor: a.interlineado,
                  minimo: 1,
                  maximo: 2.4,
                  divisiones: 14,
                  texto: a.interlineado.toStringAsFixed(1),
                  alCambiar: (v) => cambiar(a.copiarCon(interlineado: v)),
                ),
                _Deslizador(
                  etiqueta: 'Márgenes',
                  valor: a.margen,
                  minimo: 1,
                  maximo: 15,
                  divisiones: 14,
                  texto: '${a.margen.round()} %',
                  alCambiar: (v) => cambiar(a.copiarCon(margen: v)),
                ),
                _Deslizador(
                  etiqueta: 'Sangría',
                  valor: a.sangria,
                  minimo: 0,
                  maximo: 3,
                  divisiones: 12,
                  texto: a.sangria.toStringAsFixed(2),
                  alCambiar: (v) => cambiar(a.copiarCon(sangria: v)),
                ),
                _Deslizador(
                  etiqueta: 'Entre párrafos',
                  valor: a.espaciadoParrafos,
                  minimo: 0,
                  maximo: 2,
                  divisiones: 20,
                  texto: a.espaciadoParrafos.toStringAsFixed(1),
                  alCambiar: (v) => cambiar(a.copiarCon(espaciadoParrafos: v)),
                ),
                const _Titulo('Alineación'),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.format_align_justify),
                      label: Text('Justificado'),
                    ),
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.format_align_left),
                      label: Text('Izquierda'),
                    ),
                  ],
                  selected: {a.justificar},
                  onSelectionChanged: (s) =>
                      cambiar(a.copiarCon(justificar: s.first)),
                ),
                const _Titulo('Animación al pasar página'),
                SegmentedButton<AnimacionPagina>(
                  segments: [
                    for (final animacion in AnimacionPagina.values)
                      ButtonSegment(
                        value: animacion,
                        label: Text(animacion.etiqueta),
                      ),
                  ],
                  selected: {a.animacion},
                  onSelectionChanged: (s) =>
                      cambiar(a.copiarCon(animacion: s.first)),
                ),
              ],
              const _Titulo('Barra de estado'),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Hora'),
                    selected: a.verHora,
                    onSelected: (v) => cambiar(a.copiarCon(verHora: v)),
                  ),
                  FilterChip(
                    label: const Text('Batería'),
                    selected: a.verBateria,
                    onSelected: (v) => cambiar(a.copiarCon(verBateria: v)),
                  ),
                  FilterChip(
                    label: const Text('Página'),
                    selected: a.verPagina,
                    onSelected: (v) => cambiar(a.copiarCon(verPagina: v)),
                  ),
                  if (widget.tipografia) ...[
                    FilterChip(
                      label: const Text('% del capítulo'),
                      selected: a.verPorcentajeCapitulo,
                      onSelected: (v) =>
                          cambiar(a.copiarCon(verPorcentajeCapitulo: v)),
                    ),
                    FilterChip(
                      label: const Text('Tiempo del capítulo'),
                      selected: a.verTiempoCapitulo,
                      onSelected: (v) =>
                          cambiar(a.copiarCon(verTiempoCapitulo: v)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pantalla siempre encendida'),
                value: a.pantallaEncendida,
                onChanged: (v) => cambiar(a.copiarCon(pantallaEncendida: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Usar ajustes propios para este libro'),
                subtitle: Text(
                  estado.propios
                      ? 'Los cambios solo afectan a este libro'
                      : 'Los cambios se aplican a todos los libros',
                ),
                value: estado.propios,
                onChanged: _control.usarPropios,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        texto,
        style: tema.textTheme.titleSmall?.copyWith(
          color: tema.colorScheme.primary,
        ),
      ),
    );
  }
}

/// Fila con etiqueta, deslizador y valor actual.
class _Deslizador extends StatelessWidget {
  const _Deslizador({
    required this.etiqueta,
    required this.valor,
    required this.minimo,
    required this.maximo,
    required this.texto,
    required this.alCambiar,
    this.divisiones,
    this.final_,
  });

  final String etiqueta;
  final double valor;
  final double minimo;
  final double maximo;
  final String texto;
  final ValueChanged<double> alCambiar;
  final int? divisiones;

  /// Widget opcional al final de la fila.
  final Widget? final_;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 96, child: Text(etiqueta)),
        Expanded(
          child: Slider(
            value: valor.clamp(minimo, maximo),
            min: minimo,
            max: maximo,
            divisions: divisiones,
            onChanged: alCambiar,
          ),
        ),
        SizedBox(width: 56, child: Text(texto, textAlign: TextAlign.end)),
        ?final_,
      ],
    );
  }
}

/// Círculo con los colores de un tema.
class _MuestraTema extends StatelessWidget {
  const _MuestraTema({
    required this.etiqueta,
    required this.fondo,
    required this.texto,
    required this.elegido,
    required this.alTocar,
  });

  final String etiqueta;
  final int fondo;
  final int texto;
  final bool elegido;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(fondo),
                shape: BoxShape.circle,
                border: Border.all(
                  color: elegido ? colores.primary : colores.outlineVariant,
                  width: elegido ? 3 : 1,
                ),
              ),
              child: Text(
                'Aa',
                style: TextStyle(
                  color: Color(texto),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(etiqueta, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

/// Selector de color con tres deslizadores (rojo, verde y azul).
class _DialogoColor extends StatefulWidget {
  const _DialogoColor({required this.titulo, required this.inicial});

  final String titulo;
  final int inicial;

  @override
  State<_DialogoColor> createState() => _DialogoColorState();
}

class _DialogoColorState extends State<_DialogoColor> {
  late int _rojo = (widget.inicial >> 16) & 0xFF;
  late int _verde = (widget.inicial >> 8) & 0xFF;
  late int _azul = widget.inicial & 0xFF;

  int get _color => 0xFF000000 | (_rojo << 16) | (_verde << 8) | _azul;

  Widget _canal(String nombre, int valor, ValueChanged<int> alCambiar) {
    return Row(
      children: [
        SizedBox(width: 48, child: Text(nombre)),
        Expanded(
          child: Slider(
            value: valor.toDouble(),
            max: 255,
            onChanged: (v) => setState(() => alCambiar(v.round())),
          ),
        ),
        SizedBox(width: 32, child: Text('$valor', textAlign: TextAlign.end)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: Color(_color),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _canal('Rojo', _rojo, (v) => _rojo = v),
          _canal('Verde', _verde, (v) => _verde = v),
          _canal('Azul', _azul, (v) => _azul = v),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_color),
          child: const Text('Usar'),
        ),
      ],
    );
  }
}
