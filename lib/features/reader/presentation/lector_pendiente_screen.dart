import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../library/data/biblioteca_repository.dart';

/// Pantalla provisional de `/reader/:id` hasta que exista el lector.
/// Abrirla ya cuenta como lectura: anota la fecha y marca el libro como
/// "Leyendo".
class LectorPendienteScreen extends ConsumerStatefulWidget {
  const LectorPendienteScreen({super.key, required this.libroId});

  final int libroId;

  @override
  ConsumerState<LectorPendienteScreen> createState() =>
      _LectorPendienteScreenState();
}

class _LectorPendienteScreenState extends ConsumerState<LectorPendienteScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(bibliotecaRepositoryProvider).registrarApertura(widget.libroId);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final libro = ref.watch(libroProvider(widget.libroId));

    return Scaffold(
      appBar: AppBar(title: Text(libro.value?.titulo ?? 'Lector')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: libro.when(
            loading: () => const CircularProgressIndicator(),
            error: (_, _) => const Text('No se pudo cargar el libro.'),
            data: (libro) => libro == null
                ? const Text('Este libro ya no está en la biblioteca.')
                : Column(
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
      ),
    );
  }
}
