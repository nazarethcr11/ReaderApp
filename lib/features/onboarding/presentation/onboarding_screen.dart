import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/acceso_almacenamiento.dart';
import 'acciones_acceso.dart';

/// Bienvenida: explica por qué hace falta el permiso antes de pedirlo.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final usaAccesoTotal =
        ref.watch(accesoProvider).value?.usaAccesoTotal ?? true;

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
                    Icons.local_library_outlined,
                    size: 72,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Te damos la bienvenida a MiLector',
                    style: tema.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'MiLector busca los libros guardados en tu dispositivo '
                    'para reunirlos en una biblioteca. Para encontrarlos '
                    'necesita permiso para leer tus archivos.',
                    style: tema.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const _Punto(
                    icono: Icons.search,
                    texto:
                        'Se usa solo para localizar y abrir libros '
                        '(EPUB, PDF, MOBI, cómics y otros formatos).',
                  ),
                  const _Punto(
                    icono: Icons.cloud_off_outlined,
                    texto:
                        'Tus archivos no salen del dispositivo: la app '
                        'no tiene cuentas ni sube nada a internet.',
                  ),
                  _Punto(
                    icono: Icons.settings_outlined,
                    texto: usaAccesoTotal
                        ? 'Al continuar se abrirán los ajustes del sistema. '
                              'Activa «Permitir acceso para gestionar todos '
                              'los archivos» y vuelve a MiLector.'
                        : 'Al continuar, Android te preguntará si permites '
                              'el acceso a los archivos. Pulsa «Permitir».',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () =>
                        ref.read(accesoProvider.notifier).solicitarPermiso(),
                    child: Text(
                      usaAccesoTotal
                          ? 'Abrir ajustes del sistema'
                          : 'Conceder acceso',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => elegirCarpetaYContinuar(context, ref),
                    child: const Text('Prefiero elegir las carpetas a mano'),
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

class _Punto extends StatelessWidget {
  const _Punto({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 16),
          Expanded(child: Text(texto, style: tema.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
