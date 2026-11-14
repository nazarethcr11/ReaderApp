import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/formats/formato_libro.dart';

/// Icono que representa a cada formato cuando no hay portada.
IconData iconoDeFormato(FormatoLibro formato) {
  return switch (formato) {
    FormatoLibro.epub || FormatoLibro.fb2 => Icons.menu_book_outlined,
    FormatoLibro.mobi || FormatoLibro.azw3 => Icons.book_outlined,
    FormatoLibro.pdf => Icons.picture_as_pdf_outlined,
    FormatoLibro.doc ||
    FormatoLibro.docx ||
    FormatoLibro.odt => Icons.description_outlined,
    FormatoLibro.txt => Icons.notes,
    FormatoLibro.chm => Icons.help_outline,
    FormatoLibro.cbz || FormatoLibro.cbr => Icons.photo_library_outlined,
  };
}

/// Portada del libro en proporción 2:3. Si no tiene miniatura muestra el
/// icono y el nombre de su formato.
class PortadaLibro extends StatelessWidget {
  const PortadaLibro({super.key, required this.libro});

  final Libro libro;

  @override
  Widget build(BuildContext context) {
    final rutaPortada = libro.portadaVisible;
    final marcador = _MarcadorFormato(formato: libro.formato);
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: rutaPortada == null
            ? marcador
            : Image.file(
                File(rutaPortada),
                fit: BoxFit.cover,
                cacheWidth: 300,
                errorBuilder: (_, _, _) => marcador,
              ),
      ),
    );
  }
}

class _MarcadorFormato extends StatelessWidget {
  const _MarcadorFormato({required this.formato});

  final FormatoLibro formato;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    // Un color por familia de formato para distinguirlos de un vistazo.
    final (fondo, texto) = switch (formato) {
      FormatoLibro.pdf => (colores.errorContainer, colores.onErrorContainer),
      FormatoLibro.cbz || FormatoLibro.cbr => (
        colores.tertiaryContainer,
        colores.onTertiaryContainer,
      ),
      FormatoLibro.doc ||
      FormatoLibro.docx ||
      FormatoLibro.odt ||
      FormatoLibro.txt => (
        colores.secondaryContainer,
        colores.onSecondaryContainer,
      ),
      _ => (colores.primaryContainer, colores.onPrimaryContainer),
    };
    return ColoredBox(
      color: fondo,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(iconoDeFormato(formato), color: texto, size: 28),
                const SizedBox(height: 4),
                Text(
                  formato.etiqueta,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: texto,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
