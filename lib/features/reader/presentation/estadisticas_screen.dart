import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formato.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../data/anotaciones_repository.dart';

/// Estadísticas de lectura: tiempo por día y por libro, y páginas por sesión.
class EstadisticasScreen extends ConsumerStatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  ConsumerState<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends ConsumerState<EstadisticasScreen> {
  late final Future<ResumenEstadisticas> _resumen = ref
      .read(estadisticasRepositoryProvider)
      .resumen();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas de lectura')),
      body: FutureBuilder<ResumenEstadisticas>(
        future: _resumen,
        builder: (context, datos) {
          final resumen = datos.data;
          if (datos.hasError) {
            return const Center(
              child: Text('No se pudieron cargar las estadísticas.'),
            );
          }
          if (resumen == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (resumen.sesiones == 0) {
            return const EstadoVacio(
              icono: Icons.insights_outlined,
              titulo: 'Aún no hay datos',
              mensaje:
                  'Las estadísticas aparecerán cuando leas durante un rato.',
            );
          }
          final maximoDia = resumen.porDia
              .map((d) => d.segundos)
              .fold(1, (a, b) => a > b ? a : b);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _Cifra(
                    valor: formatearDuracion(resumen.segundosTotales),
                    etiqueta: 'leído en total',
                  ),
                  _Cifra(
                    valor: '${resumen.sesiones}',
                    etiqueta: resumen.sesiones == 1 ? 'sesión' : 'sesiones',
                  ),
                  _Cifra(
                    valor: resumen.unidadesPorSesion.toStringAsFixed(1),
                    etiqueta: 'páginas por sesión',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Últimos ${EstadisticasRepository.diasEnResumen} días',
                style: tema.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 140,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final dia in resumen.porDia)
                      Expanded(
                        child: Tooltip(
                          message:
                              '${dia.dia.day}/${dia.dia.month}: '
                              '${formatearDuracion(dia.segundos)}',
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: 110 * dia.segundos / maximoDia + 2,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: dia.segundos == 0
                                      ? tema.colorScheme.surfaceContainerHighest
                                      : tema.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${dia.dia.day}',
                                style: tema.textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Por libro', style: tema.textTheme.titleMedium),
              for (final libro in resumen.porLibro)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    libro.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${libro.sesiones} '
                    '${libro.sesiones == 1 ? 'sesión' : 'sesiones'} · '
                    '${libro.unidades} páginas',
                  ),
                  trailing: Text(formatearDuracion(libro.segundos)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({required this.valor, required this.etiqueta});

  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            valor,
            style: tema.textTheme.titleLarge?.copyWith(
              color: tema.colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            etiqueta,
            style: tema.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
