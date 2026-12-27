import 'dart:convert';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/database/preferencias_repository.dart';
import '../../../../core/formats/formato_libro.dart';
import '../../../../core/red/cliente_web.dart';
import '../../../../core/storage/plataforma_android.dart';
import '../../domain/candidatos.dart';
import '../../domain/generos.dart';
import '../../domain/recorte_portada.dart';
import '../biblioteca_repository.dart';
import '../categorias_repository.dart';
import '../escaner/extractor_metadatos.dart';
import '../portadas_propias.dart';
import 'fuentes.dart';

/// Qué aplicar de un candidato.
class OpcionesAplicar {
  const OpcionesAplicar({
    this.portada = false,
    this.categorias = const [],
    this.paginas = false,
  });

  final bool portada;

  /// Nombres de los géneros que se añaden.
  final List<String> categorias;
  final bool paginas;

  bool get vacia => !portada && categorias.isEmpty && !paginas;
}

/// Deja el libro como estaba antes de [ServicioDatosEnLinea.aplicar].
typedef Deshacer = Future<void> Function();

/// Lo que no se pudo aplicar (la portada no se descargó).
class ResultadoAplicar {
  const ResultadoAplicar({required this.deshacer, this.portadaFallida = false});

  final Deshacer deshacer;
  final bool portadaFallida;
}

/// ISBN de los metadatos del archivo, fuera del hilo de la interfaz. Función
/// de nivel superior: el cierre de `Isolate.run` no debe arrastrar objetos.
Future<String?> _isbnDelArchivo(String ruta, FormatoLibro formato) =>
    Isolate.run(() => ExtractorMetadatos.isbn(ruta, formato));

/// Busca datos de un libro en Open Library (principal) y Google Books
/// (respaldo) y los aplica sin pisar lo que el usuario editó a mano: una
/// portada elegida a mano no se sustituye y las categorías solo se añaden.
class ServicioDatosEnLinea {
  ServicioDatosEnLinea({
    required this.cliente,
    required this.openLibrary,
    required this.googleBooks,
    required this.wikidata,
    required this.db,
    required this.biblioteca,
    required this.categorias,
    required this.portadas,
  });

  final ClienteWeb cliente;
  final OpenLibrary openLibrary;
  final GoogleBooks googleBooks;
  final Wikidata wikidata;
  final AppDatabase db;
  final BibliotecaRepository biblioteca;
  final CategoriasRepository categorias;
  final PortadasPropias portadas;

  /// Si se puede poner una portada de internet sin pisar una elegida a mano.
  static bool puedeCambiarPortada(Libro libro) {
    final propia = libro.rutaPortadaPersonalizada;
    return propia == null || PortadasPropias.esDeInternet(propia);
  }

  /// Por ISBN (el escrito a mano o el de los metadatos del archivo) y, si
  /// no hay, por título y autor visibles (los personalizados si los hay).
  Future<ConsultaLibro> consultaPara(Libro libro) async {
    final isbn =
        normalizarIsbn(libro.isbn ?? '') ??
        await _isbnDelArchivo(libro.ruta, libro.formato);
    return ConsultaLibro(
      isbn: isbn,
      titulo: libro.tituloVisible,
      autor: libro.autorVisible,
    );
  }

  /// Candidatos de Open Library y, si no hay ninguno, de Google Books.
  /// Lanza [FalloRed] solo si ninguna fuente respondió.
  Future<List<CandidatoLibro>> buscar(ConsultaLibro consulta) async {
    FalloRed? fallo;
    var respondio = false;
    Future<List<CandidatoLibro>> intentar(
      Future<List<CandidatoLibro>> Function() busqueda,
    ) async {
      try {
        final resultado = await busqueda();
        respondio = true;
        return resultado;
      } on FalloRed catch (e) {
        fallo = e;
        return const [];
      }
    }

    final isbn = consulta.isbn;
    final pasos = <Future<List<CandidatoLibro>> Function()>[
      if (isbn != null) () => openLibrary.buscar(isbn: isbn),
      () => openLibrary.buscar(titulo: consulta.titulo, autor: consulta.autor),
      if (isbn != null) () => googleBooks.buscar(isbn: isbn),
      () => googleBooks.buscar(titulo: consulta.titulo, autor: consulta.autor),
    ];
    for (final paso in pasos) {
      final candidatos = await intentar(paso);
      if (candidatos.isNotEmpty) return candidatos;
    }
    if (!respondio && fallo != null) throw fallo!;
    return const [];
  }

  /// Como mucho tantas fichas de Google Books por libro.
  static const maximoEdicionesGoogle = 3;

  /// Categorías completas de las ediciones del mismo libro en Google Books
  /// (cada edición tiene las suyas). Sin clave de API o sin red, vacío.
  Future<List<String>> _categoriasDeEdiciones(CandidatoLibro candidato) async {
    final ediciones = <String>{?candidato.idVolumen};
    try {
      for (final c in await googleBooks.buscar(
        titulo: candidato.titulo,
        autor: candidato.autor,
      )) {
        if (c.idVolumen case final id?
            when esElMismoLibro(candidato.titulo, candidato.autor, c)) {
          ediciones.add(id);
        }
      }
    } on FalloRed {
      // Basta con la del propio candidato, si la hay.
    }
    final categorias = <String>[];
    for (final id in ediciones.take(maximoEdicionesGoogle)) {
      try {
        categorias.addAll(await googleBooks.categoriasDeVolumen(id));
      } on FalloRed {
        // Sin la ficha de esta edición.
      }
    }
    return categorias;
  }

  /// Géneros del catálogo para [candidato]: sus temas, los de su obra en Open
  /// Library, los de Wikidata y las categorías completas de sus ediciones en
  /// Google Books; si con eso no se reconoce nada, las de Google Books para
  /// su ISBN. Sin conexión devuelve lo que pueda.
  Future<List<String>> generosDe(CandidatoLibro candidato) async {
    final temas = [...candidato.temas];
    final obra = candidato.claveObra;
    if (candidato.fuente == FuenteDatos.openLibrary && obra != null) {
      try {
        temas.addAll(await openLibrary.temasDeObra(obra));
      } on FalloRed {
        // Con los temas de la búsqueda basta.
      }
    }
    try {
      temas.addAll(
        await wikidata.generos(
          claveObra: obra,
          titulo: candidato.titulo,
          autor: candidato.autor,
        ),
      );
    } on FalloRed {
      // Sin los géneros de Wikidata.
    }
    temas.addAll(await _categoriasDeEdiciones(candidato));
    var generos = generosDesdeTemas(temas);
    if (generos.isEmpty &&
        candidato.fuente == FuenteDatos.openLibrary &&
        candidato.isbns.isNotEmpty) {
      try {
        final enGoogle = await googleBooks.buscar(isbn: candidato.isbns.first);
        generos = generosDesdeTemas([for (final c in enGoogle) ...c.temas]);
      } on FalloRed {
        // Sin respaldo.
      }
    }
    return generos;
  }

  /// Descarga la portada de [candidato] y la guarda como portada de
  /// internet. Devuelve su ruta. Lanza [FalloRed] o [FormatException].
  Future<String> descargarPortada(Libro libro, CandidatoLibro candidato) async {
    final url = candidato.urlPortada;
    if (url == null) throw const FalloRed('Sin portada');
    final original = await cliente.bytes(Uri.parse(url));
    final jpeg = await reducirPortadaEnSegundoPlano(original);
    return portadas.guardar(libro.id, jpeg, deInternet: true);
  }

  /// Aplica lo elegido. Nunca pisa una portada elegida a mano y solo añade
  /// categorías. Si la portada no se puede descargar, aplica el resto.
  Future<ResultadoAplicar> aplicar(
    Libro libro,
    CandidatoLibro candidato,
    OpcionesAplicar opciones,
  ) async {
    final pasosDeshacer = <Deshacer>[];

    if (opciones.paginas && candidato.paginas != null) {
      final antes = libro.numeroPaginas;
      await biblioteca.guardarPersonalizacion(
        libro.id,
        numeroPaginas: Value(candidato.paginas),
      );
      pasosDeshacer.add(
        () => biblioteca.guardarPersonalizacion(
          libro.id,
          numeroPaginas: Value(antes),
        ),
      );
    }

    if (opciones.categorias.isNotEmpty) {
      final yaTiene = {
        for (final c in await categorias.observarDeLibro(libro.id).first) c.id,
      };
      for (final nombre in opciones.categorias) {
        final id = await categorias.obtenerOCrear(
          nombre,
          origen: candidato.fuente.origen,
        );
        if (yaTiene.add(id)) {
          await categorias.asignar(libro.id, id, true);
          pasosDeshacer.add(() => categorias.asignar(libro.id, id, false));
        }
      }
    }

    var portadaFallida = false;
    if (opciones.portada && puedeCambiarPortada(libro)) {
      try {
        final ruta = await descargarPortada(libro, candidato);
        final antes = libro.rutaPortadaPersonalizada;
        await biblioteca.guardarPersonalizacion(
          libro.id,
          rutaPortada: Value(ruta),
        );
        pasosDeshacer.add(
          () => biblioteca.guardarPersonalizacion(
            libro.id,
            rutaPortada: Value(antes),
          ),
        );
      } on Exception {
        portadaFallida = true;
      }
    }

    return ResultadoAplicar(
      portadaFallida: portadaFallida,
      deshacer: () async {
        for (final paso in pasosDeshacer.reversed) {
          await paso();
        }
      },
    );
  }

  /// Libros que estás leyendo o has terminado, visibles y sin ninguna
  /// categoría: lo abierto más recientemente primero.
  Future<List<Libro>> librosSinCategorias() {
    final l = db.libros;
    final asignadas = db.selectOnly(db.librosCategorias)
      ..addColumns([db.librosCategorias.libroId])
      ..where(db.librosCategorias.libroId.equalsExp(l.id));
    return (db.select(l)
          ..where(
            (l) =>
                l.quitado.equals(false) &
                l.noDisponibleDesde.isNull() &
                l.estado.isInValues([
                  EstadoLectura.leyendo,
                  EstadoLectura.terminado,
                ]) &
                notExistsQuery(asignadas),
          )
          ..orderBy([
            (l) => OrderingTerm(
              expression: l.ultimaLectura,
              mode: OrderingMode.desc,
              nulls: NullsOrder.last,
            ),
          ]))
        .get();
  }

  /// Completa las categorías de hasta [maximo] libros sin categorías, sin
  /// preguntar: solo cuando el resultado es inequívoco ([elegirCandidato]).
  /// Hace una pausa de [pausa] entre libros para no saturar las fuentes y
  /// se detiene en cuanto falla la red. Los libros sin resultado se anotan
  /// con [alNoEncontrar] para no repetirlos. Devuelve cuántos completó.
  Future<int> completarCategorias({
    required Set<int> descartados,
    required Future<void> Function(int libroId) alNoEncontrar,
    int maximo = 10,
    Duration pausa = const Duration(seconds: 2),
  }) async {
    final pendientes = [
      for (final l in await librosSinCategorias())
        if (!descartados.contains(l.id)) l,
    ].take(maximo);
    var completados = 0;
    var primero = true;
    for (final libro in pendientes) {
      if (!primero) await Future<void>.delayed(pausa);
      primero = false;
      final List<String> generos;
      final CandidatoLibro? elegido;
      try {
        final consulta = await consultaPara(libro);
        elegido = elegirCandidato(consulta, await buscar(consulta));
        generos = elegido == null ? const [] : await generosDe(elegido);
      } on FalloRed {
        return completados; // Sin red: ya se intentará otro día.
      }
      if (elegido == null || generos.isEmpty) {
        await alNoEncontrar(libro.id);
        continue;
      }
      await aplicar(libro, elegido, OpcionesAplicar(categorias: generos));
      completados++;
    }
    return completados;
  }
}

final openLibraryProvider = Provider<OpenLibrary>(
  (ref) => OpenLibrary(ref.watch(clienteWebProvider)),
);

final wikidataProvider = Provider<Wikidata>(
  (ref) => Wikidata(ref.watch(clienteWebProvider)),
);

final googleBooksProvider = Provider<GoogleBooks>(
  (ref) => GoogleBooks(
    ref.watch(clienteWebProvider),
    obtenerClave: () async {
      final clave = await ref
          .read(preferenciasRepositoryProvider)
          .leer(ClavesPreferencias.googleBooksClave);
      return clave == null || clave.trim().isEmpty ? null : clave.trim();
    },
  ),
);

final servicioDatosEnLineaProvider = Provider<ServicioDatosEnLinea>(
  (ref) => ServicioDatosEnLinea(
    cliente: ref.watch(clienteWebProvider),
    openLibrary: ref.watch(openLibraryProvider),
    googleBooks: ref.watch(googleBooksProvider),
    wikidata: ref.watch(wikidataProvider),
    db: ref.watch(appDatabaseProvider),
    biblioteca: ref.watch(bibliotecaRepositoryProvider),
    categorias: ref.watch(categoriasRepositoryProvider),
    portadas: ref.watch(portadasPropiasProvider),
  ),
);

// ---------------------------------------------------------------- Ajustes

/// Preferencia booleana con valor por defecto.
class _PreferenciaBool extends AsyncNotifier<bool> {
  _PreferenciaBool(this._clave, this._porDefecto);

  final String _clave;
  final bool _porDefecto;

  @override
  Future<bool> build() async {
    final valor = await ref.watch(preferenciasRepositoryProvider).leer(_clave);
    return valor == null ? _porDefecto : valor == 'true';
  }

  Future<void> cambiar(bool valor) async {
    state = AsyncData(valor);
    await ref.read(preferenciasRepositoryProvider).guardarBool(_clave, valor);
  }
}

/// "Completar categorías automáticamente". Desactivado por defecto.
final autoCategoriasProvider = AsyncNotifierProvider<_PreferenciaBool, bool>(
  () => _PreferenciaBool(ClavesPreferencias.datosAutoCategorias, false),
);

/// "Solo con Wi-Fi" para el autocompletado. Activado por defecto.
final soloWifiProvider = AsyncNotifierProvider<_PreferenciaBool, bool>(
  () => _PreferenciaBool(ClavesPreferencias.datosSoloWifi, true),
);

/// Ejecuta el autocompletado de categorías en segundo plano si está activo
/// y la red lo permite. El estado indica si está en marcha. No muestra
/// errores: sin red simplemente no hace nada.
class AutocompletadoCategorias extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> ejecutar() async {
    if (state) return;
    try {
      if (!await ref.read(autoCategoriasProvider.future)) return;
      final soloWifi = await ref.read(soloWifiProvider.future);
      final red = await ref.read(plataformaProvider).estadoRed();
      if (!red.conectada || (soloWifi && !red.wifi)) return;

      state = true;
      final preferencias = ref.read(preferenciasRepositoryProvider);
      final guardados = await preferencias.leer(
        ClavesPreferencias.datosIntentados,
      );
      final descartados = <int>{
        if (guardados != null)
          for (final id in jsonDecode(guardados) as List) id as int,
      };
      await ref
          .read(servicioDatosEnLineaProvider)
          .completarCategorias(
            descartados: descartados,
            alNoEncontrar: (id) async {
              descartados.add(id);
              await preferencias.guardar(
                ClavesPreferencias.datosIntentados,
                jsonEncode(descartados.toList()),
              );
            },
          );
    } on Exception {
      // En segundo plano nunca se muestra un error.
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final autocompletadoCategoriasProvider =
    NotifierProvider<AutocompletadoCategorias, bool>(
      AutocompletadoCategorias.new,
    );
