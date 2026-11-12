import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/estado_vacio.dart';

/// Pestaña Biblioteca. Por ahora vacía: el escaneo de libros llega más adelante.
class BibliotecaScreen extends StatelessWidget {
  const BibliotecaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca')),
      body: const EstadoVacio(
        icono: Icons.local_library_outlined,
        titulo: 'Tu biblioteca está vacía',
        mensaje: 'Aquí aparecerán los libros de tu dispositivo.',
      ),
    );
  }
}
