import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/estado_vacio.dart';

/// Pestaña Recientes. Por ahora vacía.
class RecientesScreen extends StatelessWidget {
  const RecientesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recientes')),
      body: const EstadoVacio(
        icono: Icons.history,
        titulo: 'Sin lecturas recientes',
        mensaje: 'Aquí aparecerán los últimos libros que abras.',
      ),
    );
  }
}
