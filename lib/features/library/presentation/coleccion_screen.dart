import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/estado_vacio.dart';
import '../data/biblioteca_repository.dart';
import 'widgets/vistas_libros.dart';

/// Libros de una colección.
class ColeccionScreen extends ConsumerWidget {
  const ColeccionScreen({super.key, required this.coleccionId});

  final int coleccionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coleccion = ref.watch(coleccionProvider(coleccionId)).value;
    final libros =
        ref.watch(librosDeColeccionProvider(coleccionId)).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(coleccion?.nombre ?? 'Colección')),
      body: libros.isEmpty
          ? const EstadoVacio(
              icono: Icons.collections_bookmark_outlined,
              titulo: 'Colección vacía',
              mensaje:
                  'Mantén pulsado un libro de la biblioteca y elige '
                  '«Mover a colección» para añadirlo aquí.',
            )
          : ListaLibros(libros: libros),
    );
  }
}
