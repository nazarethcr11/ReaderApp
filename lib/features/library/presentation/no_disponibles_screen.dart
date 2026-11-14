import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/libro_visible.dart';
import '../../../core/utils/formato.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../data/biblioteca_repository.dart';

/// Ajustes → Libros no disponibles: libros cuyo archivo no encontró el
/// escáner. Se conservan con su historial por si el archivo vuelve; aquí se
/// pueden purgar definitivamente.
class NoDisponiblesScreen extends ConsumerWidget {
  const NoDisponiblesScreen({super.key});

  static const _avisoHistorial =
      'Se borrarán también su progreso, marcadores, subrayados, notas, '
      'estadísticas y su lugar en las colecciones. No se puede deshacer.';

  Future<bool> _confirmar(
    BuildContext context, {
    required String titulo,
    required String mensaje,
  }) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogo).colorScheme.error,
              foregroundColor: Theme.of(dialogo).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: const Text('Purgar'),
          ),
        ],
      ),
    );
    return confirmado ?? false;
  }

  Future<void> _purgarUno(
    BuildContext context,
    WidgetRef ref,
    Libro libro,
  ) async {
    final repositorio = ref.read(bibliotecaRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    if (!await _confirmar(
      context,
      titulo: '¿Purgar «${libro.tituloVisible}»?',
      mensaje: _avisoHistorial,
    )) {
      return;
    }
    await repositorio.purgarNoDisponible(libro.id);
    mensajes.showSnackBar(
      SnackBar(content: Text('«${libro.tituloVisible}» purgado')),
    );
  }

  Future<void> _purgarTodos(
    BuildContext context,
    WidgetRef ref,
    int total,
  ) async {
    final repositorio = ref.read(bibliotecaRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    if (!await _confirmar(
      context,
      titulo: total == 1
          ? '¿Purgar 1 libro no disponible?'
          : '¿Purgar $total libros no disponibles?',
      mensaje: _avisoHistorial,
    )) {
      return;
    }
    final borrados = await repositorio.purgarNoDisponibles();
    mensajes.showSnackBar(
      SnackBar(
        content: Text(
          borrados == 1 ? '1 libro purgado' : '$borrados libros purgados',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libros = ref.watch(noDisponiblesProvider).value;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Libros no disponibles'),
        actions: [
          if (libros != null && libros.isNotEmpty)
            TextButton(
              onPressed: () => _purgarTodos(context, ref, libros.length),
              child: const Text('Purgar todos'),
            ),
        ],
      ),
      body: switch (libros) {
        null => const Center(child: CircularProgressIndicator()),
        [] => const EstadoVacio(
          icono: Icons.link,
          titulo: 'Todos los libros están disponibles',
          mensaje:
              'Si el escáner deja de encontrar el archivo de un libro, '
              'aparecerá aquí con su historial.',
        ),
        _ => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'El escáner no encontró estos archivos en su ruta. Se '
                'conservan con su progreso y anotaciones: si el archivo '
                'vuelve a la misma ruta, el libro reaparece en la biblioteca '
                'al volver a escanear.',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final libro in libros)
              ListTile(
                leading: const Icon(Icons.link_off),
                title: Text(
                  libro.tituloVisible,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${libro.ruta}\n'
                  'No disponible desde el '
                  '${formatearFecha(libro.noDisponibleDesde!)}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_forever_outlined),
                  tooltip: 'Purgar',
                  onPressed: () => _purgarUno(context, ref, libro),
                ),
              ),
          ],
        ),
      },
    );
  }
}
