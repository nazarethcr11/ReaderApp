// Géneros que la app asigna a partir de los temas ("subjects") de Open
// Library y las categorías de Google Books.
//
// PARA CAMBIAR EL MAPEO, EDITA [catalogoGeneros]: cada género tiene palabras
// clave que se buscan como palabras o frases completas dentro de cada tema.
// Escríbelas en minúsculas, sin acentos y sin signos ("self help", no
// "Self-help"); los temas se normalizan igual antes de comparar. Si un tema
// contiene alguna palabra de `excepto`, no cuenta para ese género (así
// "Fiction, historical" no es Historia). El orden de la lista desempata.
import '../../../core/utils/formato.dart';

class Genero {
  const Genero(this.nombre, this.claves, {this.excepto = const []});

  final String nombre;
  final List<String> claves;
  final List<String> excepto;
}

/// Como mucho tantos géneros por libro.
const maximoGenerosPorLibro = 6;

/// Si ningún género encaja pero los temas dicen que es ficción.
const generoFiccion = 'Ficción literaria';

/// Si ningún género encaja pero los temas dicen que no es ficción.
const generoNoFiccion = 'No ficción';

const catalogoGeneros = <Genero>[
  // ---------------------------------------------------------------- Ficción
  Genero('Fantasía', [
    'fantasy', 'fantasia', 'fantastic fiction', 'magic', 'wizards', //
    'dragons', 'sword and sorcery', 'elves', 'fairies',
  ]),
  Genero('Ciencia ficción', [
    'science fiction', 'ciencia ficcion', 'sci fi', 'space opera', //
    'dystopias', 'dystopian', 'distopia', 'cyberpunk', 'time travel',
    'life on other planets', 'extraterrestrial beings',
  ]),
  Genero('Novela histórica', [
    'historical fiction',
    'fiction historical',
    'novela historica',
  ]),
  Genero(
    'Romance',
    [
      'romance', 'love stories', 'love story', 'romantica', //
      'novela romantica', 'romantic suspense', 'romantic comedy',
    ],
    excepto: ['languages', 'philology'],
  ),
  Genero('Thriller', [
    'thriller', 'thrillers', 'suspense', 'espionage', 'spy stories', //
    'spies', 'intriga', 'suspenso',
  ]),
  Genero(
    'Misterio',
    [
      'mystery', 'mysteries', 'detective', 'detectives', 'crime fiction', //
      'fiction crime', 'policiaca', 'policiaco', 'novela negra', 'misterio',
      'private investigators', 'murder',
    ],
    excepto: ['true crime'],
  ),
  // "Romance / Paranormal" es romance con fantasmas o vampiros, no terror.
  Genero(
    'Terror',
    [
      'horror', 'terror', 'ghost stories', 'ghosts', 'vampires', 'zombies', //
      'supernatural', 'paranormal',
    ],
    excepto: ['romance'],
  ),
  Genero('Aventura', [
    'adventure', 'adventures', 'aventura', 'aventuras', 'sea stories', //
    'survival', 'pirates',
  ]),
  Genero(generoFiccion, [
    'literary fiction', 'fiction literary', 'psychological fiction', //
    'fiction psychological', 'domestic fiction', 'narrativa',
  ]),
  // Solo en libros de ficción (ver [_generosSoloFiccion]).
  Genero(
    'Contemporánea',
    [
      'contemporary', 'contemporary fiction', 'fiction contemporary', //
      'contemporanea', 'contemporaneo', 'novela contemporanea',
      'literatura contemporanea', 'ficcion contemporanea',
    ],
    excepto: ['history', 'historia', 'art', 'arte', 'music', 'philosophy'],
  ),
  Genero('LGBTQ+', [
    'lgbt', 'lgbtq', 'lgbtqia', 'lgbti', 'gay', 'gays', 'gay men', //
    'lesbian', 'lesbians', 'lesbianas', 'queer', 'bisexual', 'bisexuals',
    'bisexuality', 'transgender', 'transgender people', 'homosexuality',
    'homosexualidad',
  ]),
  Genero('Clásicos', [
    'classics', 'classic literature', 'clasicos', 'literatura clasica', //
  ]),
  Genero('Poesía', ['poetry', 'poesia', 'poems', 'poemas']),
  Genero('Teatro', [
    'drama', 'plays', 'theater', 'theatre', 'teatro', 'tragedies', //
  ]),
  Genero('Relatos', [
    'short stories', 'short story', 'cuentos', 'relatos', //
  ]),
  Genero('Juvenil', [
    'young adult', 'juvenile fiction', 'juvenil', 'teenagers', //
    'adolescentes', 'young adult fiction',
  ]),
  Genero('Infantil', [
    'childrens', 'children s', 'picture books', 'infantil', //
    'literatura infantil', 'juvenile literature', 'nursery rhymes',
  ]),
  Genero('Cómic y manga', [
    'comics', 'comic', 'graphic novels', 'graphic novel', 'manga', //
    'historietas', 'novela grafica', 'comic books strips etc',
  ]),
  Genero('Humor', [
    'humor', 'humour', 'humorous', 'wit and humor', 'satire', 'comedy', //
  ]),
  // ------------------------------------------------------------- No ficción
  Genero('Biografía', [
    'biography', 'biographies', 'autobiography', 'memoir', 'memoirs', //
    'biografia', 'autobiografia', 'memorias', 'diaries',
  ]),
  Genero(
    'Historia',
    ['history', 'historia', 'historical'],
    excepto: ['fiction', 'ficcion', 'novela', 'novels'],
  ),
  Genero(
    'Ciencia',
    [
      'science', 'ciencia', 'ciencias', 'physics', 'fisica', 'chemistry', //
      'quimica', 'biology', 'biologia', 'mathematics', 'matematicas',
      'astronomy', 'astronomia', 'cosmology', 'evolution', 'natural history',
      'ecology', 'medicine', 'medicina',
    ],
    excepto: [
      'science fiction',
      'ciencia ficcion',
      'fiction',
      'political science',
      'social science',
      'social sciences',
      'computer science',
    ],
  ),
  Genero(
    'Tecnología',
    [
      'computers', 'computer science', 'programming', 'programacion', //
      'technology', 'tecnologia', 'software', 'engineering', 'ingenieria',
      'informatica', 'internet', 'artificial intelligence',
      'inteligencia artificial',
    ],
    excepto: ['fiction'],
  ),
  Genero('Filosofía', [
    'philosophy', 'filosofia', 'ethics', 'etica', 'metaphysics', //
    'epistemology', 'existentialism', 'stoicism', 'estoicismo',
  ]),
  Genero(
    'Psicología',
    [
      'psychology', 'psicologia', 'psychoanalysis', 'psicoanalisis', //
      'mental health', 'salud mental',
    ],
    excepto: ['fiction'],
  ),
  Genero('Autoayuda', [
    'self help', 'autoayuda', 'personal development', //
    'desarrollo personal', 'self improvement', 'motivation', 'motivacion',
    'success', 'happiness', 'felicidad', 'mindfulness', 'habits', 'habitos',
  ]),
  Genero('Negocios y economía', [
    'business', 'negocios', 'economics', 'economia', 'management', //
    'finance', 'finanzas', 'marketing', 'entrepreneurship',
    'emprendimiento', 'investments', 'leadership', 'liderazgo',
  ]),
  Genero(
    'Sociedad y política',
    [
      'political science', 'politics', 'politica', 'sociology', //
      'sociologia', 'social science', 'social sciences', 'ciencias sociales',
      'feminism', 'feminismo', 'anthropology', 'antropologia',
      'social conditions', 'current events',
    ],
    excepto: ['fiction'],
  ),
  Genero('Religión y espiritualidad', [
    'religion', 'religiones', 'spirituality', 'espiritualidad', //
    'christianity', 'cristianismo', 'buddhism', 'budismo', 'theology',
    'teologia', 'islam', 'judaism', 'bible', 'biblia',
  ]),
  Genero(
    'Arte',
    [
      'art', 'arte', 'music', 'musica', 'photography', 'fotografia', //
      'architecture', 'arquitectura', 'painting', 'pintura', 'design',
      'motion pictures', 'cine',
    ],
    excepto: ['martial', 'fiction'],
  ),
  Genero('Cocina', [
    'cooking', 'cookbooks', 'cookery', 'cocina', 'recetas', 'recipes', //
    'gastronomy', 'gastronomia',
  ]),
];

/// Minúsculas, sin acentos, sin signos y con espacios simples, rodeado de
/// espacios para comparar palabras completas.
String _normalizar(String tema) {
  final limpio = normalizarBusqueda(tema)
      .replaceAll(RegExp(r'[^a-z0-9ñ]+'), ' ')
      .trim();
  return ' $limpio ';
}

bool _contiene(String tema, String clave) => tema.contains(' $clave ');

/// Géneros que no se asignan a un libro de ficción (ver
/// [generosDesdeTemas]). Edítalo junto con [catalogoGeneros].
const generosNoFiccion = {
  'Biografía',
  'Historia',
  'Ciencia',
  'Tecnología',
  'Filosofía',
  'Psicología',
  'Autoayuda',
  'Negocios y economía',
  'Sociedad y política',
  'Religión y espiritualidad',
  'Arte',
  'Cocina',
};

/// Géneros que solo se asignan a un libro de ficción: "Contemporary" en un
/// ensayo habla de la época, no de que sea narrativa contemporánea.
const _generosSoloFiccion = {'Contemporánea'};

/// Temas que dicen que el libro es ficción.
const _clavesFiccion = ['fiction', 'ficcion', 'novela', 'novels'];

/// Géneros del catálogo que encajan con [temas], de más a menos temas que
/// los apoyan; como mucho [maximo]. Lista vacía si no se reconoce nada.
List<String> generosDesdeTemas(
  Iterable<String> temas, {
  int maximo = maximoGenerosPorLibro,
}) {
  final normalizados = [for (final t in temas) _normalizar(t)];
  // En una novela, temas sueltos como "Ecology" o "Politics" hablan de su
  // argumento, no de que sea un libro de ciencia o de política.
  final esFiccion = normalizados.any(
    (t) => _clavesFiccion.any((c) => _contiene(t, c)),
  );
  final apoyos = <int, int>{};
  for (final (indice, genero) in catalogoGeneros.indexed) {
    if (esFiccion && generosNoFiccion.contains(genero.nombre)) continue;
    if (!esFiccion && _generosSoloFiccion.contains(genero.nombre)) continue;
    var veces = 0;
    for (final tema in normalizados) {
      if (genero.excepto.any((e) => _contiene(tema, e))) continue;
      if (genero.claves.any((c) => _contiene(tema, c))) veces++;
    }
    if (veces > 0) apoyos[indice] = veces;
  }

  if (apoyos.isEmpty) {
    bool alguno(List<String> claves) =>
        normalizados.any((t) => claves.any((c) => _contiene(t, c)));
    if (alguno(['nonfiction', 'non fiction', 'no ficcion'])) {
      return const [generoNoFiccion];
    }
    if (alguno(['fiction', 'ficcion', 'novela', 'novels', 'novel'])) {
      return const [generoFiccion];
    }
    return const [];
  }

  final orden = apoyos.keys.toList()
    ..sort((a, b) {
      final porApoyos = apoyos[b]!.compareTo(apoyos[a]!);
      return porApoyos != 0 ? porApoyos : a.compareTo(b);
    });
  return [for (final i in orden.take(maximo)) catalogoGeneros[i].nombre];
}
