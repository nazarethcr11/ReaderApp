import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/preferencias_repository.dart';
import '../../../core/router/rutas.dart';
import '../../../core/storage/acceso_almacenamiento.dart';
import '../../../core/storage/carpetas_repository.dart';
import '../../library/data/biblioteca_repository.dart';
import '../../library/data/config_escaneo.dart';
import '../../library/data/en_linea/datos_en_linea.dart';
import '../../library/data/escaner/modelos_escaneo.dart';
import '../../library/data/servicio_escaneo.dart';
import '../../reader/data/preferencias_lector.dart';
import '../../seguimiento/data/preferencias_seguimiento.dart';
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
    final config = ref.watch(configEscaneoProvider).value;
    final escaneo = ref.watch(escaneoProvider);
    final quitados = ref.watch(numQuitadosProvider).value ?? 0;
    final noDisponibles = ref.watch(noDisponiblesProvider).value?.length ?? 0;
    final teclasVolumen = ref.watch(teclasVolumenProvider).value ?? true;
    final leyendoAlAbrir =
        ref.watch(marcarLeyendoAlAbrirProvider).value ?? true;
    final autoCategorias = ref.watch(autoCategoriasProvider).value ?? false;
    final soloWifi = ref.watch(soloWifiProvider).value ?? true;
    void cambiarConfig(ConfigEscaneo nueva) =>
        ref.read(configEscaneoProvider.notifier).cambiar(nueva);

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
          const _TituloSeccion('Escaneo de libros'),
          if (config != null) ...[
            SwitchListTile(
              title: const Text('Excluir carpetas y archivos ocultos'),
              subtitle: const Text('Los que empiezan por punto'),
              value: config.excluirOcultas,
              onChanged: (v) =>
                  cambiarConfig(config.copiarCon(excluirOcultas: v)),
            ),
            SwitchListTile(
              title: const Text('Excluir carpetas con .nomedia'),
              value: config.excluirNomedia,
              onChanged: (v) =>
                  cambiarConfig(config.copiarCon(excluirNomedia: v)),
            ),
            SwitchListTile(
              title: const Text('Excluir carpetas de sistema'),
              subtitle: const Text('Android/data y Android/obb'),
              value: config.excluirAndroid,
              onChanged: (v) =>
                  cambiarConfig(config.copiarCon(excluirAndroid: v)),
            ),
            SwitchListTile(
              title: const Text('Ignorar .txt de menos de 2 KB'),
              subtitle: const Text('Suelen ser registros de otras apps'),
              value: config.ignorarTxtPequenos,
              onChanged: (v) =>
                  cambiarConfig(config.copiarCon(ignorarTxtPequenos: v)),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Volver a escanear ahora'),
            subtitle: Text(
              escaneo.enCurso
                  ? escaneo.mensaje
                  : escaneo.error ??
                        escaneo.resumen ??
                        'Los cambios de arriba se aplican al escanear',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            enabled: !escaneo.enCurso,
            onTap: () => ref.read(escaneoProvider.notifier).escanear(),
          ),
          if (quitados > 0)
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('Restaurar libros quitados'),
              subtitle: Text(
                quitados == 1
                    ? '1 libro quitado de la biblioteca'
                    : '$quitados libros quitados de la biblioteca',
              ),
              onTap: () =>
                  ref.read(bibliotecaRepositoryProvider).restaurarQuitados(),
            ),
          if (noDisponibles > 0)
            ListTile(
              leading: const Icon(Icons.link_off),
              title: const Text('Libros no disponibles'),
              subtitle: Text(
                noDisponibles == 1
                    ? '1 libro cuyo archivo ya no se encuentra'
                    : '$noDisponibles libros cuyo archivo ya no se encuentra',
              ),
              onTap: () => context.push(Rutas.noDisponibles),
            ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('Cuenta y sincronización'),
            subtitle: const Text('Tus datos en todos tus dispositivos'),
            onTap: () => context.push(Rutas.sincronizacion),
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: const Text('Traducciones'),
            subtitle: const Text('Libros enviados a traducir al español'),
            onTap: () => context.push(Rutas.traducciones),
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Copia de seguridad'),
            subtitle: const Text(
              'Exportar o importar tu progreso, notas y colecciones',
            ),
            onTap: () => context.push(Rutas.respaldo),
          ),
          const _TituloSeccion('Lectura'),
          SwitchListTile(
            title: const Text('Pasar página con los botones de volumen'),
            subtitle: const Text('Solo mientras hay un libro abierto'),
            value: teclasVolumen,
            onChanged: (v) =>
                ref.read(teclasVolumenProvider.notifier).cambiar(v),
          ),
          SwitchListTile(
            title: const Text('Marcar como leyendo al abrir'),
            subtitle: const Text(
              'Abrir un libro por leer o sin estado lo pasa a «Leyendo»',
            ),
            value: leyendoAlAbrir,
            onChanged: (v) =>
                ref.read(marcarLeyendoAlAbrirProvider.notifier).cambiar(v),
          ),
          const _TituloSeccion('Datos en línea'),
          SwitchListTile(
            title: const Text('Completar categorías automáticamente'),
            subtitle: const Text(
              'Para los libros que estás leyendo o has terminado y no tienen '
              'categorías. Consulta Open Library, Google Books y Wikidata en '
              'segundo plano.',
            ),
            value: autoCategorias,
            onChanged: (activo) async {
              await ref.read(autoCategoriasProvider.notifier).cambiar(activo);
              if (activo) {
                await ref
                    .read(autocompletadoCategoriasProvider.notifier)
                    .ejecutar();
              }
            },
          ),
          SwitchListTile(
            title: const Text('Solo con Wi-Fi'),
            subtitle: const Text('No gastar datos móviles al completar'),
            value: soloWifi,
            onChanged: autoCategorias
                ? (v) => ref.read(soloWifiProvider.notifier).cambiar(v)
                : null,
          ),
          const _ClaveGoogleBooks(),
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

final _claveGoogleProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref
      .watch(preferenciasRepositoryProvider)
      .leer(ClavesPreferencias.googleBooksClave),
);

/// Clave opcional de la API de Google Books: sin ella se comparte un límite
/// de peticiones con todos los que tampoco la usan.
class _ClaveGoogleBooks extends ConsumerWidget {
  const _ClaveGoogleBooks();

  Future<void> _editar(
    BuildContext context,
    WidgetRef ref,
    String? actual,
  ) async {
    final nueva = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoClave(actual: actual),
    );
    if (nueva == null) return;
    final preferencias = ref.read(preferenciasRepositoryProvider);
    if (nueva.isEmpty) {
      await preferencias.borrar(ClavesPreferencias.googleBooksClave);
    } else {
      await preferencias.guardar(ClavesPreferencias.googleBooksClave, nueva);
    }
    ref.invalidate(_claveGoogleProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clave = ref.watch(_claveGoogleProvider).value;
    final tieneClave = clave != null && clave.isNotEmpty;
    return ListTile(
      leading: const Icon(Icons.key_outlined),
      title: const Text('Clave de Google Books (opcional)'),
      subtitle: Text(
        tieneClave
            ? 'Configurada'
            : 'Sin clave: funciona, con un límite de peticiones compartido',
      ),
      onTap: () => _editar(context, ref, clave),
    );
  }
}

/// Es dueño de su controlador: liberarlo desde fuera al cerrar rompía la app
/// durante la animación de salida del diálogo.
class _DialogoClave extends StatefulWidget {
  const _DialogoClave({required this.actual});

  final String? actual;

  @override
  State<_DialogoClave> createState() => _DialogoClaveState();
}

class _DialogoClaveState extends State<_DialogoClave> {
  late final _controlador = TextEditingController(text: widget.actual);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Clave de Google Books'),
      content: TextField(
        controller: _controlador,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Clave de API',
          helperText: 'Déjala vacía para usar Google Books sin clave.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controlador.text.trim()),
          child: const Text('Guardar'),
        ),
      ],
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
