import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/formats/formato_libro.dart';
import '../../data/biblioteca_repository.dart';
import '../../domain/consulta_biblioteca.dart';
import '../filtro_biblioteca.dart';

/// Abre la hoja de filtros de la Biblioteca (tipo de documento y fechas).
Future<void> mostrarHojaFiltros(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => const HojaFiltros(),
  );
}

/// Filtros de la Biblioteca. Lo que se cambia aquí no se aplica hasta pulsar
/// "Aplicar"; "Limpiar" quita todos los filtros y cierra.
class HojaFiltros extends ConsumerStatefulWidget {
  const HojaFiltros({super.key});

  @override
  ConsumerState<HojaFiltros> createState() => _HojaFiltrosState();
}

class _HojaFiltrosState extends ConsumerState<HojaFiltros> {
  /// Formatos marcados. Null hasta conocer los presentes en la biblioteca.
  Set<FormatoLibro>? _elegidos;

  late CampoFecha _campo;

  // Como mucho uno de los dos.
  AtajoFecha? _atajo;
  RangoDias? _rango;

  @override
  void initState() {
    super.initState();
    final fechas = ref.read(filtroBibliotecaProvider).fechas;
    _campo = fechas?.campo ?? CampoFecha.anadido;
    _atajo = fechas?.atajo;
    _rango = fechas?.rango;
  }

  bool get _hayFechas => _atajo != null || _rango != null;

  Future<void> _elegirRango() async {
    final hoy = DateTime.now();
    final actual = _rango ?? _atajo?.rango(hoy);
    final elegido = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1970),
      lastDate: DateTime(hoy.year, hoy.month, hoy.day),
      initialDateRange: actual == null
          ? null
          : DateTimeRange(start: actual.inicio, end: actual.fin),
      helpText: 'Rango de fechas',
    );
    if (elegido == null || !mounted) return;
    setState(() {
      _rango = RangoDias(elegido.start, elegido.end);
      _atajo = null;
    });
  }

  void _aplicar(List<FormatoLibro> presentes, Set<FormatoLibro> elegidos) {
    // Marcar todos equivale a no filtrar por tipo.
    final todos = presentes.every(elegidos.contains);
    ref
        .read(filtroBibliotecaProvider.notifier)
        .aplicarFiltros(
          formatos: todos ? const {} : {...elegidos},
          fechas: _hayFechas
              ? FiltroFechas(campo: _campo, atajo: _atajo, rango: _rango)
              : null,
        );
    Navigator.pop(context);
  }

  void _limpiar() {
    ref.read(filtroBibliotecaProvider.notifier).limpiarFiltros();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final conteo = ref.watch(conteoFormatosProvider).value;
    if (conteo == null) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final presentes = conteo.keys.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final filtroFormatos = ref.read(filtroBibliotecaProvider).formatos;
    final elegidos = _elegidos ??= filtroFormatos.isEmpty
        ? presentes.toSet()
        : filtroFormatos.where(conteo.containsKey).toSet();
    final faltaTipo = presentes.isNotEmpty && elegidos.isEmpty;

    final tema = Theme.of(context);
    final encabezado = tema.textTheme.titleSmall;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text('Filtros', style: tema.textTheme.titleLarge),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Tipo de documento', style: encabezado),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _elegidos = presentes.toSet()),
                      child: const Text('Todos'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _elegidos = {}),
                      child: const Text('Ninguno'),
                    ),
                  ],
                ),
                if (presentes.isEmpty)
                  const Text('Aún no hay libros en la biblioteca.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final formato in presentes)
                        FilterChip(
                          label: Text(
                            '${formato.etiqueta} · ${conteo[formato]}',
                          ),
                          selected: elegidos.contains(formato),
                          onSelected: (marcado) => setState(() {
                            marcado
                                ? elegidos.add(formato)
                                : elegidos.remove(formato);
                          }),
                        ),
                    ],
                  ),
                if (faltaTipo)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Elige al menos un tipo.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Text('Rango de fechas', style: encabezado),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final campo in CampoFecha.values)
                      ChoiceChip(
                        label: Text(campo.etiqueta),
                        selected: _campo == campo,
                        onSelected: (_) => setState(() => _campo = campo),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final atajo in AtajoFecha.values)
                      ChoiceChip(
                        label: Text(atajo.etiqueta),
                        selected: _atajo == atajo,
                        onSelected: (marcado) => setState(() {
                          _atajo = marcado ? atajo : null;
                          _rango = null;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _rango == null
                            ? 'Elegir fechas…'
                            : describirRango(_rango!),
                      ),
                      onPressed: _elegirRango,
                    ),
                    if (_hayFechas)
                      TextButton.icon(
                        icon: const Icon(Icons.close),
                        label: const Text('Sin límite de fechas'),
                        onPressed: () => setState(() {
                          _atajo = null;
                          _rango = null;
                        }),
                      ),
                  ],
                ),
                if (_hayFechas && _campo == CampoFecha.ultimoAbierto)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Los libros que nunca has abierto no aparecerán.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 24, 16),
          child: Row(
            children: [
              TextButton(onPressed: _limpiar, child: const Text('Limpiar')),
              const Spacer(),
              FilledButton(
                onPressed: faltaTipo
                    ? null
                    : () => _aplicar(presentes, elegidos),
                child: const Text('Aplicar'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
