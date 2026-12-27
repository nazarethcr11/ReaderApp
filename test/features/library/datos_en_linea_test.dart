// Datos en línea: géneros, ISBN, fuentes, elección del candidato, servicio
// (sin red real: un cliente falso responde) y caché del cliente HTTP.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/core/red/cliente_web.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/data/categorias_repository.dart';
import 'package:book_reader/features/library/data/en_linea/datos_en_linea.dart';
import 'package:book_reader/features/library/data/en_linea/fuentes.dart';
import 'package:book_reader/features/library/data/escaner/extractor_metadatos.dart';
import 'package:book_reader/features/library/data/portadas_propias.dart';
import 'package:book_reader/features/library/domain/candidatos.dart';
import 'package:book_reader/features/library/domain/generos.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../helpers/base_de_prueba.dart';

/// Responde según la petición; un [FalloRed] devuelto se lanza.
class _ClienteFalso implements ClienteWeb {
  _ClienteFalso(this._responder);

  final Object? Function(Uri uri) _responder;
  final pedidas = <Uri>[];

  Object? _respuesta(Uri uri) {
    pedidas.add(uri);
    final respuesta = _responder(uri);
    if (respuesta is FalloRed) throw respuesta;
    return respuesta;
  }

  @override
  Future<Object?> json(Uri uri) async => _respuesta(uri);

  @override
  Future<Uint8List> bytes(Uri uri) async => _respuesta(uri)! as Uint8List;
}

const _isbnViento = '9780756404741';

final _busquedaOpenLibrary = {
  'docs': [
    {
      'key': '/works/OL1W',
      'title': 'The Name of the Wind',
      'author_name': ['Patrick Rothfuss'],
      'first_publish_year': 2007,
      'cover_i': 123,
      'number_of_pages_median': 662,
      'isbn': ['9780756404741', '0756404746', 'basura'],
      'subject': ['Fiction', 'Fantasy fiction'],
    },
  ],
};

final _obraOpenLibrary = {
  'subjects': ['Magic -- Fiction', 'Fiction, fantasy, epic'],
};

final _respuestaGoogle = {
  'items': [
    {
      'volumeInfo': {
        'title': 'El nombre del viento',
        'subtitle': 'Crónica del asesino de reyes',
        'authors': ['Patrick Rothfuss'],
        'publishedDate': '2009-03-01',
        'pageCount': 880,
        'categories': ['Fiction / Fantasy / Epic'],
        'imageLinks': {
          'thumbnail': 'http://books.google.com/x?id=1&zoom=1&edge=curl',
        },
        'industryIdentifiers': [
          {'type': 'ISBN_13', 'identifier': '9788401337208'},
        ],
      },
    },
  ],
};

void main() {
  group('géneros', () {
    test('Open Library: fantasía', () {
      expect(
        generosDesdeTemas(['Fantasy fiction', 'Magic -- Fiction']).first,
        'Fantasía',
      );
    });

    test('"historical fiction" es novela histórica, no Historia', () {
      expect(generosDesdeTemas(['Fiction, historical, general']), [
        'Novela histórica',
      ]);
    });

    test('la ciencia ficción no cuenta como Ciencia', () {
      expect(generosDesdeTemas(['Science fiction', 'Space opera']), [
        'Ciencia ficción',
      ]);
    });

    test('en una novela no se cuelan géneros de no ficción', () {
      // Temas reales de Dune en Open Library.
      final generos = generosDesdeTemas([
        'Science fiction',
        'Fiction, science fiction, general',
        'Ecology',
        'Life on other planets',
        'Politics and government',
      ]);
      expect(generos, ['Ciencia ficción']);
      // Sin señales de ficción sí cuentan.
      expect(generosDesdeTemas(['Ecology']), ['Ciencia']);
    });

    test('todos los géneros de no ficción existen en el catálogo', () {
      final nombres = {for (final g in catalogoGeneros) g.nombre};
      expect(nombres, containsAll(generosNoFiccion));
    });

    test('autoayuda, en inglés y en español', () {
      expect(generosDesdeTemas(['Self-help']), ['Autoayuda']);
      expect(generosDesdeTemas(['Autoayuda']), ['Autoayuda']);
    });

    test('Google Books: juvenil y fantasía', () {
      expect(
        generosDesdeTemas(['Juvenile Fiction / Fantasy & Magic']),
        containsAll(['Juvenil', 'Fantasía']),
      );
    });

    test('sin nada concreto: ficción o no ficción genéricas', () {
      expect(generosDesdeTemas(['Fiction']), [generoFiccion]);
      expect(generosDesdeTemas(['Nonfiction']), [generoNoFiccion]);
      expect(generosDesdeTemas(['Accessible book']), isEmpty);
    });

    test('como mucho seis, los más apoyados primero', () {
      final generos = generosDesdeTemas([
        'Thrillers',
        'Suspense',
        'Romance',
        'Horror',
        'Humor',
        'Poetry',
        'Detective and mystery stories',
        'Short stories',
        'Adventure stories',
      ]);
      expect(generos, hasLength(maximoGenerosPorLibro));
      expect(generos.first, 'Thriller');
    });

    test('el catálogo tiene entre 25 y 32 géneros, sin repetir', () {
      final nombres = {
        for (final g in catalogoGeneros) g.nombre,
        generoNoFiccion,
      };
      expect(nombres.length, catalogoGeneros.length + 1);
      expect(nombres.length, inInclusiveRange(25, 32));
    });

    test('Evelyn Hugo: temas de Open Library y géneros de Wikidata', () {
      final generos = generosDesdeTemas([
        // Open Library (reales, recortados).
        'Biographers', 'Fiction', 'Fiction, general', //
        'Fiction, romance, contemporary', 'Motion picture industry',
        'Biography', 'LGBTQ novels', 'Contemporary Women', 'Romance',
        'Contemporary',
        // Wikidata.
        'historical fiction', 'ficción histórica', 'popular novel',
      ]);
      expect(
        generos,
        unorderedEquals([
          'Romance',
          'Contemporánea',
          'LGBTQ+',
          'Novela histórica',
        ]),
      );
    });

    test('"Contemporary" en no ficción no es Contemporánea', () {
      expect(generosDesdeTemas(['Contemporary', 'Philosophy']), ['Filosofía']);
    });
  });

  group('ISBN', () {
    test('normaliza y valida el dígito de control', () {
      expect(normalizarIsbn('978-0-7564-0474-1'), _isbnViento);
      expect(normalizarIsbn('0-7564-0474-6'), '0756404746');
      expect(normalizarIsbn('080442957X'), '080442957X');
      expect(normalizarIsbn('978-0-7564-0474-2'), isNull);
      expect(normalizarIsbn('12345'), isNull);
    });

    test('lo encuentra dentro de un texto', () {
      expect(buscarIsbn('urn:isbn:978-0-7564-0474-1'), _isbnViento);
      expect(buscarIsbn('ISBN 0-7564-0474-6, tapa blanda'), '0756404746');
      expect(buscarIsbn('sin número'), isNull);
    });

    late Directory temporal;
    setUp(() => temporal = Directory.systemTemp.createTempSync('isbn_'));
    tearDown(() => temporal.deleteSync(recursive: true));

    String epub(String identificadores) {
      final archivo = Archive()
        ..addFile(ArchiveFile.string('mimetype', 'application/epub+zip'))
        ..addFile(
          ArchiveFile.string(
            'META-INF/container.xml',
            '<?xml version="1.0"?><container><rootfiles>'
                '<rootfile full-path="OEBPS/content.opf"/></rootfiles>'
                '</container>',
          ),
        )
        ..addFile(
          ArchiveFile.string(
            'OEBPS/content.opf',
            '<?xml version="1.0"?>'
                '<package xmlns="http://www.idpf.org/2007/opf" '
                'xmlns:opf="http://www.idpf.org/2007/opf">'
                '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
                '<dc:title>Libro</dc:title>$identificadores</metadata>'
                '</package>',
          ),
        );
      final ruta = '${temporal.path}/libro${identificadores.hashCode}.epub';
      File(ruta).writeAsBytesSync(ZipEncoder().encodeBytes(archivo));
      return ruta;
    }

    test('de un EPUB: el marcado como ISBN, no el UUID', () {
      final ruta = epub(
        '<dc:identifier>urn:uuid:9780756404741-ab</dc:identifier>'
        '<dc:identifier opf:scheme="ISBN">978-0-7564-0474-1</dc:identifier>',
      );
      expect(ExtractorMetadatos.isbn(ruta, FormatoLibro.epub), _isbnViento);
    });

    test('de un EPUB sin ISBN: null', () {
      final ruta = epub(
        '<dc:identifier>urn:uuid:1b4e28ba-2fa1-11d2-883f-0016d3cca427'
        '</dc:identifier>',
      );
      expect(ExtractorMetadatos.isbn(ruta, FormatoLibro.epub), isNull);
    });

    test('de un PDF: el "ISBN" del diccionario de información', () {
      final ruta = '${temporal.path}/libro.pdf';
      File(ruta).writeAsStringSync(
        '%PDF-1.4\n1 0 obj\n<< /Title (Libro) /Subject (ISBN 0-7564-0474-6) '
        '>>\nendobj\ntrailer\n<< /Info 1 0 R >>\n%%EOF\n',
      );
      expect(ExtractorMetadatos.isbn(ruta, FormatoLibro.pdf), '0756404746');
    });

    test('un archivo que no existe no lanza', () {
      expect(
        ExtractorMetadatos.isbn('/no/existe.epub', FormatoLibro.epub),
        isNull,
      );
    });
  });

  group('fuentes', () {
    test('Open Library', () {
      final c = OpenLibrary.candidatosDesdeBusqueda(_busquedaOpenLibrary)
          .single;
      expect(c.fuente, FuenteDatos.openLibrary);
      expect(c.titulo, 'The Name of the Wind');
      expect(c.autor, 'Patrick Rothfuss');
      expect(c.anio, 2007);
      expect(c.paginas, 662);
      expect(c.urlPortada, 'https://covers.openlibrary.org/b/id/123-L.jpg');
      expect(c.claveObra, '/works/OL1W');
      expect(c.isbns, [_isbnViento, '0756404746']);
      expect(OpenLibrary.temasDesdeObra(_obraOpenLibrary), hasLength(2));
    });

    test('Google Books: https, sin borde doblado y con subtítulo', () {
      final c = GoogleBooks.candidatosDesdeRespuesta(_respuestaGoogle).single;
      expect(c.titulo, 'El nombre del viento: Crónica del asesino de reyes');
      expect(c.anio, 2009);
      expect(c.paginas, 880);
      expect(c.urlPortada, 'https://books.google.com/x?id=1&zoom=1');
      expect(c.isbns, ['9788401337208']);
      expect(c.temas, ['Fiction / Fantasy / Epic']);
    });

    test('Open Library: la edición coincidente da título, portada e ISBN', () {
      // Respuesta real (recortada) de buscar "Los siete maridos de Evelyn
      // Hugo" con q=.
      final c = OpenLibrary.candidatosDesdeBusqueda({
        'docs': [
          {
            'key': '/works/OL18203673W',
            'title': 'The Seven Husbands of Evelyn Hugo',
            'author_name': ['Taylor Jenkins Reid'],
            'cover_i': 8354226,
            'number_of_pages_median': 400,
            'isbn': ['9781501161933'],
            'subject': ['Fiction'],
            'editions': {
              'docs': [
                {
                  'title': 'Los siete maridos de Evelyn Hugo',
                  'cover_i': 12632406,
                  'isbn': ['9788416517275', '8416517274'],
                },
              ],
            },
          },
        ],
      }).single;
      expect(c.titulo, 'Los siete maridos de Evelyn Hugo');
      expect(
        c.urlPortada,
        'https://covers.openlibrary.org/b/id/12632406-L.jpg',
      );
      expect(c.paginas, 400);
      expect(c.isbns, ['9788416517275', '8416517274', '9781501161933']);
      expect(c.claveObra, '/works/OL18203673W');
      expect(c.temas, ['Fiction']);
    });

    test('Open Library: texto libre sin sintaxis de búsqueda', () {
      expect(
        OpenLibrary.textoLibre('Harry Potter: la "piedra" (1)'),
        'Harry Potter la piedra 1',
      );
    });

    test('respuestas raras no rompen nada', () {
      expect(OpenLibrary.candidatosDesdeBusqueda(null), isEmpty);
      expect(OpenLibrary.candidatosDesdeBusqueda({'docs': 'x'}), isEmpty);
      expect(GoogleBooks.candidatosDesdeRespuesta({'totalItems': 0}), isEmpty);
    });
  });

  group('elegirCandidato', () {
    const viento = CandidatoLibro(
      fuente: FuenteDatos.openLibrary,
      titulo: 'El nombre del viento: Crónica del asesino de reyes',
      autor: 'Patrick Rothfuss',
      isbns: [_isbnViento],
    );
    const otro = CandidatoLibro(
      fuente: FuenteDatos.openLibrary,
      titulo: 'El nombre de la rosa',
      autor: 'Umberto Eco',
    );

    test('con ISBN, el que lo tiene', () {
      expect(
        elegirCandidato(const ConsultaLibro(isbn: _isbnViento, titulo: 'x'), [
          otro,
          viento,
        ]),
        viento,
      );
    });

    test('sin ISBN, mismo título (sin subtítulo ni acentos) y apellido', () {
      expect(
        elegirCandidato(
          const ConsultaLibro(
            titulo: 'el nombre del VIENTO',
            autor: 'Rothfuss, Patrick',
          ),
          [otro, viento],
        ),
        viento,
      );
    });

    test('si el autor no cuadra, no se elige nada', () {
      expect(
        elegirCandidato(
          const ConsultaLibro(titulo: 'El nombre del viento', autor: 'Eco'),
          [viento],
        ),
        isNull,
      );
    });
  });

  group('servicio', () {
    late AppDatabase db;
    late Directory datos;
    late _ClienteFalso cliente;
    late ServicioDatosEnLinea servicio;
    late Object? Function(Uri) responder;

    setUp(() {
      db = baseDePrueba();
      datos = Directory.systemTemp.createTempSync('datos_');
      responder = (_) => null;
      cliente = _ClienteFalso((uri) => responder(uri));
      servicio = ServicioDatosEnLinea(
        cliente: cliente,
        openLibrary: OpenLibrary(cliente),
        googleBooks: GoogleBooks(cliente, obtenerClave: () async => null),
        wikidata: Wikidata(cliente, esperaReintento: Duration.zero),
        db: db,
        biblioteca: BibliotecaRepository(db),
        categorias: CategoriasRepository(db),
        portadas: PortadasPropias(() async => datos.path),
      );
    });
    tearDown(() async {
      await db.close();
      datos.deleteSync(recursive: true);
    });

    bool esOpenLibrary(Uri uri) => uri.host == 'openlibrary.org';
    bool esObra(Uri uri) => uri.path.startsWith('/works/');

    Future<Libro> libro(
      String titulo, {
      EstadoLectura? estado,
      String? portadaPropia,
    }) async {
      final id = await insertarLibro(db, titulo, autor: 'Patrick Rothfuss');
      await (db.update(db.libros)..where((l) => l.id.equals(id))).write(
        LibrosCompanion(
          estado: Value(estado),
          rutaPortadaPersonalizada: Value(portadaPropia),
        ),
      );
      return (await BibliotecaRepository(db).obtenerLibro(id))!;
    }

    Future<List<String>> categoriasDe(int id) async => [
      for (final c in await CategoriasRepository(db).observarDeLibro(id).first)
        c.nombre,
    ];

    test('si Open Library no lo encuentra, prueba Google Books', () async {
      responder = (uri) => esOpenLibrary(uri) ? {'docs': []} : _respuestaGoogle;
      final candidatos = await servicio.buscar(
        const ConsultaLibro(titulo: 'El nombre del viento'),
      );
      expect(candidatos.single.fuente, FuenteDatos.googleBooks);
    });

    test('título traducido: si title= no da nada, repite con q=', () async {
      responder = (uri) => uri.queryParameters.containsKey('q')
          ? _busquedaOpenLibrary
          : {'docs': []};
      final candidatos = await servicio.buscar(
        const ConsultaLibro(
          titulo: 'El nombre del viento: crónica',
          autor: 'Patrick Rothfuss',
        ),
      );
      expect(candidatos.single.fuente, FuenteDatos.openLibrary);
      expect(cliente.pedidas, hasLength(2));
      expect(
        cliente.pedidas.last.queryParameters['q'],
        'El nombre del viento crónica',
      );
      expect(
        cliente.pedidas.last.queryParameters['author'],
        'Patrick Rothfuss',
      );
    });

    test('si Open Library falla, también prueba Google Books', () async {
      responder = (uri) => esOpenLibrary(uri)
          ? const FalloRed('Sin conexión')
          : _respuestaGoogle;
      final candidatos = await servicio.buscar(
        const ConsultaLibro(titulo: 'El nombre del viento'),
      );
      expect(candidatos, hasLength(1));
    });

    test('sin red en ninguna fuente lanza FalloRed', () async {
      responder = (_) => const FalloRed('Sin conexión');
      expect(
        servicio.buscar(const ConsultaLibro(titulo: 'x')),
        throwsA(isA<FalloRed>()),
      );
    });

    test('suma las categorías completas de las ediciones de Google', () async {
      // Respuestas reales (recortadas) de "Manual de ghosting para
      // principiantes": la búsqueda solo da "Young Adult Fiction".
      Map<String, Object?> volumen(String id, String titulo) => {
        'id': id,
        'volumeInfo': {
          'title': titulo,
          'authors': ['Clara Duarte'],
          'categories': ['Young Adult Fiction'],
        },
      };
      final fichas = {
        'w1': ['Young Adult Fiction / Romance / Romantic Comedy'],
        'jq': [
          'Young Adult Fiction / Humorous / General',
          'Young Adult Fiction / Romance / Contemporary',
          'Young Adult Fiction / Romance / LGBTQ',
        ],
        'otro': ['Cooking / General'],
      };
      responder = (uri) {
        if (esOpenLibrary(uri) || uri.host == 'www.wikidata.org') return null;
        final id = uri.pathSegments.last;
        if (id != 'volumes') {
          return {
            'volumeInfo': {'categories': fichas[id]},
          };
        }
        return {
          'items': [
            volumen('w1', 'Manual de ghosting para principiantes'),
            volumen(
              'jq',
              'Manual de Ghosting Para Principiantes (Edición Limitada) / '
                  'Ghosting for Beginners',
            ),
            volumen('otro', 'Recetas para principiantes'),
          ],
        };
      };
      final candidato = GoogleBooks.candidatosDesdeRespuesta({
        'items': [volumen('w1', 'Manual de ghosting para principiantes')],
      }).single;
      expect(candidato.idVolumen, 'w1');
      expect(
        await servicio.generosDe(candidato),
        unorderedEquals([
          'Juvenil',
          'Romance',
          'Humor',
          'Contemporánea',
          'LGBTQ+',
        ]),
      );
      // La de otro libro no se pide.
      expect(cliente.pedidas.where((u) => u.path.endsWith('/otro')), isEmpty);
    });

    group('Wikidata', () {
      // Respuestas reales (recortadas) para Q54488337.
      Map<String, Object?> busqueda(List<String> ids) => {
        'query': {
          'search': [
            for (final id in ids) {'title': id},
          ],
        },
      };
      Map<String, Object?> reclamo(String id) => {
        'mainsnak': {
          'datavalue': {
            'value': {'id': id},
          },
        },
      };
      final obras = {
        'entities': {
          // Una serie de televisión: sin autor ni género, se salta.
          'Q2': {'claims': <String, Object?>{}},
          'Q54488337': {
            'claims': {
              'P50': [reclamo('Q7')],
              'P136': [reclamo('Q1196408'), reclamo('Q1429059')],
            },
          },
        },
      };
      final etiquetas = {
        'entities': {
          'Q7': {
            'labels': {
              'en': {'value': 'Taylor Jenkins Reid'},
            },
          },
          'Q1196408': {
            'labels': {
              'en': {'value': 'historical fiction'},
              'es': {'value': 'ficción histórica'},
            },
          },
          'Q1429059': {
            'labels': {
              'en': {'value': 'popular novel'},
            },
          },
        },
      };
      bool esWikidata(Uri uri) => uri.host == 'www.wikidata.org';

      Object? wikidata(Uri uri, {required List<String> porEnlace}) {
        final p = uri.queryParameters;
        if (p['action'] == 'query') {
          return p['srsearch']!.startsWith('haswbstatement:P648')
              ? busqueda(porEnlace)
              : busqueda(['Q2', 'Q54488337']);
        }
        return p['props'] == 'claims' ? obras : etiquetas;
      }

      test('por el enlace con la obra de Open Library', () async {
        responder = (uri) => wikidata(uri, porEnlace: ['Q54488337']);
        final generos = await Wikidata(cliente, esperaReintento: Duration.zero)
            .generos(
              claveObra: '/works/OL18203673W',
              titulo: 'Los siete maridos de Evelyn Hugo',
              autor: 'Taylor Jenkins Reid',
            );
        expect(generos, [
          'historical fiction',
          'ficción histórica',
          'popular novel',
        ]);
        expect(
          cliente.pedidas.first.queryParameters['srsearch'],
          'haswbstatement:P648=OL18203673W',
        );
      });

      test('sin enlace, por texto y comprobando el autor', () async {
        responder = (uri) => wikidata(uri, porEnlace: []);
        final w = Wikidata(cliente, esperaReintento: Duration.zero);
        expect(
          await w.generos(titulo: 'Los siete maridos', autor: 'T. J. Reid'),
          contains('historical fiction'),
        );
        expect(
          cliente.pedidas
              .where((u) => u.queryParameters['action'] == 'query')
              .last
              .queryParameters['srsearch'],
          'Los siete maridos reid haswbstatement:P50 haswbstatement:P136',
        );
        // Otro autor: no es el libro.
        expect(
          await w.generos(titulo: 'Los siete maridos', autor: 'Ana García'),
          isEmpty,
        );
      });

      test('si la búsqueda está ocupada, reintenta una vez', () async {
        var ocupada = true;
        responder = (uri) {
          if (uri.queryParameters['action'] == 'query' && ocupada) {
            ocupada = false;
            return const FalloRed('Error del servidor: too busy');
          }
          return wikidata(uri, porEnlace: ['Q54488337']);
        };
        expect(
          await Wikidata(
            cliente,
            esperaReintento: Duration.zero,
          ).generos(claveObra: '/works/OL18203673W', titulo: 'x'),
          contains('historical fiction'),
        );
      });

      test('los géneros del libro incluyen los de Wikidata', () async {
        responder = (uri) =>
            esWikidata(uri) ? wikidata(uri, porEnlace: ['Q54488337']) : null;
        final candidato = OpenLibrary.candidatosDesdeBusqueda({
          'docs': [
            {
              'key': '/works/OL18203673W',
              'title': 'The Seven Husbands of Evelyn Hugo',
              'author_name': ['Taylor Jenkins Reid'],
              'subject': ['Fiction', 'Romance', 'LGBTQ novels'],
            },
          ],
        }).single;
        expect(
          await servicio.generosDe(candidato),
          unorderedEquals(['Romance', 'LGBTQ+', 'Novela histórica']),
        );
      });

      test('si Wikidata falla, quedan los de Open Library', () async {
        responder = (uri) =>
            esWikidata(uri) ? const FalloRed('Sin conexión') : null;
        final candidato = OpenLibrary.candidatosDesdeBusqueda({
          'docs': [
            {
              'key': '/works/OL1W',
              'title': 'x',
              'subject': ['Fiction', 'Romance'],
            },
          ],
        }).single;
        expect(await servicio.generosDe(candidato), ['Romance']);
      });

      test('respuestas raras no rompen nada', () {
        expect(Wikidata.idsDesdeBusqueda(null), isEmpty);
        expect(
          Wikidata.idsDesdeBusqueda({
            'query': {
              'search': [
                {'title': 'Property:P50'},
              ],
            },
          }),
          isEmpty,
        );
        expect(Wikidata.obrasDesdeEntidades({'entities': 'x'}), isEmpty);
        expect(Wikidata.etiquetasDesdeEntidades([1]), isEmpty);
      });
    });

    test('con ISBN busca primero por ISBN', () async {
      responder = (uri) => _busquedaOpenLibrary;
      await servicio.buscar(
        const ConsultaLibro(isbn: _isbnViento, titulo: 'x'),
      );
      expect(cliente.pedidas.single.queryParameters['isbn'], _isbnViento);
    });

    test('los géneros incluyen los temas de la obra', () async {
      responder = (uri) => esObra(uri) ? _obraOpenLibrary : null;
      final candidato = OpenLibrary.candidatosDesdeBusqueda(
        _busquedaOpenLibrary,
      ).single;
      expect(await servicio.generosDe(candidato), ['Fantasía']);
      expect(cliente.pedidas.first.path, '/works/OL1W.json');
    });

    test('aplicar añade categorías y páginas, y se puede deshacer', () async {
      final l = await libro('El nombre del viento');
      final candidato = OpenLibrary.candidatosDesdeBusqueda(
        _busquedaOpenLibrary,
      ).single;
      final resultado = await servicio.aplicar(
        l,
        candidato,
        const OpcionesAplicar(categorias: ['Fantasía'], paginas: true),
      );

      expect(await categoriasDe(l.id), ['Fantasía']);
      final categoria = await db.select(db.categorias).getSingle();
      expect(categoria.origen, OrigenCategoria.openlibrary);
      expect(
        (await BibliotecaRepository(db).obtenerLibro(l.id))!.numeroPaginas,
        662,
      );

      await resultado.deshacer();
      expect(await categoriasDe(l.id), isEmpty);
      expect(
        (await BibliotecaRepository(db).obtenerLibro(l.id))!.numeroPaginas,
        isNull,
      );
    });

    test('nunca sustituye una portada elegida a mano', () async {
      final l = await libro(
        'Libro',
        portadaPropia: '/datos/portadas_propias/1_123.jpg',
      );
      expect(ServicioDatosEnLinea.puedeCambiarPortada(l), isFalse);
      final candidato = OpenLibrary.candidatosDesdeBusqueda(
        _busquedaOpenLibrary,
      ).single;
      await servicio.aplicar(
        l,
        candidato,
        const OpcionesAplicar(portada: true),
      );
      expect(cliente.pedidas, isEmpty);
      expect(
        (await BibliotecaRepository(db).obtenerLibro(l.id))!
            .rutaPortadaPersonalizada,
        '/datos/portadas_propias/1_123.jpg',
      );
    });

    test('pone una portada de internet y la marca como tal', () async {
      final l = await libro('Libro');
      final png = img.encodePng(img.Image(width: 200, height: 300));
      responder = (_) => png;
      final candidato = OpenLibrary.candidatosDesdeBusqueda(
        _busquedaOpenLibrary,
      ).single;
      final resultado = await servicio.aplicar(
        l,
        candidato,
        const OpcionesAplicar(portada: true),
      );
      expect(resultado.portadaFallida, isFalse);
      final ruta = (await BibliotecaRepository(db).obtenerLibro(l.id))!
          .rutaPortadaPersonalizada!;
      expect(PortadasPropias.esDeInternet(ruta), isTrue);
      expect(File(ruta).existsSync(), isTrue);
    });

    test('si la portada no se descarga, aplica el resto y avisa', () async {
      final l = await libro('Libro');
      responder = (_) => const FalloRed('Sin conexión');
      final candidato = OpenLibrary.candidatosDesdeBusqueda(
        _busquedaOpenLibrary,
      ).single;
      final resultado = await servicio.aplicar(
        l,
        candidato,
        const OpcionesAplicar(portada: true, categorias: ['Fantasía']),
      );
      expect(resultado.portadaFallida, isTrue);
      expect(await categoriasDe(l.id), ['Fantasía']);
    });

    group('autocompletado', () {
      test('solo leyendo o terminados sin categorías; anota los que no '
          'encuentra', () async {
        final leyendo = await libro(
          'The Name of the Wind',
          estado: EstadoLectura.leyendo,
        );
        final sinResultado = await libro(
          'Libro inexistente',
          estado: EstadoLectura.terminado,
        );
        await libro('Por leer', estado: EstadoLectura.porLeer);
        final conCategoria = await libro(
          'Ya clasificado',
          estado: EstadoLectura.leyendo,
        );
        final repo = CategoriasRepository(db);
        await repo.asignar(
          conCategoria.id,
          await repo.obtenerOCrear('Ensayo'),
          true,
        );

        responder = (uri) {
          if (esObra(uri)) return _obraOpenLibrary;
          if (!esOpenLibrary(uri)) return null;
          return uri.queryParameters['title'] == 'The Name of the Wind'
              ? _busquedaOpenLibrary
              : {'docs': []};
        };
        final noEncontrados = <int>[];
        final completados = await servicio.completarCategorias(
          descartados: {},
          alNoEncontrar: (id) async => noEncontrados.add(id),
          pausa: Duration.zero,
        );

        expect(completados, 1);
        expect(await categoriasDe(leyendo.id), ['Fantasía']);
        expect(noEncontrados, [sinResultado.id]);
        expect(await categoriasDe(conCategoria.id), ['Ensayo']);
      });

      test('se detiene sin errores si no hay red', () async {
        await libro('Uno', estado: EstadoLectura.leyendo);
        await libro('Dos', estado: EstadoLectura.leyendo);
        responder = (_) => const FalloRed('Sin conexión');
        final noEncontrados = <int>[];
        final completados = await servicio.completarCategorias(
          descartados: {},
          alNoEncontrar: (id) async => noEncontrados.add(id),
          pausa: Duration.zero,
        );
        expect(completados, 0);
        // No se marcan como "sin resultado": se reintentará con red.
        expect(noEncontrados, isEmpty);
      });

      test('no repite los descartados', () async {
        final l = await libro('Uno', estado: EstadoLectura.leyendo);
        await servicio.completarCategorias(
          descartados: {l.id},
          alNoEncontrar: (_) async {},
          pausa: Duration.zero,
        );
        expect(cliente.pedidas, isEmpty);
      });
    });
  });

  group('caché del cliente HTTP', () {
    test('la clave de API no forma parte del nombre de la caché', () {
      final conClave = Uri.https('www.googleapis.com', '/books/v1/volumes', {
        'q': 'isbn:1',
        'key': 'secreta',
      });
      final sinClave = Uri.https('www.googleapis.com', '/books/v1/volumes', {
        'q': 'isbn:1',
      });
      expect(
        ClienteHttp.claveCache(conClave),
        ClienteHttp.claveCache(sinClave),
      );
    });

    test('una respuesta en caché se usa sin conectarse', () async {
      final datos = Directory.systemTemp.createTempSync('cache_');
      addTearDown(() => datos.deleteSync(recursive: true));
      // Un host inexistente: si intentara conectarse, fallaría.
      final uri = Uri.https('no-existe.invalid', '/search.json', {'q': 'x'});
      File('${datos.path}/cache_web/${ClienteHttp.claveCache(uri)}.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(jsonEncode({'docs': []}));

      final cliente = ClienteHttp(directorioDatos: () async => datos.path);
      expect(await cliente.json(uri), {'docs': []});
    });

    test('un error con HTTP 200 lanza FalloRed y no se guarda', () async {
      final datos = Directory.systemTemp.createTempSync('cache_');
      addTearDown(() => datos.deleteSync(recursive: true));
      final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(servidor.close);
      servidor.listen((peticion) {
        peticion.response
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'error': {'code': 'cirrussearch-too-busy-error'},
            }),
          )
          ..close();
      });
      final uri = Uri.http('127.0.0.1:${servidor.port}', '/w/api.php');
      final cliente = ClienteHttp(directorioDatos: () async => datos.path);
      await expectLater(cliente.json(uri), throwsA(isA<FalloRed>()));
      expect(Directory('${datos.path}/cache_web').existsSync(), isFalse);
    });

    test('un error guardado por una versión anterior se ignora', () async {
      final datos = Directory.systemTemp.createTempSync('cache_');
      addTearDown(() => datos.deleteSync(recursive: true));
      final uri = Uri.https('no-existe.invalid', '/w/api.php', {'q': 'x'});
      File('${datos.path}/cache_web/${ClienteHttp.claveCache(uri)}.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          jsonEncode({
            'error': {'code': 'cirrussearch-too-busy-error'},
          }),
        );
      final cliente = ClienteHttp(
        directorioDatos: () async => datos.path,
        tiempoMaximo: const Duration(seconds: 5),
      );
      // Vuelve a pedirlo (y aquí falla la conexión) en vez de dar el error.
      expect(cliente.json(uri), throwsA(isA<FalloRed>()));
    });

    test('sin conexión lanza FalloRed, no un error cualquiera', () async {
      final datos = Directory.systemTemp.createTempSync('cache_');
      addTearDown(() => datos.deleteSync(recursive: true));
      final cliente = ClienteHttp(
        directorioDatos: () async => datos.path,
        tiempoMaximo: const Duration(seconds: 5),
      );
      expect(
        cliente.json(Uri.https('no-existe.invalid', '/x')),
        throwsA(isA<FalloRed>()),
      );
    });
  });
}
