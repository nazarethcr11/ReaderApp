/// Formatos de libro que MiLector quiere abrir.
///
/// El nombre de cada valor coincide con la extensión del archivo. Si se añade
/// un formato hay que añadir también sus intent-filters en `AndroidManifest.xml`.
enum FormatoLibro {
  epub,
  pdf,
  doc,
  docx,
  txt,
  mobi,
  azw3,
  fb2,
  chm,
  odt,
  cbz,
  cbr;

  /// Extensión del archivo, sin punto y en minúsculas.
  String get extension => name;

  /// Texto para mostrar al usuario.
  String get etiqueta => name.toUpperCase();

  /// Detecta el formato por la extensión del nombre de archivo.
  /// Devuelve null si no tiene extensión o no es un formato admitido.
  static FormatoLibro? desdeNombre(String nombre) {
    final punto = nombre.lastIndexOf('.');
    if (punto < 0 || punto == nombre.length - 1) return null;
    final extension = nombre.substring(punto + 1).toLowerCase();
    for (final formato in values) {
      if (formato.extension == extension) return formato;
    }
    return null;
  }
}
