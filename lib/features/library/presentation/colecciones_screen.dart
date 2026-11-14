import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/preferencias_repository.dart';
import '../../../core/router/rutas.dart';
import '../data/biblioteca_repository.dart';
import '../domain/colecciones_sistema.dart';
import 'coleccion_screen.dart';

/// Aviso que dejó la migración v7 si renombró colecciones que chocaban.
final _avisoColeccionesProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref
      .watch(preferenciasRepositoryProvider)
      .leer(ClavesPreferencias.avisoColecciones),
);

/// Pestaña Colecciones: arriba las cuatro del sistema (siempre visibles, ni
/// se borran ni se renombran) y debajo las creadas por el usuario.
class ColeccionesScreen extends ConsumerWidget {
  const ColeccionesScreen({super.key});

  Future<void> _crear(BuildContext context, WidgetRef ref) async {
    final nombre = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogoNombre(),
    );
    if (nombre == null || nombre.isEmpty || !context.mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    void avisar(String texto) {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texto)));
    }

    try {
      final creada = await ref
          .read(bibliotecaRepositoryProvider)
          .crearColeccion(nombre);
      if (!creada.nueva) avisar('Ya existe la colección «${creada.nombre}».');
    } on NombreColeccionReservado catch (error) {
      avisar(error.mensaje);
    }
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

  Future<void> _cerrarAviso(WidgetRef ref) async {
    await ref
        .read(preferenciasRepositoryProvider)
        .borrar(ClavesPreferencias.avisoColecciones);
    ref.invalidate(_avisoColeccionesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colecciones = ref.watch(coleccionesProvider).value ?? const [];
    final aviso = ref.watch(_avisoColeccionesProvider).value;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Colecciones')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _crear(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nueva colección'),
      ),
      body: ListView(
        // Hueco para que el botón flotante no tape la última fila.
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          if (aviso != null)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              color: tema.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(aviso),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () => _cerrarAviso(ref),
                        child: const Text('Entendido'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          for (final coleccion in ColeccionSistema.values)
            _FilaSistema(coleccion: coleccion),
          const Divider(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Mis colecciones',
              style: tema.textTheme.titleSmall?.copyWith(
                color: tema.colorScheme.primary,
              ),
            ),
          ),
          if (colecciones.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Crea una colección o mantén pulsado un libro de la '
                'biblioteca y elige «Mover a colección».',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final c in colecciones)
              FilaColeccion(
                nombre: c.coleccion.nombre,
                total: c.total,
                icono: Icons.collections_bookmark_outlined,
                alTocar: () => context.push(Rutas.coleccion(c.coleccion.id)),
                accion: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Eliminar colección',
                  onPressed: () => _eliminar(context, ref, c),
                ),
              ),
        ],
      ),
    );
  }
}

/// Colección del sistema con su contador y la portada del libro abierto más
/// recientemente.
class _FilaSistema extends ConsumerWidget {
  const _FilaSistema({required this.coleccion});

  final ColeccionSistema coleccion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libros = ref.watch(librosDeSistemaProvider(coleccion)).value;
    return FilaColeccion(
      nombre: coleccion.nombre,
      total: libros?.length ?? 0,
      icono: iconoColeccionSistema(coleccion),
      // La lista ya viene con lo abierto más recientemente primero.
      portada: libros == null || libros.isEmpty ? null : libros.first.libro,
      alTocar: () => context.push(Rutas.coleccionSistema(coleccion.name)),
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
