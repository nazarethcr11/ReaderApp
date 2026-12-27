// Libros encontrados en fuentes públicas y cómo se buscan. Dart puro.
import '../../../core/database/app_database.dart';
import '../../../core/utils/formato.dart';

/// De dónde vienen los datos.
enum FuenteDatos {
  openLibrary('Open Library', OrigenCategoria.openlibrary),
  googleBooks('Google Books', OrigenCategoria.googlebooks);

  const FuenteDatos(this.nombre, this.origen);

  final String nombre;

  /// Con qué origen se crean las categorías que se sacan de aquí.
  final OrigenCategoria origen;
}

/// Un posible resultado de la búsqueda de un libro.
class CandidatoLibro {
  const CandidatoLibro({
    required this.fuente,
    required this.titulo,
    this.autor,
    this.anio,
    this.paginas,
    this.urlPortada,
    this.urlMiniatura,
    this.temas = const [],
    this.claveObra,
    this.idVolumen,
    this.isbns = const [],
  });

  /// Id del volumen en Google Books, para pedir su ficha completa.
  final String? idVolumen;

  final FuenteDatos fuente;
  final String titulo;
  final String? autor;

  /// Año de (primera) publicación.
  final int? anio;
  final int? paginas;

  /// Portada en el tamaño más grande disponible.
  final String? urlPortada;

  /// Portada pequeña, para la lista de resultados.
  final String? urlMiniatura;

  /// Temas o categorías tal como los da la fuente (en inglés casi siempre).
  final List<String> temas;

  /// Clave de la obra en Open Library (`/works/OL…W`), para pedir más temas.
  final String? claveObra;

  /// ISBN normalizados de sus ediciones.
  final List<String> isbns;
}

/// Qué se busca: por ISBN si se conoce y, si no, por título y autor.
class ConsultaLibro {
  const ConsultaLibro({this.isbn, required this.titulo, this.autor});

  final String? isbn;
  final String titulo;
  final String? autor;
}

/// [texto] como ISBN-10 o ISBN-13 sin guiones ni espacios, o null si no lo
/// es (también si el dígito de control no cuadra).
String? normalizarIsbn(String texto) {
  final limpio = texto.toUpperCase().replaceAll(RegExp(r'[^0-9X]'), '');
  if (limpio.length == 13 && RegExp(r'^\d{13}$').hasMatch(limpio)) {
    var suma = 0;
    for (var i = 0; i < 12; i++) {
      suma += int.parse(limpio[i]) * (i.isEven ? 1 : 3);
    }
    return (10 - suma % 10) % 10 == int.parse(limpio[12]) ? limpio : null;
  }
  if (limpio.length == 10 && RegExp(r'^\d{9}[\dX]$').hasMatch(limpio)) {
    var suma = 0;
    for (var i = 0; i < 10; i++) {
      final valor = limpio[i] == 'X' ? 10 : int.parse(limpio[i]);
      suma += valor * (10 - i);
    }
    return suma % 11 == 0 ? limpio : null;
  }
  return null;
}

/// Primer ISBN válido dentro de un texto libre ("ISBN 978-84-…",
/// "urn:isbn:…").
String? buscarIsbn(String texto) {
  final candidatos = RegExp(r'(?:97[89][\s-]?)?(?:\d[\s-]?){9}[\dXx]')
      .allMatches(texto);
  for (final candidato in candidatos) {
    final isbn = normalizarIsbn(candidato.group(0)!);
    if (isbn != null) return isbn;
  }
  return null;
}

/// Última palabra de [autor] (normalmente el apellido), en minúsculas y sin
/// acentos; vacío si no tiene ninguna de más de una letra.
String apellidoDe(String autor) =>
    normalizarBusqueda(autor)
        .split(RegExp(r'[\s,.]+'))
        .lastWhere((p) => p.length > 1, orElse: () => '');

/// Título comparable: sin subtítulo, sin acentos ni signos.
String _claveTitulo(String titulo) =>
    normalizarBusqueda(titulo.split(RegExp(r'[:(\[]')).first)
        .replaceAll(RegExp(r'[^a-z0-9ñ]+'), ' ')
        .trim();

/// El candidato que casi seguro es el libro buscado, para completar datos
/// sin preguntar; null si ninguno lo es con certeza. Con ISBN vale el que lo
/// contenga; sin él, el título tiene que coincidir (sin subtítulo) y, si se
/// conoce el autor, su apellido también.
CandidatoLibro? elegirCandidato(
  ConsultaLibro consulta,
  List<CandidatoLibro> candidatos,
) {
  final isbn = consulta.isbn;
  if (isbn != null) {
    for (final c in candidatos) {
      if (c.isbns.contains(isbn)) return c;
    }
  }
  for (final c in candidatos) {
    if (esElMismoLibro(consulta.titulo, consulta.autor, c)) return c;
  }
  return null;
}

/// Si [c] es (otra edición de) el libro de [titulo] y [autor]: mismo título
/// sin subtítulo y, si se conoce el autor, su apellido también.
bool esElMismoLibro(String titulo, String? autor, CandidatoLibro c) {
  final clave = _claveTitulo(titulo);
  final suyo = _claveTitulo(c.titulo);
  if (clave.isEmpty || suyo.isEmpty) return false;
  final mismoTitulo =
      suyo == clave || suyo.startsWith('$clave ') || clave.startsWith('$suyo ');
  if (!mismoTitulo) return false;
  final apellido = autor == null ? '' : apellidoDe(autor);
  if (apellido.isNotEmpty && c.autor != null) {
    return normalizarBusqueda(c.autor!).contains(apellido);
  }
  return true;
}
