import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/utils/formato.dart';
import '../../../../core/widgets/estado_vacio.dart';
import '../../../../core/widgets/estrellas_puntaje.dart';
import '../../../seguimiento/data/estadisticas_repository.dart';
import '../../../seguimiento/data/periodos_repository.dart';
import '../../../seguimiento/domain/servicio_estado_lectura.dart';
import '../../data/biblioteca_repository.dart';
import '../../data/portadas_propias.dart';
import '../filtro_biblioteca.dart';
import '../widgets/acciones_libro.dart';
import '../../data/en_linea/datos_en_linea.dart';
import 'buscar_datos_screen.dart';
import 'recorte_portada_screen.dart';
import 'secciones_detalle.dart';
import 'selector_puntaje.dart';

/// Busca una portada en internet para [libro] y devuelve la ruta del
/// archivo guardado, o null si se cancela. Null: la opción "Buscar en
/// línea" aparece desactivada.
typedef BuscadorPortadas = Future<String?> Function(
  BuildContext context,
  Libro libro,
);

/// Por defecto, la búsqueda en Open Library y Google Books en modo "solo
/// portada".
final buscadorPortadasProvider = Provider<BuscadorPortadas?>(
  (ref) =>
      (context, libro) => Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => BuscarDatosScreen(libro: libro, soloPortada: true),
        ),
      ),
);

/// Ficha de un libro: portada, datos editables, seguimiento de lectura,
/// categorías, información del archivo y acciones. Todo se guarda al
/// instante (con "Deshacer") y se actualiza en vivo.
class DetalleLibroScreen extends ConsumerWidget {
  const DetalleLibroScreen({
    super.key,
    required this.libroId,
    this.desdeLector = false,
  });

  final int libroId;

  /// Se abrió desde el lector: "Abrir" vuelve a él.
  final bool desdeLector;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(libroProvider(libroId));
    final libro = datos.value;
    if (libro == null) {
      return Scaffold(
        appBar: AppBar(),
        body: datos.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EstadoVacio(
                icono: Icons.menu_book_outlined,
                titulo: 'Libro no encontrado',
                mensaje: 'Este libro ya no está en la biblioteca.',
              ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _Cabecera(libro: libro),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList.list(
              children: [
                _TituloAutor(libro: libro),
                const SizedBox(height: 24),
                _EstadoYFavorito(libro: libro),
                const SizedBox(height: 24),
                _Puntaje(libro: libro),
                const SizedBox(height: 24),
                SeccionHistorial(libro: libro),
                const SizedBox(height: 24),
                _TiempoYProgreso(libro: libro),
                const SizedBox(height: 24),
                SeccionCategorias(libro: libro),
                const SizedBox(height: 16),
                SeccionArchivo(libro: libro),
                const SizedBox(height: 16),
                SeccionAcciones(libro: libro, desdeLector: desdeLector),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Cabecera

class _Cabecera extends ConsumerWidget {
  const _Cabecera({required this.libro});

  final Libro libro;

  static const _alto = 380.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final ruta = libro.portadaVisible;
    final archivo = ruta == null ? null : File(ruta);

    return SliverAppBar(
      pinned: true,
      expandedHeight: _alto,
      flexibleSpace: LayoutBuilder(
        builder: (context, limites) {
          final arriba = MediaQuery.paddingOf(context).top;
          final plegada = limites.maxHeight <= kToolbarHeight + arriba + 8;
          return FlexibleSpaceBar(
            // El título solo cuando la cabecera está plegada.
            title: plegada
                ? Text(
                    libro.tituloVisible,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleMedium,
                  )
                : null,
            centerTitle: false,
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Fondo: la misma portada, difuminada.
                if (archivo != null)
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                    child: Image.file(
                      archivo,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  )
                else
                  ColoredBox(color: tema.colorScheme.surfaceContainerHighest),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        tema.colorScheme.surface.withValues(alpha: 0.2),
                        tema.colorScheme.surface,
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: arriba + kToolbarHeight),
                  child: Column(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 2 / 3,
                          child: _PortadaGrande(libro: libro, archivo: archivo),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: archivo == null
                            ? FilledButton.icon(
                                icon: const Icon(Icons.add_photo_alternate),
                                label: const Text('Añadir portada'),
                                onPressed: () =>
                                    _cambiarPortada(context, ref, libro),
                              )
                            : FilledButton.tonalIcon(
                                icon: const Icon(Icons.image_outlined),
                                label: const Text('Cambiar portada'),
                                onPressed: () =>
                                    _cambiarPortada(context, ref, libro),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PortadaGrande extends StatelessWidget {
  const _PortadaGrande({required this.libro, required this.archivo});

  final Libro libro;
  final File? archivo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sinPortada = DecoratedBox(
      decoration: BoxDecoration(color: tema.colorScheme.primaryContainer),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            libro.tituloVisible,
            textAlign: TextAlign.center,
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.titleLarge?.copyWith(
              color: tema.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
    final archivo = this.archivo;
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: archivo == null
          ? sinPortada
          : Image.file(
              archivo,
              fit: BoxFit.cover,
              semanticLabel: 'Portada',
              errorBuilder: (_, _, _) => sinPortada,
            ),
    );
  }
}

Future<void> _cambiarPortada(
  BuildContext context,
  WidgetRef ref,
  Libro libro,
) async {
  final buscador = ref.read(buscadorPortadasProvider);
  final opcion = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (hoja) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Elegir de la galería'),
            onTap: () => Navigator.of(hoja).pop('galeria'),
          ),
          ListTile(
            leading: const Icon(Icons.travel_explore),
            title: const Text('Buscar en línea'),
            subtitle: buscador == null ? const Text('Próximamente') : null,
            enabled: buscador != null,
            onTap: () => Navigator.of(hoja).pop('buscar'),
          ),
          if (libro.rutaPortadaPersonalizada != null)
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restaurar la original'),
              onTap: () => Navigator.of(hoja).pop('restaurar'),
            ),
        ],
      ),
    ),
  );
  if (opcion == null || !context.mounted) return;

  final repositorio = ref.read(bibliotecaRepositoryProvider);
  final mensajes = ScaffoldMessenger.of(context);
  final anterior = libro.rutaPortadaPersonalizada;
  Future<void> poner(String? ruta) =>
      repositorio.guardarPersonalizacion(libro.id, rutaPortada: Value(ruta));

  String? nueva;
  switch (opcion) {
    case 'galeria':
      final elegida = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        // El selector la devuelve ya girada según su EXIF.
        maxWidth: 2000,
        maxHeight: 3000,
        imageQuality: 95,
      );
      if (elegida == null || !context.mounted) return;
      final bytes = await elegida.readAsBytes();
      if (!context.mounted) return;
      final recorte = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => RecortePortadaScreen(imagen: bytes),
        ),
      );
      if (recorte == null) return;
      nueva = await ref
          .read(portadasPropiasProvider)
          .guardar(libro.id, recorte);
    case 'buscar':
      if (buscador == null) return;
      nueva = await buscador(context, libro);
      if (nueva == null) return;
    case 'restaurar':
      nueva = null;
  }

  await poner(nueva);
  avisarConDeshacer(
    mensajes,
    nueva == null ? 'Portada original restaurada' : 'Portada cambiada',
    () => poner(anterior),
  );
}

// ------------------------------------------------------- Título y autor

class _TituloAutor extends ConsumerWidget {
  const _TituloAutor({required this.libro});

  final Libro libro;

  bool get _personalizado =>
      libro.tituloPersonalizado != null || libro.autorPersonalizado != null;

  Future<void> _editar(BuildContext context, WidgetRef ref) async {
    final cambio = await showDialog<({String titulo, String autor})>(
      context: context,
      builder: (_) => _DialogoTituloAutor(
        titulo: libro.tituloVisible,
        autor: libro.autorVisible ?? '',
      ),
    );
    if (cambio == null || !context.mounted) return;
    // Lo mismo que el archivo no cuenta como personalizado.
    String? propio(String texto, String? original) {
      final limpio = texto.trim();
      return limpio.isEmpty || limpio == original ? null : limpio;
    }

    await _guardar(
      context,
      ref,
      titulo: propio(cambio.titulo, libro.titulo),
      autor: propio(cambio.autor, libro.autor),
      mensaje: 'Datos guardados',
    );
  }

  Future<void> _guardar(
    BuildContext context,
    WidgetRef ref, {
    required String? titulo,
    required String? autor,
    required String mensaje,
  }) async {
    final repositorio = ref.read(bibliotecaRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    final antes = (libro.tituloPersonalizado, libro.autorPersonalizado);
    if (antes == (titulo, autor)) return;
    await repositorio.guardarPersonalizacion(
      libro.id,
      titulo: Value(titulo),
      autor: Value(autor),
    );
    avisarConDeshacer(
      mensajes,
      mensaje,
      () => repositorio.guardarPersonalizacion(
        libro.id,
        titulo: Value(antes.$1),
        autor: Value(antes.$2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    libro.tituloVisible,
                    style: tema.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    libro.autorVisible ?? autorDesconocido,
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar título y autor',
              onPressed: () => _editar(context, ref),
            ),
          ],
        ),
        if (_personalizado)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.restore, size: 18),
              label: const Text('Restaurar original'),
              onPressed: () => _guardar(
                context,
                ref,
                titulo: null,
                autor: null,
                mensaje: 'Título y autor del archivo restaurados',
              ),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.travel_explore),
          label: const Text('Buscar datos en línea'),
          onPressed: () => _buscarEnLinea(context),
        ),
      ],
    );
  }

  Future<void> _buscarEnLinea(BuildContext context) async {
    final mensajes = ScaffoldMessenger.of(context);
    final resultado = await Navigator.of(context).push<ResultadoAplicar>(
      MaterialPageRoute(builder: (_) => BuscarDatosScreen(libro: libro)),
    );
    if (resultado == null) return;
    avisarConDeshacer(
      mensajes,
      resultado.portadaFallida
          ? 'Datos aplicados, pero la portada no se pudo descargar'
          : 'Datos aplicados',
      resultado.deshacer,
    );
  }
}

class _DialogoTituloAutor extends StatefulWidget {
  const _DialogoTituloAutor({required this.titulo, required this.autor});

  final String titulo;
  final String autor;

  @override
  State<_DialogoTituloAutor> createState() => _DialogoTituloAutorState();
}

class _DialogoTituloAutorState extends State<_DialogoTituloAutor> {
  late final _titulo = TextEditingController(text: widget.titulo);
  late final _autor = TextEditingController(text: widget.autor);

  @override
  void dispose() {
    _titulo.dispose();
    _autor.dispose();
    super.dispose();
  }

  void _aceptar() =>
      Navigator.of(context).pop((titulo: _titulo.text, autor: _autor.text));

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar datos'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titulo,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _autor,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Autor',
              helperText: 'Se guarda en la app; el archivo no cambia.',
            ),
            onSubmitted: (_) => _aceptar(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _aceptar, child: const Text('Guardar')),
      ],
    );
  }
}

// ---------------------------------------------------- Estado y favorito

class _EstadoYFavorito extends ConsumerWidget {
  const _EstadoYFavorito({required this.libro});

  final Libro libro;

  Future<void> _cambiar(
    BuildContext context,
    WidgetRef ref,
    EstadoLectura? nuevo,
  ) async {
    final servicio = ref.read(servicioEstadoLecturaProvider);
    final mensajes = ScaffoldMessenger.of(context);
    final antes = await servicio.instantanea(libro.id);
    if (!context.mounted) return;
    final hecho = await cambiarEstadoLibro(context, ref, libro, nuevo);
    if (!hecho) return;
    avisarConDeshacer(
      mensajes,
      nuevo == null ? 'Sin estado' : 'Marcado como «${nuevo.etiqueta}»',
      () => servicio.restaurar(antes),
    );
  }

  Future<void> _alternarFavorito(BuildContext context, WidgetRef ref) async {
    final repositorio = ref.read(bibliotecaRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    final ahora = !libro.favorito;
    await repositorio.cambiarFavorito(libro.id, ahora);
    avisarConDeshacer(
      mensajes,
      ahora ? 'Añadido a favoritos' : 'Quitado de favoritos',
      () => repositorio.cambiarFavorito(libro.id, !ahora),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = libro.estado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TituloSeccion('Estado'),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<EstadoLectura>(
            segments: [
              for (final opcion in EstadoLectura.values)
                ButtonSegment(value: opcion, label: Text(opcion.etiqueta)),
            ],
            selected: {?estado},
            // Desmarcar el elegido deja el libro sin estado.
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            onSelectionChanged: (elegidos) =>
                _cambiar(context, ref, elegidos.firstOrNull),
          ),
        ),
        const SizedBox(height: 8),
        FilterChip(
          avatar: Icon(libro.favorito ? Icons.star : Icons.star_border),
          showCheckmark: false,
          label: const Text('Favorito'),
          selected: libro.favorito,
          onSelected: (_) => _alternarFavorito(context, ref),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- Puntaje

class _Puntaje extends ConsumerWidget {
  const _Puntaje({required this.libro});

  final Libro libro;

  Future<void> _guardar(
    BuildContext context,
    WidgetRef ref,
    double? puntaje,
  ) async {
    final servicio = ref.read(servicioEstadoLecturaProvider);
    final mensajes = ScaffoldMessenger.of(context);
    final antes = libro.puntaje;
    await servicio.guardarPuntaje(libro.id, puntaje);
    avisarConDeshacer(
      mensajes,
      puntaje == null ? 'Puntaje borrado' : 'Puntaje: ${textoPuntaje(puntaje)}',
      () => servicio.guardarPuntaje(libro.id, antes),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodos = ref.watch(periodosProvider(libro.id)).value ?? const [];
    // Solo se puntúa lo que se ha terminado al menos una vez.
    final terminado =
        libro.estado == EstadoLectura.terminado ||
        periodos.any((p) => p.fin != null);
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TituloSeccion('Puntaje'),
        SelectorPuntaje(
          valor: libro.puntaje,
          habilitado: terminado,
          alCambiar: (valor) => _guardar(context, ref, valor),
        ),
        if (!terminado)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Podrás puntuarlo cuando lo termines.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else if (libro.puntaje != null)
          TextButton.icon(
            icon: const Icon(Icons.clear, size: 18),
            label: const Text('Borrar puntaje'),
            onPressed: () => _guardar(context, ref, null),
          ),
      ],
    );
  }
}

// ------------------------------------------------- Tiempo y progreso

class _TiempoYProgreso extends ConsumerWidget {
  const _TiempoYProgreso({required this.libro});

  final Libro libro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final segundos = ref.watch(segundosDeLibroProvider(libro.id)).value ?? 0;
    final progreso = ref.watch(
      progresosProvider.select((p) => p.value?[libro.id] ?? 0),
    );
    return Row(
      children: [
        Expanded(
          child: _Dato(
            icono: Icons.schedule,
            titulo: 'Tiempo de lectura',
            valor: segundos == 0 ? '0 min' : formatearDuracion(segundos),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Dato(
            icono: Icons.donut_large,
            titulo: 'Progreso',
            valor: '${(progreso * 100).round()} %',
          ),
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.titulo, required this.valor});

  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: tema.colorScheme.primary),
            const SizedBox(height: 8),
            Text(valor, style: tema.textTheme.titleLarge),
            Text(
              titulo,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
