import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/estado_vacio.dart';
import '../data/estadisticas_lectura_repository.dart';
import '../domain/estadisticas_lectura.dart';
import 'tarjetas_estadisticas.dart';

/// Año elegido (null: todo el tiempo) y si cuentan las relecturas. Dura lo
/// que la sesión.
class FiltroEstadisticasNotifier extends Notifier<FiltroEstadisticas> {
  @override
  FiltroEstadisticas build() => FiltroEstadisticas(anio: DateTime.now().year);

  void elegirAnio(int? anio) =>
      state = FiltroEstadisticas(anio: anio, relecturas: state.relecturas);

  void incluirRelecturas(bool incluir) =>
      state = FiltroEstadisticas(anio: state.anio, relecturas: incluir);
}

final filtroEstadisticasProvider =
    NotifierProvider<FiltroEstadisticasNotifier, FiltroEstadisticas>(
      FiltroEstadisticasNotifier.new,
    );

/// Pestaña Estadísticas: lo leído (períodos terminados) y el tiempo de
/// lectura, en tarjetas que se actualizan en vivo.
class EstadisticasScreen extends ConsumerWidget {
  const EstadisticasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(filtroEstadisticasProvider);
    final notificador = ref.read(filtroEstadisticasProvider.notifier);
    final porAnio = ref.watch(lecturasPorAnioProvider(true)).value;
    final tiempo = ref
        .watch(tiempoLecturaProvider(const FiltroEstadisticas()))
        .value;
    final esteAnio = DateTime.now().year;
    final anios = {...?porAnio?.keys, esteAnio}.toList()
      ..sort((a, b) => b.compareTo(a));

    final Widget cuerpo;
    if (porAnio == null || tiempo == null) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (porAnio.isEmpty && tiempo.sesiones == 0) {
      cuerpo = const EstadoVacio(
        icono: Icons.insights_outlined,
        titulo: 'Tus estadísticas empezarán pronto',
        mensaje:
            'Cuando termines un libro o leas un rato en la app, aquí verás '
            'tu ritmo, tus géneros favoritos y mucho más.',
      );
    } else {
      final anio = filtro.anio;
      cuerpo = ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final a in anios)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$a'),
                      selected: anio == a,
                      onSelected: (_) => notificador.elegirAnio(a),
                    ),
                  ),
                ChoiceChip(
                  label: const Text('Todo el tiempo'),
                  selected: anio == null,
                  onSelected: (_) => notificador.elegirAnio(null),
                ),
              ],
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Incluir relecturas'),
            subtitle: const Text('Un libro releído cuenta cada vez'),
            value: filtro.relecturas,
            onChanged: notificador.incluirRelecturas,
          ),
          if (anio != null) ...[
            TarjetaMeta(filtro: filtro, anio: anio),
            TarjetaPorMes(filtro: filtro, anio: anio),
          ],
          TarjetaPorAnio(relecturas: filtro.relecturas),
          TarjetaResumen(filtro: filtro),
          TarjetaPuntajes(filtro: filtro),
          TarjetaCategorias(filtro: filtro),
          TarjetaAutores(filtro: filtro),
          TarjetaTiempo(filtro: filtro),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: cuerpo,
    );
  }
}
