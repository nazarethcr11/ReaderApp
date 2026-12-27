// Fuentes públicas de datos de libros. Goodreads no tiene API pública y no
// se usa.
import '../../../../core/red/cliente_web.dart';
import '../../../../core/utils/formato.dart';
import '../../domain/candidatos.dart';

const _maximoResultados = 8;

/// Open Library (openlibrary.org): fuente principal. Sin clave.
class OpenLibrary {
  OpenLibrary(this._cliente);

  final ClienteWeb _cliente;

  /// Datos de la obra y de la edición que mejor encaja con la búsqueda
  /// (`editions.*`): así un libro traducido trae su título, portada e ISBN.
  static const _campos =
      'key,title,author_name,first_publish_year,cover_i,'
      'number_of_pages_median,isbn,subject,'
      'editions,editions.title,editions.cover_i,editions.isbn,'
      'editions.number_of_pages';

  /// Por ISBN si se da; si no, por título (y autor). Lanza [FalloRed].
  ///
  /// `title=` solo mira el título de la obra (casi siempre el original en
  /// inglés), así que un título traducido no da nada; en ese caso se repite
  /// con `q=`, que también busca en los títulos de las ediciones.
  Future<List<CandidatoLibro>> buscar({
    String? isbn,
    String? titulo,
    String? autor,
  }) async {
    if (isbn != null) return _buscar({'isbn': isbn});
    final conAutor = {
      if (autor != null && autor.trim().isNotEmpty) 'author': autor.trim(),
    };
    final porTitulo = await _buscar({'title': titulo ?? '', ...conAutor});
    if (porTitulo.isNotEmpty) return porTitulo;
    final libre = textoLibre(titulo ?? '');
    if (libre.isEmpty) return const [];
    return _buscar({'q': libre, ...conAutor});
  }

  Future<List<CandidatoLibro>> _buscar(Map<String, String> parametros) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      ...parametros,
      'fields': _campos,
      'limit': '$_maximoResultados',
    });
    return candidatosDesdeBusqueda(await _cliente.json(uri));
  }

  /// [texto] sin los signos que la sintaxis de búsqueda de Open Library
  /// (Solr) interpretaría, como `:` o las comillas.
  static String textoLibre(String texto) => texto
      .replaceAll(RegExp(r'[:"+\-!(){}\[\]^~*?\\/&|]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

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
        if (_texto(d['title']) case final tituloObra?)
          _candidato(d, tituloObra, _edicion(d)),
    ];
  }

  /// La edición que Open Library considera más parecida a la búsqueda (la
  /// traducida, si se buscó por su título), o un mapa vacío.
  static Map<Object?, Object?> _edicion(Map<Object?, Object?> documento) {
    if (documento['editions'] case {'docs': [final Map edicion, ...]}) {
      return edicion;
    }
    return const {};
  }

  static CandidatoLibro _candidato(
    Map<Object?, Object?> d,
    String tituloObra,
    Map<Object?, Object?> edicion,
  ) {
    final portada = _portada(edicion['cover_i'], 'L') != null
        ? edicion['cover_i']
        : d['cover_i'];
    return CandidatoLibro(
      fuente: FuenteDatos.openLibrary,
      titulo: _texto(edicion['title']) ?? tituloObra,
      autor: _textos(d['author_name']).firstOrNull,
      anio: _entero(d['first_publish_year']),
      paginas:
          _entero(edicion['number_of_pages']) ??
          _entero(d['number_of_pages_median']),
      urlPortada: _portada(portada, 'L'),
      urlMiniatura: _portada(portada, 'M'),
      temas: _textos(d['subject']),
      claveObra: _texto(d['key']),
      // Primero los de la edición, que son los que más probablemente tiene
      // el archivo.
      isbns: {
        for (final i in [..._textos(edicion['isbn']), ..._textos(d['isbn'])])
          ?normalizarIsbn(i),
      }.toList(),
    );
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

  /// Todas las categorías de un volumen. La búsqueda solo da una, resumida
  /// ("Young Adult Fiction"); la ficha da la lista completa ("Young Adult
  /// Fiction / Romance / LGBTQ", …). Lanza [FalloRed].
  Future<List<String>> categoriasDeVolumen(String id) async {
    final clave = await obtenerClave();
    final uri = Uri.https('www.googleapis.com', '/books/v1/volumes/$id', {
      'key': ?clave,
    });
    return categoriasDesdeVolumen(await _cliente.json(uri));
  }

  static List<String> categoriasDesdeVolumen(Object? json) => [
    if (json case {'volumeInfo': {'categories': final List categorias}})
      for (final c in categorias) ?_texto(c),
  ];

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
              idVolumen: _texto(e['id']),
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

/// Wikidata (wikidata.org, datos CC0, sin clave): solo para los géneros
/// (propiedad P136), que suele tener donde Open Library no dice nada (por
/// ejemplo, "historical fiction").
class Wikidata {
  Wikidata(
    this._cliente, {
    this.esperaReintento = const Duration(milliseconds: 1500),
  });

  final ClienteWeb _cliente;

  /// La búsqueda de Wikidata a veces responde "too busy": se reintenta una
  /// vez tras esta espera.
  final Duration esperaReintento;

  static const _maximoEntidades = 5;

  /// Nombres de los géneros de la obra, en inglés y en español (como
  /// "temas", para [generosDesdeTemas]); vacío si no se identifica.
  ///
  /// Primero por el enlace con la obra de Open Library (P648), que es
  /// exacto. Si no, por texto (título y apellido) entre las obras con autor
  /// (P50) y género, y se exige que el autor coincida. Lanza [FalloRed].
  Future<List<String>> generos({
    String? claveObra,
    required String titulo,
    String? autor,
  }) async {
    final obra = claveObra?.split('/').last;
    var ids = obra != null && RegExp(r'^OL\d+W$').hasMatch(obra)
        ? await _buscar('haswbstatement:P648=$obra')
        : const <String>[];
    final porEnlace = ids.isNotEmpty;
    final apellido = autor == null ? '' : apellidoDe(autor);
    if (!porEnlace) {
      final texto = OpenLibrary.textoLibre('$titulo $apellido');
      if (texto.isEmpty) return const [];
      ids = await _buscar('$texto haswbstatement:P50 haswbstatement:P136');
    }
    if (ids.isEmpty) return const [];

    final entidades = obrasDesdeEntidades(
      await _entidades(ids, {'props': 'claims'}),
    );
    if (entidades.isEmpty) return const [];
    final etiquetas = etiquetasDesdeEntidades(
      await _entidades(
        {
          for (final e in entidades) ...[...e.autores, ...e.generos],
        }.take(50),
        {'props': 'labels', 'languages': 'en|es'},
      ),
    );
    for (final entidad in entidades) {
      if (entidad.generos.isEmpty) continue;
      if (!porEnlace && apellido.isNotEmpty) {
        final coincide = entidad.autores.any(
          (a) => (etiquetas[a] ?? const []).any(
            (nombre) => normalizarBusqueda(nombre).contains(apellido),
          ),
        );
        if (!coincide) continue;
      }
      return [for (final g in entidad.generos) ...?etiquetas[g]];
    }
    return const [];
  }

  Future<List<String>> _buscar(String consulta) async {
    final uri = Uri.https('www.wikidata.org', '/w/api.php', {
      'action': 'query',
      'list': 'search',
      'srsearch': consulta,
      'srlimit': '$_maximoEntidades',
      'format': 'json',
    });
    try {
      return idsDesdeBusqueda(await _cliente.json(uri));
    } on FalloRed {
      await Future<void>.delayed(esperaReintento);
      return idsDesdeBusqueda(await _cliente.json(uri));
    }
  }

  Future<Object?> _entidades(
    Iterable<String> ids,
    Map<String, String> parametros,
  ) => _cliente.json(
    Uri.https('www.wikidata.org', '/w/api.php', {
      'action': 'wbgetentities',
      'ids': ids.join('|'),
      ...parametros,
      'format': 'json',
    }),
  );

  static List<String> idsDesdeBusqueda(Object? json) => [
    if (json case {'query': {'search': final List resultados}})
      for (final r in resultados)
        if (r case {'title': final String id}
            when RegExp(r'^Q\d+$').hasMatch(id))
          id,
  ];

  /// Autores (P50) y géneros (P136) de cada entidad, en el orden de la
  /// respuesta.
  static List<({List<String> autores, List<String> generos})>
  obrasDesdeEntidades(Object? json) {
    List<String> valores(Map<Object?, Object?> reclamos, String propiedad) => [
      if (reclamos[propiedad] case final List lista)
        for (final r in lista)
          if (r case {
            'mainsnak': {'datavalue': {'value': {'id': final String id}}},
          })
            id,
    ];
    return [
      if (json case {'entities': final Map entidades})
        for (final e in entidades.values)
          if (e case {'claims': final Map reclamos})
            (
              autores: valores(reclamos, 'P50'),
              generos: valores(reclamos, 'P136'),
            ),
    ];
  }

  /// id → etiquetas (inglés y español) de cada entidad.
  static Map<String, List<String>> etiquetasDesdeEntidades(Object? json) => {
    if (json case {'entities': final Map entidades})
      for (final MapEntry(:key, :value) in entidades.entries)
        if ((key, value) case (
          final String id,
          {'labels': final Map etiquetas},
        ))
          id: [
            for (final e in etiquetas.values)
              if (e case {'value': final String texto}) ?_texto(texto),
          ],
  };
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
