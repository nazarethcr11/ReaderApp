// Fuentes públicas de datos de libros. Goodreads no tiene API pública y no
// se usa.
import '../../../../core/red/cliente_web.dart';
import '../../domain/candidatos.dart';

const _maximoResultados = 8;

/// Open Library (openlibrary.org): fuente principal. Sin clave.
class OpenLibrary {
  OpenLibrary(this._cliente);

  final ClienteWeb _cliente;

  static const _campos =
      'key,title,author_name,first_publish_year,cover_i,'
      'number_of_pages_median,isbn,subject';

  /// Por ISBN si se da; si no, por título (y autor). Lanza [FalloRed].
  Future<List<CandidatoLibro>> buscar({
    String? isbn,
    String? titulo,
    String? autor,
  }) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      if (isbn != null) 'isbn': isbn else 'title': titulo ?? '',
      if (isbn == null && autor != null && autor.isNotEmpty) 'author': autor,
      'fields': _campos,
      'limit': '$_maximoResultados',
    });
    return candidatosDesdeBusqueda(await _cliente.json(uri));
  }

  /// Temas de una obra (`/works/OL…W`), más completos que los de la
  /// búsqueda. Lanza [FalloRed].
  Future<List<String>> temasDeObra(String claveObra) async {
    final uri = Uri.https('openlibrary.org', '$claveObra.json');
    return temasDesdeObra(await _cliente.json(uri));
  }

  static List<CandidatoLibro> candidatosDesdeBusqueda(Object? json) {
    if (json is! Map) return const [];
    final documentos = json['docs'];
    if (documentos is! List) return const [];
    return [
      for (final d in documentos.whereType<Map>())
        if (_texto(d['title']) case final titulo?)
          CandidatoLibro(
            fuente: FuenteDatos.openLibrary,
            titulo: titulo,
            autor: _textos(d['author_name']).firstOrNull,
            anio: _entero(d['first_publish_year']),
            paginas: _entero(d['number_of_pages_median']),
            urlPortada: _portada(d['cover_i'], 'L'),
            urlMiniatura: _portada(d['cover_i'], 'M'),
            temas: _textos(d['subject']),
            claveObra: _texto(d['key']),
            isbns: [for (final i in _textos(d['isbn'])) ?normalizarIsbn(i)],
          ),
    ];
  }

  static List<String> temasDesdeObra(Object? json) {
    if (json is! Map) return const [];
    return _textos(json['subjects']);
  }

  static String? _portada(Object? id, String tamano) => id is int && id > 0
      ? 'https://covers.openlibrary.org/b/id/$id-$tamano.jpg'
      : null;
}

/// Google Books (googleapis.com/books): respaldo. Funciona sin clave (con
/// un límite compartido); con una clave propia el límite es mayor.
class GoogleBooks {
  GoogleBooks(this._cliente, {required this.obtenerClave});

  final ClienteWeb _cliente;

  /// Clave de API opcional (Ajustes); null para ir sin clave.
  final Future<String?> Function() obtenerClave;

  /// Por ISBN si se da; si no, por título (y autor). Lanza [FalloRed].
  Future<List<CandidatoLibro>> buscar({
    String? isbn,
    String? titulo,
    String? autor,
  }) async {
    final consulta = isbn != null
        ? 'isbn:$isbn'
        : [
            'intitle:${titulo ?? ''}',
            if (autor != null && autor.isNotEmpty) 'inauthor:$autor',
          ].join(' ');
    final clave = await obtenerClave();
    final uri = Uri.https('www.googleapis.com', '/books/v1/volumes', {
      'q': consulta,
      'maxResults': '$_maximoResultados',
      'printType': 'books',
      'key': ?clave,
    });
    return candidatosDesdeRespuesta(await _cliente.json(uri));
  }

  static List<CandidatoLibro> candidatosDesdeRespuesta(Object? json) {
    if (json is! Map) return const [];
    final elementos = json['items'];
    if (elementos is! List) return const [];
    return [
      for (final e in elementos.whereType<Map>())
        if (e['volumeInfo'] case final Map info)
          if (_texto(info['title']) case final titulo?)
            CandidatoLibro(
              fuente: FuenteDatos.googleBooks,
              titulo: [titulo, ?_texto(info['subtitle'])].join(': '),
              autor: _textos(info['authors']).firstOrNull,
              anio: _anio(_texto(info['publishedDate'])),
              paginas: _entero(info['pageCount']),
              urlPortada: _imagen(info['imageLinks']),
              urlMiniatura: _imagen(info['imageLinks']),
              temas: _textos(info['categories']),
              isbns: [
                for (final id in (info['industryIdentifiers'] as List?) ?? [])
                  if (id case {'identifier': final String valor})
                    ?normalizarIsbn(valor),
              ],
            ),
    ];
  }

  /// Google da las imágenes por http y con el borde "doblado"; se piden por
  /// https y planas.
  static String? _imagen(Object? enlaces) {
    if (enlaces is! Map) return null;
    final url =
        _texto(enlaces['thumbnail']) ?? _texto(enlaces['smallThumbnail']);
    return url
        ?.replaceFirst(RegExp('^http:'), 'https:')
        .replaceAll('&edge=curl', '');
  }

  static int? _anio(String? fecha) =>
      fecha == null ? null : int.tryParse(fecha.split('-').first);
}

String? _texto(Object? valor) {
  if (valor is! String) return null;
  final limpio = valor.trim();
  return limpio.isEmpty ? null : limpio;
}

List<String> _textos(Object? valor) => [
  if (valor is List)
    for (final v in valor) ?_texto(v),
];

int? _entero(Object? valor) => valor is int && valor > 0 ? valor : null;
