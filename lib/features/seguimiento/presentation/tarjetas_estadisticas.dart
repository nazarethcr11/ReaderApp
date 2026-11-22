// Tarjetas de la pestaña Estadísticas. Cada una observa su propia consulta,
// así se actualizan por separado y en vivo.
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/libro_visible.dart';
import '../../../core/router/rutas.dart';
import '../../../core/utils/formato.dart';
import '../../../core/widgets/estrellas_puntaje.dart';
import '../data/estadisticas_lectura_repository.dart';
import '../data/metas_repository.dart';
import '../domain/estadisticas_lectura.dart';

const _meses = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', //
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
];

const _mesesLargos = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

String _decimal(double valor) => valor.toStringAsFixed(1).replaceAll('.', ',');

String _libros(int n) => n == 1 ? '1 libro' : '$n libros';

String _dias(int n) => n == 1 ? '1 día' : '$n días';

/// Tonos pastel de las tarjetas: uno para el tema claro y otro más
/// luminoso para el oscuro. Cada tarjeta usa el suyo en el fondo (muy
/// suave), el icono, los gráficos y los detalles.
enum Pastel {
  lila(Color(0xFF7C5CD6), Color(0xFFC9B8FF)),
  coral(Color(0xFFD9604F), Color(0xFFFFB0A3)),
  menta(Color(0xFF268A6C), Color(0xFF8FE3C6)),
  mostaza(Color(0xFFB7820F), Color(0xFFF6D27A)),
  celeste(Color(0xFF3483CC), Color(0xFFA9D2FF)),
  rosa(Color(0xFFC94A86), Color(0xFFFFADD2)),
  durazno(Color(0xFFC96F22), Color(0xFFFFC48C)),
  azul(Color(0xFF4F5BD5), Color(0xFFB3BAFF));

  const Pastel(this.claro, this.oscuro);

  final Color claro;
  final Color oscuro;

  Color acento(Brightness brillo) => brillo == Brightness.dark ? oscuro : claro;

  /// Fondo de la tarjeta: la superficie del tema teñida con el acento.
  Color fondo(ColorScheme colores) => Color.alphaBlend(
    acento(colores.brightness)
        .withValues(alpha: colores.brightness == Brightness.dark ? 0.13 : 0.12),
    colores.surfaceContainerLow,
  );
}

/// Da el acento de la tarjeta a lo que hay dentro (gráficos, iconos).
class _Acento extends InheritedWidget {
  const _Acento({required this.color, required super.child});

  final Color color;

  static Color of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Acento>()?.color ??
      Theme.of(context).colorScheme.primary;

  @override
  bool updateShouldNotify(_Acento anterior) => anterior.color != color;
}

/// Marco común: tarjeta teñida con su [pastel], título y, opcionalmente,
/// una acción.
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.titulo,
    required this.child,
    this.icono,
    this.alTocar,
    this.pastel = Pastel.lila,
  });

  final String titulo;
  final IconData? icono;
  final Widget child;
  final VoidCallback? alTocar;
  final Pastel pastel;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final acento = pastel.acento(tema.brightness);
    return Card.filled(
      margin: const EdgeInsets.only(bottom: 14),
      color: pastel.fondo(tema.colorScheme),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: _Acento(
            color: acento,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (icono != null) ...[
                      // Icono en una pastilla del mismo tono.
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: acento.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icono, size: 18, color: acento),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(titulo, style: tema.textTheme.titleMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto amable cuando una tarjeta no tiene datos.
class _SinDatos extends StatelessWidget {
  const _SinDatos(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Text(
      texto,
      style: tema.textTheme.bodyMedium?.copyWith(
        color: tema.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Portada pequeña (o la inicial del título si no hay).
class _Portada extends StatelessWidget {
  const _Portada({required this.libro, this.ancho = 48});

  final Libro libro;
  final double ancho;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final ruta = libro.portadaVisible;
    final vacia = ColoredBox(
      color: _Acento.of(context).withValues(alpha: 0.3),
      child: Center(
        child: Text(
          libro.tituloVisible.characters.first.toUpperCase(),
          style: TextStyle(color: colores.onSurface, fontSize: ancho / 2.5),
        ),
      ),
    );
    return SizedBox(
      width: ancho,
      height: ancho * 1.5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ruta == null
            ? vacia
            : Image.file(
                File(ruta),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => vacia,
              ),
      ),
    );
  }
}

/// Hoja con las portadas de unos libros leídos; tocar una abre su ficha.
Future<void> mostrarLibrosLeidos(
  BuildContext context, {
  required String titulo,
  required ({FiltroEstadisticas filtro, int? mes, int? categoriaId}) consulta,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (hoja) => Consumer(
      builder: (context, ref, _) {
        final libros = ref.watch(librosLeidosProvider(consulta)).value;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              if (libros == null)
                const Center(child: CircularProgressIndicator())
              else if (libros.isEmpty)
                const _SinDatos('No hay libros aquí.')
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final leido in libros)
                          InkWell(
                            onTap: () {
                              Navigator.of(hoja).pop();
                              context.push(Rutas.libro(leido.libro.id));
                            },
                            child: SizedBox(
                              width: 80,
                              child: Column(
                                children: [
                                  _Portada(libro: leido.libro, ancho: 80),
                                  const SizedBox(height: 4),
                                  Text(
                                    leido.libro.tituloVisible,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

/// Gráfico de barras sencillo: etiquetas abajo y el valor al tocar.
class _Barras extends StatelessWidget {
  const _Barras({
    required this.valores,
    required this.etiquetas,
    this.alto = 160,
    this.alTocar,
    this.textoValor,
  });

  final List<num> valores;
  final List<String> etiquetas;
  final double alto;
  final void Function(int indice)? alTocar;
  final String Function(num valor)? textoValor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final acento = _Acento.of(context);
    final maximo = valores.fold<num>(0, (a, b) => a > b ? a : b);
    return SizedBox(
      height: alto,
      child: BarChart(
        BarChartData(
          maxY: maximo == 0 ? 1 : maximo * 1.15,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (valor, meta) {
                  final i = valor.toInt();
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      i >= 0 && i < etiquetas.length ? etiquetas[i] : '',
                      style: tema.textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => tema.colorScheme.inverseSurface,
              getTooltipItem: (grupo, _, barra, _) => BarTooltipItem(
                textoValor?.call(barra.toY) ?? '${barra.toY.round()}',
                TextStyle(color: tema.colorScheme.onInverseSurface),
              ),
            ),
            touchCallback: alTocar == null
                ? null
                : (evento, respuesta) {
                    final grupo = respuesta?.spot?.touchedBarGroupIndex;
                    if (evento is FlTapUpEvent && grupo != null) {
                      alTocar!(grupo);
                    }
                  },
          ),
          barGroups: [
            for (final (i, valor) in valores.indexed)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: valor.toDouble(),
                    width: valores.length > 12 ? 8 : 14,
                    color: acento,
                    // Una pista suave detrás de cada barra, también de las
                    // vacías, para que se lea la escala.
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maximo == 0 ? 1 : maximo * 1.15,
                      color: acento.withValues(alpha: 0.12),
                    ),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 1. Meta

class TarjetaMeta extends ConsumerWidget {
  const TarjetaMeta({super.key, required this.filtro, required this.anio});

  final FiltroEstadisticas filtro;
  final int anio;

  Future<void> _editar(BuildContext context, WidgetRef ref, int? actual) async {
    final resultado = await showDialog<({int? meta})>(
      context: context,
      builder: (_) => _DialogoMeta(anio: anio, actual: actual),
    );
    if (resultado == null) return;
    await ref.read(metasRepositoryProvider).guardar(anio, resultado.meta);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final meta = ref.watch(metaAnualProvider(anio)).value;
    final meses = ref.watch(
      lecturasPorMesProvider((anio: anio, relecturas: filtro.relecturas)),
    );
    final leidos = meses.value?.fold(0, (a, b) => a + b) ?? 0;

    if (meta == null) {
      return Tarjeta(
        titulo: 'Meta de $anio',
        icono: Icons.flag_outlined,
        alTocar: () => _editar(context, ref, null),
        child: Row(
          children: [
            Expanded(
              child: _SinDatos(
                'Llevas ${_libros(leidos)}. Fija cuántos quieres leer este '
                'año y te diré si vas al día.',
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Pastel.lila.acento(tema.brightness),
                foregroundColor: tema.brightness == Brightness.dark
                    ? const Color(0xFF241A3D)
                    : Colors.white,
              ),
              onPressed: () => _editar(context, ref, null),
              child: const Text('Fijar meta'),
            ),
          ],
        ),
      );
    }

    final ritmo = ritmoMeta(
      meta: meta,
      leidos: leidos,
      anio: anio,
      hoy: DateTime.now(),
    );
    final cumplida = leidos >= meta;
    final String estado;
    if (cumplida) {
      estado = '¡Meta cumplida!';
    } else if (ritmo.diferencia >= 0.5) {
      estado =
          'Vas por delante del ritmo: '
          '${_libros(ritmo.diferencia.round())} más de lo previsto';
    } else if (ritmo.diferencia <= -0.5) {
      estado =
          'Vas por detrás del ritmo: '
          '${_libros(-ritmo.diferencia.round())} menos de lo previsto';
    } else {
      estado = 'Vas al día';
    }
    return Tarjeta(
      titulo: 'Meta de $anio',
      icono: Icons.flag_outlined,
      alTocar: () => _editar(context, ref, meta),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Anillo: hecho / pendiente, empezando arriba.
                PieChart(
                  PieChartData(
                    startDegreeOffset: -90,
                    centerSpaceRadius: 34,
                    sectionsSpace: 0,
                    pieTouchData: PieTouchData(enabled: false),
                    sections: [
                      PieChartSectionData(
                        value: leidos.clamp(0, meta).toDouble(),
                        color: Pastel.lila.acento(tema.brightness),
                        radius: 10,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: (meta - leidos).clamp(0, meta).toDouble(),
                        color: Pastel.lila
                            .acento(tema.brightness)
                            .withValues(alpha: 0.2),
                        radius: 10,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Text(
                    '${(leidos * 100 / meta).clamp(0, 999).round()} %',
                    style: tema.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$leidos de $meta libros',
                  style: tema.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(estado),
                if (!cumplida && ritmo.porMes > 0)
                  Text(
                    'Necesitas ${_decimal(ritmo.porMes)} libros al mes',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pide la meta. Es dueño de su controlador: liberarlo al cerrar desde fuera
/// rompía la app, porque el campo sigue montado durante la animación de
/// salida del diálogo.
class _DialogoMeta extends StatefulWidget {
  const _DialogoMeta({required this.anio, required this.actual});

  final int anio;
  final int? actual;

  @override
  State<_DialogoMeta> createState() => _DialogoMetaState();
}

class _DialogoMetaState extends State<_DialogoMeta> {
  late final _controlador = TextEditingController(
    text: widget.actual?.toString(),
  );

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _guardar() {
    final meta = int.tryParse(_controlador.text);
    if (meta != null && meta > 0) Navigator.of(context).pop((meta: meta));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Meta de ${widget.anio}'),
      content: TextField(
        controller: _controlador,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(labelText: 'Libros que quieres leer'),
        onSubmitted: (_) => _guardar(),
      ),
      actions: [
        if (widget.actual != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop((meta: null)),
            child: const Text('Quitar meta'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}

// -------------------------------------------------------------- 2. Mensual

class TarjetaPorMes extends ConsumerWidget {
  const TarjetaPorMes({super.key, required this.filtro, required this.anio});

  final FiltroEstadisticas filtro;
  final int anio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meses = ref
        .watch(
          lecturasPorMesProvider((anio: anio, relecturas: filtro.relecturas)),
        )
        .value;
    return Tarjeta(
      titulo: 'Libros leídos por mes',
      icono: Icons.bar_chart,
      pastel: Pastel.coral,
      child: switch (meses) {
        null => const SizedBox(height: 160),
        final m when m.every((n) => n == 0) => _SinDatos(
          'Aún no has terminado ningún libro en $anio.',
        ),
        final m => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Barras(
              valores: m,
              etiquetas: [for (final mes in _meses) mes.substring(0, 1)],
              alTocar: (i) => mostrarLibrosLeidos(
                context,
                titulo: 'Leídos en ${_mesesLargos[i]} de $anio',
                consulta: (filtro: filtro, mes: i + 1, categoriaId: null),
              ),
            ),
            const SizedBox(height: 4),
            const _SinDatos('Toca una barra para ver sus libros.'),
          ],
        ),
      },
    );
  }
}

// --------------------------------------------------------------- 3. Anual

class TarjetaPorAnio extends ConsumerWidget {
  const TarjetaPorAnio({super.key, required this.relecturas});

  final bool relecturas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anios = ref.watch(lecturasPorAnioProvider(relecturas)).value;
    if (anios == null || anios.isEmpty) return const SizedBox.shrink();
    final primero = anios.keys.first, ultimo = DateTime.now().year;
    final todos = [for (var a = primero; a <= ultimo; a++) a];
    return Tarjeta(
      titulo: 'Libros leídos por año',
      icono: Icons.calendar_month_outlined,
      pastel: Pastel.celeste,
      child: _Barras(
        valores: [for (final a in todos) anios[a] ?? 0],
        etiquetas: [
          for (final a in todos)
            todos.length > 6 ? "'${a % 100}".padLeft(3, '0') : '$a',
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ 4. Puntajes

class TarjetaPuntajes extends ConsumerWidget {
  const TarjetaPuntajes({super.key, required this.filtro});

  final FiltroEstadisticas filtro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final datos = ref.watch(puntajesProvider(filtro)).value;
    final promedio = datos?.promedio;
    final acento = Pastel.mostaza.acento(tema.brightness);
    return Tarjeta(
      titulo: 'Puntajes',
      icono: Icons.star_outline,
      pastel: Pastel.mostaza,
      child: datos == null
          ? const SizedBox(height: 120)
          : promedio == null
          ? const _SinDatos(
              'Puntúa los libros que termines y aquí verás cómo los valoras.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _decimal(promedio),
                      style: tema.textTheme.displaySmall,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EstrellasPuntaje(
                          puntaje: promedio,
                          tamano: 18,
                          color: acento,
                        ),
                        Text(
                          'promedio de '
                          '${_libros(datos.histograma.reduce((a, b) => a + b))}',
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _FilasEstrellas(histograma: datos.histograma),
                const SizedBox(height: 16),
                Text('Mejor puntuados', style: tema.textTheme.titleSmall),
                for (final libro in datos.mejores)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: _Portada(libro: libro, ancho: 32),
                    title: Text(
                      libro.tituloVisible,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(textoPuntaje(libro.puntaje!)),
                    onTap: () => context.push(Rutas.libro(libro.id)),
                  ),
              ],
            ),
    );
  }
}

/// Reparto por estrellas: una fila por puntaje, de 5 a 1, con su barra y
/// cuántos libros tiene.
class _FilasEstrellas extends StatelessWidget {
  const _FilasEstrellas({required this.histograma});

  /// 5 valores: índice 0 = 1 estrella, … 4 = 5 estrellas.
  final List<int> histograma;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final acento = _Acento.of(context);
    final maximo = histograma.fold(0, (a, b) => a > b ? a : b);
    return Column(
      children: [
        for (var estrellas = 5; estrellas >= 1; estrellas--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Semantics(
              label:
                  '$estrellas ${estrellas == 1 ? 'estrella' : 'estrellas'}: '
                  '${_libros(histograma[estrellas - 1])}',
              excludeSemantics: true,
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    child: Text(
                      '$estrellas',
                      textAlign: TextAlign.end,
                      style: tema.textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.star_rounded, size: 16, color: acento),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: maximo == 0
                            ? 0
                            : histograma[estrellas - 1] / maximo,
                        minHeight: 12,
                        color: acento,
                        backgroundColor: acento.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${histograma[estrellas - 1]}',
                      textAlign: TextAlign.end,
                      style: tema.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------- 5. Categorías

class TarjetaCategorias extends ConsumerWidget {
  const TarjetaCategorias({super.key, required this.filtro});

  final FiltroEstadisticas filtro;

  /// Un pastel por categoría (hay 8, como el máximo de categorías).
  static List<Color> _colores(ColorScheme colores) => [
    for (final p in Pastel.values) p.acento(colores.brightness),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final categorias = ref.watch(categoriasLeidasProvider(filtro)).value;
    final colores = _colores(tema.colorScheme);
    void abrir(CategoriaLeida c) => mostrarLibrosLeidos(
      context,
      titulo: c.nombre,
      consulta: (filtro: filtro, mes: null, categoriaId: c.id),
    );

    return Tarjeta(
      titulo: 'Categorías más leídas',
      icono: Icons.donut_large,
      pastel: Pastel.rosa,
      child: switch (categorias) {
        null => const SizedBox(height: 160),
        [] => const _SinDatos(
          'Tus libros terminados aún no tienen categorías. Añádelas en su '
          'ficha o actívalas en Ajustes → Datos en línea.',
        ),
        final lista => Row(
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 32,
                  sectionsSpace: 2,
                  sections: [
                    for (final (i, c) in lista.indexed)
                      PieChartSectionData(
                        value: c.lecturas.toDouble(),
                        color: colores[i],
                        radius: 24,
                        showTitle: false,
                      ),
                  ],
                  pieTouchData: PieTouchData(
                    touchCallback: (evento, respuesta) {
                      final i = respuesta?.touchedSection?.touchedSectionIndex;
                      if (evento is FlTapUpEvent && i != null && i >= 0) {
                        abrir(lista[i]);
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                children: [
                  for (final (i, c) in lista.indexed)
                    InkWell(
                      onTap: () => abrir(c),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: colores[i],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                c.nombre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${c.porcentaje.round()} %',
                              style: tema.textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      },
    );
  }
}

// ------------------------------------------------------------- 6. Autores

class TarjetaAutores extends ConsumerWidget {
  const TarjetaAutores({super.key, required this.filtro});

  final FiltroEstadisticas filtro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final autores = ref.watch(autoresLeidosProvider(filtro)).value;
    final acento = Pastel.azul.acento(tema.brightness);
    return Tarjeta(
      titulo: 'Autores más leídos',
      icono: Icons.person_outline,
      pastel: Pastel.azul,
      child: switch (autores) {
        null => const SizedBox(height: 80),
        [] => const _SinDatos('Aquí aparecerán los autores que más lees.'),
        final lista => Column(
          children: [
            for (final (i, a) in lista.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${i + 1}',
                        style: tema.textTheme.labelLarge?.copyWith(
                          color: acento,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        a.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(_libros(a.libros), style: tema.textTheme.bodySmall),
                    if (a.promedio case final p?) ...[
                      const SizedBox(width: 12),
                      Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Pastel.mostaza.acento(tema.brightness),
                      ),
                      Text(_decimal(p), style: tema.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
          ],
        ),
      },
    );
  }
}

// ------------------------------------------------------------- 7. Resumen

class TarjetaResumen extends ConsumerWidget {
  const TarjetaResumen({super.key, required this.filtro});

  final FiltroEstadisticas filtro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(resumenLecturasProvider(filtro)).value;
    if (r == null) return const SizedBox.shrink();
    final datos = <({IconData icono, String valor, String etiqueta})>[
      (
        icono: Icons.menu_book_outlined,
        valor: '${r.lecturas}',
        etiqueta: r.lecturas == 1 ? 'libro leído' : 'libros leídos',
      ),
      (
        icono: Icons.description_outlined,
        valor: r.librosConPaginas == 0 ? '—' : '${r.paginas}',
        etiqueta: r.librosConPaginas == 0
            ? 'páginas (aún no se conocen)'
            : r.librosConPaginas == r.lecturas
            ? 'páginas leídas'
            : 'páginas (de ${_libros(r.librosConPaginas)})',
      ),
      (
        icono: Icons.schedule,
        valor: r.segundos == 0 ? '0 min' : formatearDuracion(r.segundos),
        etiqueta: 'leyendo',
      ),
      (
        icono: Icons.local_fire_department_outlined,
        valor: _dias(r.rachaActual),
        etiqueta: 'racha actual (mejor: ${_dias(r.rachaMaxima)})',
      ),
      if (r.masLargo case final l?)
        (
          icono: Icons.height,
          valor: '${l.numeroPaginas} págs.',
          etiqueta: 'el más largo: ${l.tituloVisible}',
        ),
      if (r.masRapida case final l?)
        (
          icono: Icons.bolt_outlined,
          valor: _dias(l.dias),
          etiqueta: 'la más rápida: ${l.libro.tituloVisible}',
        ),
      if (r.masLenta case final l?)
        (
          icono: Icons.hourglass_bottom,
          valor: _dias(l.dias),
          etiqueta: 'la más lenta: ${l.libro.tituloVisible}',
        ),
    ];
    return Tarjeta(
      titulo: 'Resumen',
      icono: Icons.auto_awesome_outlined,
      pastel: Pastel.menta,
      child: LayoutBuilder(
        builder: (context, limites) {
          final ancho = (limites.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 16,
            children: [
              for (final d in datos)
                SizedBox(
                  width: ancho,
                  child: _Dato(
                    icono: d.icono,
                    valor: d.valor,
                    etiqueta: d.etiqueta,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.icono,
    required this.valor,
    required this.etiqueta,
  });

  final IconData icono;
  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 20, color: _Acento.of(context)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(valor, style: tema.textTheme.titleMedium),
              Text(
                etiqueta,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------- 8. Tiempo leído

class TarjetaTiempo extends ConsumerWidget {
  const TarjetaTiempo({super.key, required this.filtro});

  final FiltroEstadisticas filtro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final t = ref.watch(tiempoLecturaProvider(filtro)).value;
    return Tarjeta(
      titulo: 'Tiempo de lectura',
      icono: Icons.timer_outlined,
      pastel: Pastel.durazno,
      child: switch (t) {
        null => const SizedBox(height: 160),
        final t when t.sesiones == 0 => const _SinDatos(
          'Cuando leas un rato en la app, aquí verás cuánto y qué.',
        ),
        final t => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${t.sesiones} ${t.sesiones == 1 ? 'sesión' : 'sesiones'} · '
              '${_decimal(t.unidadesPorSesion)} páginas por sesión',
              style: tema.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'Últimos ${EstadisticasLecturaRepository.diasRecientes} días',
              style: tema.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            _Barras(
              alto: 120,
              valores: [for (final d in t.ultimosDias) d.segundos / 60],
              etiquetas: [
                for (final (i, d) in t.ultimosDias.indexed)
                  i.isEven ? '${d.dia.day}' : '',
              ],
              textoValor: (minutos) =>
                  formatearDuracion((minutos * 60).round()),
            ),
            const SizedBox(height: 12),
            Text('Libros con más tiempo', style: tema.textTheme.titleSmall),
            for (final l in t.porLibro)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: _Portada(libro: l.libro, ancho: 32),
                title: Text(
                  l.libro.tituloVisible,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${l.sesiones} ${l.sesiones == 1 ? 'sesión' : 'sesiones'}'
                  ' · ${l.unidades} ${l.unidades == 1 ? 'página' : 'páginas'}',
                ),
                trailing: Text(formatearDuracion(l.segundos)),
                onTap: () => context.push(Rutas.libro(l.libro.id)),
              ),
          ],
        ),
      },
    );
  }
}
