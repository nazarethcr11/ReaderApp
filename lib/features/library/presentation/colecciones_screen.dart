import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/estado_vacio.dart';

/// Pestaña Colecciones. Por ahora vacía.
class ColeccionesScreen extends StatelessWidget {
  const ColeccionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Colecciones')),
      body: const EstadoVacio(
        icono: Icons.collections_bookmark_outlined,
        titulo: 'Sin colecciones',
        mensaje: 'Aquí podrás agrupar tus libros en colecciones.',
      ),
    );
  }
}
