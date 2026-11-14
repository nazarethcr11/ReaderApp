import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/estado_vacio.dart';
import '../data/biblioteca_repository.dart';
import 'widgets/vistas_libros.dart';

/// Pestaña Recientes: libros abiertos alguna vez, del más reciente al más
/// antiguo.
class RecientesScreen extends ConsumerWidget {
  const RecientesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(librosProvider).value ?? const [];
    final recientes = todos.where((l) => l.ultimaLectura != null).toList()
      ..sort((a, b) => b.ultimaLectura!.compareTo(a.ultimaLectura!));

    return Scaffold(
      appBar: AppBar(title: const Text('Recientes')),
      body: recientes.isEmpty
          ? const EstadoVacio(
              icono: Icons.history,
              titulo: 'Sin lecturas recientes',
              mensaje: 'Aquí aparecerán los últimos libros que abras.',
            )
          : ListaLibros(
              libros: recientes,
              duplicados: ref.watch(duplicadosProvider).value ?? const {},
            ),
    );
  }
}
