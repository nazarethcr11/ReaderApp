import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/router/rutas.dart';
import '../../../../core/utils/formato.dart';
import '../../data/biblioteca_repository.dart';
import '../filtro_biblioteca.dart';
import 'acciones_libro.dart';
import 'portada_libro.dart';

/// Libros en cuadrícula de portadas o en lista. Tocar abre el lector y la
/// pulsación larga muestra las acciones del libro.
class ListaLibros extends ConsumerWidget {
  const ListaLibros({
    super.key,
    required this.libros,
    this.vista = VistaBiblioteca.lista,
    this.duplicados = const {},
    this.pie,
  });

  final List<Libro> libros;
  final VistaBiblioteca vista;

  /// Hashes parciales repetidos, para marcar las copias.
  final Set<String> duplicados;

  /// Información extra bajo el autor de cada libro (por ejemplo, el
  /// puntaje en Terminados). Null o un resultado null: nada.
  final Widget? Function(Libro libro)? pie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void abrir(Libro libro) => context.push(Rutas.lector(libro.id));
    void acciones(Libro libro) => mostrarAccionesLibro(context, ref, libro);
    bool esDuplicado(Libro libro) => duplicados.contains(libro.hashParcial);

    // AlwaysScrollable: el gesto de "tirar para reescanear" debe funcionar
    // aunque los libros no llenen la pantalla.
    const fisica = AlwaysScrollableScrollPhysics();

    if (vista == VistaBiblioteca.cuadricula) {
      return GridView.builder(
        physics: fisica,
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 130,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.47,
        ),
        itemCount: libros.length,
        itemBuilder: (context, i) => _TarjetaLibro(
          libro: libros[i],
          duplicado: esDuplicado(libros[i]),
          pie: pie?.call(libros[i]),
          alTocar: () => abrir(libros[i]),
          alMantener: () => acciones(libros[i]),
        ),
      );
    }
    return ListView.builder(
      physics: fisica,
      itemCount: libros.length,
      itemBuilder: (context, i) => _FilaLibro(
        libro: libros[i],
        duplicado: esDuplicado(libros[i]),
        pie: pie?.call(libros[i]),
        alTocar: () => abrir(libros[i]),
        alMantener: () => acciones(libros[i]),
      ),
    );
  }
}

class _TarjetaLibro extends StatelessWidget {
  const _TarjetaLibro({
    required this.libro,
    required this.duplicado,
    required this.alTocar,
    required this.alMantener,
    this.pie,
  });

  final Libro libro;
  final bool duplicado;
  final Widget? pie;
  final VoidCallback alTocar;
  final VoidCallback alMantener;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: alTocar,
      onLongPress: alMantener,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              PortadaLibro(libro: libro),
              if (libro.favorito)
                const Positioned(
                  top: 4,
                  right: 4,
                  child: _Insignia(icono: Icons.star, descripcion: 'Favorito'),
                ),
              if (duplicado)
                const Positioned(
                  top: 4,
                  left: 4,
                  child: _Insignia(
                    icono: Icons.copy_all,
                    descripcion: 'Duplicado',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              libro.tituloVisible,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.labelLarge,
            ),
          ),
          Text(
            libro.autorVisible ?? libro.formato.etiqueta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          ?pie,
        ],
      ),
    );
  }
}

class _Insignia extends StatelessWidget {
  const _Insignia({required this.icono, required this.descripcion});

  final IconData icono;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colores.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icono,
        size: 16,
        color: colores.primary,
        semanticLabel: descripcion,
      ),
    );
  }
}

class _FilaLibro extends ConsumerWidget {
  const _FilaLibro({
    required this.libro,
    required this.duplicado,
    required this.alTocar,
    required this.alMantener,
    this.pie,
  });

  final Libro libro;
  final bool duplicado;
  final Widget? pie;
  final VoidCallback alTocar;
  final VoidCallback alMantener;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final gris = tema.colorScheme.onSurfaceVariant;
    // Solo esta fila se redibuja cuando cambia el avance de su libro.
    final progreso = ref.watch(
      progresosProvider.select((p) => p.value?[libro.id] ?? 0),
    );
    final detalle = [
      libro.formato.etiqueta,
      formatearTamano(libro.tamano),
      if (progreso > 0) '${(progreso * 100).round()} % leído',
      if (duplicado) 'Duplicado',
    ].join(' · ');

    return InkWell(
      onTap: alTocar,
      onLongPress: alMantener,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            SizedBox(width: 48, child: PortadaLibro(libro: libro)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    libro.tituloVisible,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    libro.autorVisible ?? autorDesconocido,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall?.copyWith(color: gris),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detalle,
                    style: tema.textTheme.labelSmall?.copyWith(color: gris),
                  ),
                  if (pie case final pie?) ...[const SizedBox(height: 4), pie],
                ],
              ),
            ),
            if (libro.favorito)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.star,
                  size: 20,
                  color: tema.colorScheme.primary,
                  semanticLabel: 'Favorito',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
