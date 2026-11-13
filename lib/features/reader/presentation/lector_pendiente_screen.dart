import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';

/// Aviso para los formatos que todavía no tienen lector.
class LectorPendiente extends StatelessWidget {
  const LectorPendiente({super.key, required this.libro});

  final Libro libro;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(libro.titulo)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_stories_outlined,
                size: 72,
                color: tema.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Lector pendiente: ${libro.formato.etiqueta}',
                style: tema.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                libro.ruta,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
