import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/acceso_almacenamiento.dart';
import '../../../core/storage/carpetas_repository.dart';
import 'modo_tema_provider.dart';

/// Pestaña Ajustes: apariencia y acceso al almacenamiento.
class AjustesScreen extends ConsumerWidget {
  const AjustesScreen({super.key});

  Future<void> _anadirCarpeta(BuildContext context, WidgetRef ref) async {
    final mensajes = ScaffoldMessenger.of(context);
    try {
      await ref.read(carpetasRepositoryProvider).elegirYAnadir();
    } on PlatformException catch (e) {
      mensajes.showSnackBar(
        SnackBar(content: Text(e.message ?? 'No se pudo añadir la carpeta.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modoTema = ref.watch(modoTemaProvider);
    final acceso = ref.watch(accesoProvider).value;
    final carpetas = ref.watch(carpetasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          const _TituloSeccion('Apariencia'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('Sistema'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Claro'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Oscuro'),
                ),
              ],
              selected: {modoTema},
              onSelectionChanged: (seleccion) =>
                  ref.read(modoTemaProvider.notifier).cambiar(seleccion.first),
            ),
          ),
          const _TituloSeccion('Almacenamiento'),
          if (acceso != null)
            ListTile(
              leading: Icon(
                acceso.permisoConcedido
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
              ),
              title: Text(
                acceso.usaAccesoTotal
                    ? 'Acceso a todos los archivos'
                    : 'Acceso al almacenamiento',
              ),
              subtitle: Text(
                acceso.permisoConcedido
                    ? 'Concedido'
                    : 'No concedido: solo se usarán las carpetas añadidas.',
              ),
              trailing: acceso.permisoConcedido
                  ? null
                  : TextButton(
                      onPressed: () =>
                          ref.read(accesoProvider.notifier).solicitarPermiso(),
                      child: const Text('Conceder'),
                    ),
            ),
          const _TituloSeccion('Carpetas añadidas'),
          ...carpetas.when(
            data: (lista) => [
              if (lista.isEmpty)
                const ListTile(title: Text('No has añadido ninguna carpeta.')),
              for (final carpeta in lista)
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(carpeta.nombre),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Quitar carpeta',
                    onPressed: () =>
                        ref.read(carpetasRepositoryProvider).quitar(carpeta),
                  ),
                ),
            ],
            loading: () => const [ListTile(title: Text('Cargando carpetas…'))],
            error: (error, _) => const [
              ListTile(title: Text('No se pudieron cargar las carpetas.')),
            ],
          ),
          ListTile(
            leading: const Icon(Icons.create_new_folder_outlined),
            title: const Text('Añadir carpeta'),
            onTap: () => _anadirCarpeta(context, ref),
          ),
        ],
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        texto,
        style: tema.textTheme.titleSmall?.copyWith(
          color: tema.colorScheme.primary,
        ),
      ),
    );
  }
}
