import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/acceso_almacenamiento.dart';
import 'acciones_acceso.dart';

/// Se muestra cuando el usuario no concedió el permiso de almacenamiento.
class PermisoDenegadoScreen extends ConsumerWidget {
  const PermisoDenegadoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final acceso = ref.watch(accesoProvider).value;
    final usaAccesoTotal = acceso?.usaAccesoTotal ?? true;
    final requiereAjustesDeApp = acceso?.requiereAjustesDeApp ?? false;

    final String explicacion;
    if (usaAccesoTotal) {
      explicacion =
          'El permiso «Acceso a todos los archivos» sigue desactivado. '
          'Pulsa Reintentar para volver a los ajustes del sistema y activarlo.';
    } else if (requiereAjustesDeApp) {
      explicacion =
          'Android ya no muestra la pregunta del permiso. Pulsa Reintentar '
          'para abrir los ajustes de la app y activa allí el permiso de '
          'almacenamiento (Permisos → Almacenamiento).';
    } else {
      explicacion =
          'No se concedió el permiso para leer archivos. Pulsa Reintentar '
          'para que Android vuelva a preguntarte.';
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.folder_off_outlined,
                    size: 72,
                    color: tema.colorScheme.error,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'MiLector no puede ver tus libros',
                    style: tema.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    explicacion,
                    style: tema.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () =>
                        ref.read(accesoProvider.notifier).solicitarPermiso(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => elegirCarpetaYContinuar(context, ref),
                    icon: const Icon(Icons.create_new_folder_outlined),
                    label: const Text('Elegir carpetas a mano'),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Si eliges carpetas, MiLector solo leerá los libros que '
                    'haya dentro de ellas. Podrás conceder el permiso más '
                    'adelante desde Ajustes.',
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
      ),
    );
  }
}
