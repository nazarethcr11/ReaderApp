import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/formato.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../../../core/widgets/estrellas_puntaje.dart';
import '../data/biblioteca_repository.dart';
import '../domain/colecciones_sistema.dart';
import 'widgets/portada_libro.dart';
import 'widgets/vistas_libros.dart';

/// Icono de cada colección del sistema.
IconData iconoColeccionSistema(ColeccionSistema coleccion) {
  return switch (coleccion) {
    ColeccionSistema.leyendo => Icons.auto_stories_outlined,
    ColeccionSistema.porLeer => Icons.bookmark_border,
    ColeccionSistema.terminados => Icons.task_alt,
    ColeccionSistema.favoritos => Icons.star_border,
  };
}

/// Libros de una colección: una creada por el usuario ([coleccionId]) o una
/// del sistema ([sistema]).
class ColeccionScreen extends ConsumerWidget {
  const ColeccionScreen({super.key, required int this.coleccionId})
    : sistema = null;

  const ColeccionScreen.sistema({
    super.key,
    required ColeccionSistema this.sistema,
  }) : coleccionId = null;

  /// Para el router: la colección del sistema cuyo valor se llama [tipo]
  /// (`leyendo`, `porLeer`…). Un tipo desconocido muestra una colección
  /// vacía.
  factory ColeccionScreen.sistemaPorNombre(String tipo) {
    final sistema = ColeccionSistema.values.asNameMap()[tipo];
    return sistema != null
        ? ColeccionScreen.sistema(sistema: sistema)
        : const ColeccionScreen(coleccionId: -1);
  }

  final int? coleccionId;
  final ColeccionSistema? sistema;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sistema = this.sistema;
    return sistema != null
        ? _ColeccionDelSistema(coleccion: sistema)
        : _ColeccionPropia(coleccionId: coleccionId!);
  }
}

class _ColeccionPropia extends ConsumerWidget {
  const _ColeccionPropia({required this.coleccionId});

  final int coleccionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coleccion = ref.watch(coleccionProvider(coleccionId)).value;
    final libros =
        ref.watch(librosDeColeccionProvider(coleccionId)).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(coleccion?.nombre ?? 'Colección')),
      body: libros.isEmpty
          ? const EstadoVacio(
              icono: Icons.collections_bookmark_outlined,
              titulo: 'Colección vacía',
              mensaje:
                  'Mantén pulsado un libro de la biblioteca y elige '
                  '«Mover a colección» para añadirlo aquí.',
            )
          : ListaLibros(libros: libros),
    );
  }
}

class _ColeccionDelSistema extends ConsumerWidget {
  const _ColeccionDelSistema({required this.coleccion});

  final ColeccionSistema coleccion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(librosDeSistemaProvider(coleccion)).value;
    final terminadoEn = {
      for (final d in datos ?? const <LibroDeColeccion>[])
        d.libro.id: ?d.terminadoEn,
    };

    return Scaffold(
      appBar: AppBar(title: Text(coleccion.nombre)),
      body: switch (datos) {
        null => const Center(child: CircularProgressIndicator()),
        [] => EstadoVacio(
          icono: iconoColeccionSistema(coleccion),
          titulo: 'Nada en «${coleccion.nombre}»',
          mensaje: switch (coleccion) {
            ColeccionSistema.leyendo =>
              'Los libros que empieces a leer aparecerán aquí.',
            ColeccionSistema.porLeer =>
              'Marca un libro como «Por leer» desde la biblioteca '
                  '(mantenlo pulsado y elige «Marcar como…»).',
            ColeccionSistema.terminados =>
              'Cuando termines un libro aparecerá aquí con su puntaje.',
            ColeccionSistema.favoritos =>
              'Mantén pulsado un libro y elige «Marcar como favorito».',
          },
        ),
        final datos => ListaLibros(
          libros: [for (final d in datos) d.libro],
          pie: coleccion == ColeccionSistema.terminados
              ? (libro) => _PieTerminado(
                  puntaje: libro.puntaje,
                  terminadoEn: terminadoEn[libro.id],
                )
              : null,
        ),
      },
    );
  }
}

/// Puntaje y fecha de fin de un libro terminado.
class _PieTerminado extends StatelessWidget {
  const _PieTerminado({required this.puntaje, required this.terminadoEn});

  final double? puntaje;
  final DateTime? terminadoEn;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = tema.textTheme.labelSmall?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final puntaje = this.puntaje, terminadoEn = this.terminadoEn;
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (puntaje != null)
          EstrellasPuntaje(puntaje: puntaje, tamano: 14)
        else
          Text('Sin puntaje', style: estilo),
        if (terminadoEn != null)
          Text('Terminado el ${formatearDia(terminadoEn)}', style: estilo),
      ],
    );
  }
}

/// Fila de la lista de colecciones con la portada del libro más reciente (o
/// el icono si está vacía), el nombre y el número de libros.
class FilaColeccion extends StatelessWidget {
  const FilaColeccion({
    super.key,
    required this.nombre,
    required this.total,
    required this.icono,
    required this.alTocar,
    this.portada,
    this.accion,
  });

  final String nombre;
  final int total;
  final IconData icono;
  final VoidCallback alTocar;

  /// Libro cuya portada se muestra; null: el icono.
  final Libro? portada;

  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final portada = this.portada;
    return InkWell(
      onTap: alTocar,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: portada != null
                  ? PortadaLibro(libro: portada)
                  : AspectRatio(
                      aspectRatio: 2 / 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tema.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          icono,
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleMedium,
                  ),
                  Text(
                    total == 1 ? '1 libro' : '$total libros',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ?accion,
          ],
        ),
      ),
    );
  }
}
