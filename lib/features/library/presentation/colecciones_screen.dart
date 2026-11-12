import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/rutas.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../data/biblioteca_repository.dart';

/// Pestaña Colecciones: lista de colecciones creadas por el usuario.
class ColeccionesScreen extends ConsumerWidget {
  const ColeccionesScreen({super.key});

  Future<void> _crear(BuildContext context, WidgetRef ref) async {
    final nombre = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogoNombre(),
    );
    if (nombre == null || nombre.isEmpty) return;
    await ref.read(bibliotecaRepositoryProvider).crearColeccion(nombre);
  }

  Future<void> _eliminar(
    BuildContext context,
    WidgetRef ref,
    ColeccionConTotal c,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('¿Eliminar colección?'),
        content: Text(
          'Se eliminará «${c.coleccion.nombre}». '
          'Los libros que contiene no se borran.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    await ref
        .read(bibliotecaRepositoryProvider)
        .eliminarColeccion(c.coleccion.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colecciones = ref.watch(coleccionesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Colecciones')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _crear(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nueva colección'),
      ),
      body: colecciones.isEmpty
          ? const EstadoVacio(
              icono: Icons.collections_bookmark_outlined,
              titulo: 'Sin colecciones',
              mensaje:
                  'Crea una colección o mantén pulsado un libro de la '
                  'biblioteca y elige «Mover a colección».',
            )
          : ListView.builder(
              // Hueco para que el botón flotante no tape la última fila.
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: colecciones.length,
              itemBuilder: (context, i) {
                final c = colecciones[i];
                return ListTile(
                  leading: const Icon(Icons.collections_bookmark_outlined),
                  title: Text(c.coleccion.nombre),
                  subtitle: Text(
                    c.total == 1 ? '1 libro' : '${c.total} libros',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Eliminar colección',
                    onPressed: () => _eliminar(context, ref, c),
                  ),
                  onTap: () => context.push(Rutas.coleccion(c.coleccion.id)),
                );
              },
            ),
    );
  }
}

class _DialogoNombre extends StatefulWidget {
  const _DialogoNombre();

  @override
  State<_DialogoNombre> createState() => _DialogoNombreState();
}

class _DialogoNombreState extends State<_DialogoNombre> {
  final _nombre = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _aceptar() => Navigator.of(context).pop(_nombre.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva colección'),
      content: TextField(
        controller: _nombre,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Nombre'),
        onSubmitted: (_) => _aceptar(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _aceptar, child: const Text('Crear')),
      ],
    );
  }
}
