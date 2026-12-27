import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/preferencias_repository.dart';
import '../../../core/utils/formato.dart';
import '../../library/data/portadas_propias.dart';
import '../domain/respaldo.dart';

/// Preferencias que viajan en la copia: apariencia, biblioteca, escaneo y
/// lectura. Quedan fuera las propias del dispositivo (permisos, avisos,
/// libros ya intentados) y la clave de Google Books.
const clavesAjustesRespaldo = [
  ClavesPreferencias.modoTema,
  ClavesPreferencias.bibliotecaVista,
  ClavesPreferencias.bibliotecaOrden,
  ClavesPreferencias.escaneoExcluirOcultas,
  ClavesPreferencias.escaneoExcluirNomedia,
  ClavesPreferencias.escaneoExcluirAndroid,
  ClavesPreferencias.escaneoIgnorarTxtPequenos,
  ClavesPreferencias.lectorPdfModo,
  ClavesPreferencias.lectorPdfRecortar,
  ClavesPreferencias.lectorTextoModo,
  ClavesPreferencias.lectorTeclasVolumen,
  ClavesPreferencias.lectorAjustes,
  ClavesPreferencias.seguimientoLeyendoAlAbrir,
  ClavesPreferencias.datosAutoCategorias,
  ClavesPreferencias.datosSoloWifi,
];

/// Qué hay en una copia respecto a este dispositivo.
typedef VistaPreviaRespaldo = ({
  int libros,
  int enDispositivo,
  int pendientes,
  int conAjustes,
});

/// Resultado de importar una copia o de aplicar los datos pendientes.
typedef ResumenImportacion = ({int actualizados, int pendientes});

/// Lee los datos del usuario para la copia de seguridad y aplica los de una
/// copia (o de otro dispositivo) combinándolos con los que ya hay.
class RespaldoRepository {
  RespaldoRepository(this._db, this._portadas);

  final AppDatabase _db;
  final PortadasPropias _portadas;

  // -------------------------------------------------------------------------
  // Exportar

  /// Copia completa: todos los libros con hash (también los quitados y los
  /// no disponibles, para no perder su historial), los datos pendientes,
  /// catálogos, metas, borrados y ajustes.
  Future<Respaldo> crearRespaldo() {
    return _db.transaction(() async {
      final borrados = await _leerBorrados();
      final libros = await _librosCombinados(borrados, conPortada: true);

      final ajustes = <String, String>{};
      final preferencias = await (_db.select(
        _db.preferencias,
      )..where((p) => p.clave.isIn(clavesAjustesRespaldo))).get();
      for (final p in preferencias) {
        ajustes[p.clave] = p.valor;
      }

      return Respaldo(
        creadoMs: DateTime.now().millisecondsSinceEpoch,
        libros: libros,
        colecciones: await _leerColecciones(),
        categorias: await _leerCategorias(),
        metas: await _leerMetas(),
        borrados: borrados,
        ajustes: ajustes,
      );
    });
  }

  /// Lo mismo que [crearRespaldo] pero sin las portadas de los libros del
  /// dispositivo (las de los datos pendientes sí van) ni los ajustes: es lo
  /// que la sincronización compara con la nube. Las portadas se leen con
  /// [portadaDe] solo para los libros que se suben.
  Future<Respaldo> datosParaSincronizar() {
    return _db.transaction(() async {
      final borrados = await _leerBorrados();
      return Respaldo(
        creadoMs: DateTime.now().millisecondsSinceEpoch,
        libros: await _librosCombinados(borrados, conPortada: false),
        colecciones: await _leerColecciones(),
        categorias: await _leerCategorias(),
        metas: await _leerMetas(),
        borrados: borrados,
        ajustes: const {},
      );
    });
  }

  /// La portada propia del libro con hash [hash] en el formato de la copia,
  /// o null si no tiene (o si el libro solo está en los datos pendientes).
  Future<Map<String, Object?>?> portadaDe(String hash) async {
    final filas =
        await (_db.select(_db.libros)..where(
              (l) =>
                  l.hashParcial.equals(hash) &
                  l.rutaPortadaPersonalizada.isNotNull(),
            ))
            .get();
    for (final libro in filas) {
      final portada = await _leerPortada(libro.rutaPortadaPersonalizada);
      if (portada != null) return portada;
    }
    return null;
  }

  /// Hashes de los libros con portada propia.
  Future<Set<String>> hashesConPortada() async {
    final filas =
        await (_db.select(_db.libros)..where(
              (l) =>
                  l.hashParcial.isNotNull() &
                  l.rutaPortadaPersonalizada.isNotNull(),
            ))
            .get();
    return {for (final l in filas) l.hashParcial!};
  }

  /// Un libro por hash: los duplicados se combinan en uno y se añaden los
  /// datos pendientes.
  Future<List<LibroRespaldo>> _librosCombinados(
    MapaBorrados borrados, {
    required bool conPortada,
  }) async {
    final porHash = <String, LibroRespaldo>{};
    for (final libro in (await _cargarLibros(conPortada: conPortada)).values) {
      final otro = porHash[libro.hash];
      // Dos archivos iguales (duplicados) son el mismo libro en la copia.
      porHash[libro.hash] = otro == null
          ? libro
          : combinarLibro(otro, libro, borrados);
    }
    for (final pendiente in await _db.select(_db.datosPendientes).get()) {
      final datos = _leerPendiente(pendiente);
      final otro = porHash[datos.hash];
      porHash[datos.hash] = otro == null
          ? datos
          : combinarLibro(otro, datos, borrados);
    }
    return porHash.values.toList();
  }

  // -------------------------------------------------------------------------
  // Importar

  Future<VistaPreviaRespaldo> vistaPrevia(Respaldo respaldo) async {
    final libros = await (_db.select(
      _db.libros,
    )..where((l) => l.hashParcial.isNotNull())).get();
    final hashes = {for (final l in libros) l.hashParcial};
    final rutas = {for (final l in libros) l.ruta};
    final enDispositivo = respaldo.libros
        .where((l) => hashes.contains(l.hash) || rutas.contains(l.ruta))
        .length;
    return (
      libros: respaldo.libros.length,
      enDispositivo: enDispositivo,
      pendientes: respaldo.libros.length - enDispositivo,
      conAjustes: respaldo.ajustes.length,
    );
  }

  /// Combina [respaldo] con los datos del dispositivo: de cada dato gana el
  /// cambio más reciente. Los libros que no están aquí se guardan como
  /// pendientes. Con [conAjustes], las preferencias de la copia sustituyen
  /// a las actuales. Con [empateGanaEntrante], en un empate gana la copia
  /// (lo usa la sincronización, ver `combinarLibro`).
  Future<ResumenImportacion> importar(
    Respaldo respaldo, {
    required bool conAjustes,
    bool empateGanaEntrante = false,
  }) {
    return _db.transaction(() async {
      final borrados = unirBorrados(await _leerBorrados(), respaldo.borrados);
      await _guardarBorrados(respaldo.borrados);
      await _aplicarColecciones(respaldo.colecciones, borrados);
      await _aplicarCategorias(respaldo.categorias);
      await _aplicarMetas(
        respaldo.metas,
        borrados,
        empateGanaEntrante: empateGanaEntrante,
      );

      final locales = await _cargarLibros(conPortada: false);
      final filas = await (_db.select(
        _db.libros,
      )..where((l) => l.hashParcial.isNotNull())).get();
      final porHash = <String, List<Libro>>{};
      final porRuta = <String, Libro>{};
      for (final libro in filas) {
        porHash.putIfAbsent(libro.hashParcial!, () => []).add(libro);
        porRuta[libro.ruta] = libro;
      }

      var actualizados = 0;
      var pendientes = 0;
      for (final entrante in respaldo.libros) {
        final candidatos = porHash[entrante.hash] ?? [?porRuta[entrante.ruta]];
        if (candidatos.isEmpty) {
          await _guardarPendiente(
            entrante,
            borrados,
            empateGanaEntrante: empateGanaEntrante,
          );
          pendientes++;
          continue;
        }
        final libro = _principal(candidatos);
        final local = locales[libro.id]!;
        final combinado = combinarLibro(
          local,
          entrante,
          borrados,
          empateGanaEntrante: empateGanaEntrante,
        );
        if (await _escribir(libro.id, local, combinado)) actualizados++;
      }

      if (conAjustes) {
        for (final MapEntry(key: clave, value: valor)
            in respaldo.ajustes.entries) {
          if (!clavesAjustesRespaldo.contains(clave)) continue;
          await _db
              .into(_db.preferencias)
              .insertOnConflictUpdate(
                PreferenciasCompanion.insert(clave: clave, valor: valor),
              );
        }
      }
      return (actualizados: actualizados, pendientes: pendientes);
    });
  }

  // -------------------------------------------------------------------------
  // Datos pendientes

  Stream<int> observarPendientes() {
    final cuenta = _db.datosPendientes.hash.count();
    return (_db.selectOnly(_db.datosPendientes)..addColumns([cuenta]))
        .map((fila) => fila.read(cuenta) ?? 0)
        .watchSingle();
  }

  /// Aplica los datos pendientes cuyos libros ya están en el dispositivo
  /// (por ejemplo, tras un escaneo) y los quita de pendientes.
  Future<ResumenImportacion> aplicarPendientes() {
    return _db.transaction(() async {
      final pendientes = await _db.select(_db.datosPendientes).get();
      if (pendientes.isEmpty) return (actualizados: 0, pendientes: 0);
      final filas =
          await (_db.select(_db.libros)..where(
                (l) => l.hashParcial.isIn([for (final p in pendientes) p.hash]),
              ))
              .get();
      if (filas.isEmpty) {
        return (actualizados: 0, pendientes: pendientes.length);
      }

      final borrados = await _leerBorrados();
      final locales = await _cargarLibros(conPortada: false);
      var actualizados = 0;
      for (final pendiente in pendientes) {
        final candidatos = [
          for (final l in filas)
            if (l.hashParcial == pendiente.hash) l,
        ];
        if (candidatos.isEmpty) continue;
        final libro = _principal(candidatos);
        final local = locales[libro.id]!;
        await _escribir(
          libro.id,
          local,
          combinarLibro(local, _leerPendiente(pendiente), borrados),
        );
        await (_db.delete(
          _db.datosPendientes,
        )..where((p) => p.hash.equals(pendiente.hash))).go();
        actualizados++;
      }
      return (
        actualizados: actualizados,
        pendientes: pendientes.length - actualizados,
      );
    });
  }

  Future<int> descartarPendientes() => _db.delete(_db.datosPendientes).go();

  /// De varios archivos iguales (duplicados), el que recibe los datos: los
  /// períodos y anotaciones tienen un uuid único y solo pueden estar en
  /// uno. Se prefiere el disponible, no quitado y leído más recientemente.
  static Libro _principal(List<Libro> candidatos) {
    int puntos(Libro l) =>
        (l.noDisponibleDesde == null ? 2 : 0) + (l.quitado ? 0 : 1);
    return candidatos.reduce((a, b) {
      final porPuntos = puntos(a).compareTo(puntos(b));
      if (porPuntos != 0) return porPuntos > 0 ? a : b;
      final la = a.ultimaLectura?.millisecondsSinceEpoch ?? 0;
      final lb = b.ultimaLectura?.millisecondsSinceEpoch ?? 0;
      if (la != lb) return la > lb ? a : b;
      return a.id <= b.id ? a : b;
    });
  }

  Future<void> _guardarPendiente(
    LibroRespaldo entrante,
    MapaBorrados borrados, {
    required bool empateGanaEntrante,
  }) async {
    final anterior = await (_db.select(
      _db.datosPendientes,
    )..where((p) => p.hash.equals(entrante.hash))).getSingleOrNull();
    final datos = anterior == null
        ? entrante
        : combinarLibro(
            _leerPendiente(anterior),
            entrante,
            borrados,
            empateGanaEntrante: empateGanaEntrante,
          );
    await _db
        .into(_db.datosPendientes)
        .insertOnConflictUpdate(
          DatosPendientesCompanion.insert(
            hash: entrante.hash,
            datos: jsonEncode(datos.toJson()),
            recibidoMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  LibroRespaldo _leerPendiente(DatoPendiente pendiente) =>
      LibroRespaldo.fromJson(
        (jsonDecode(pendiente.datos) as Map).cast<String, Object?>(),
      );

  // -------------------------------------------------------------------------
  // Leer los datos locales

  /// Datos de cada libro con hash, por id. Unas pocas consultas para toda la
  /// biblioteca en lugar de varias por libro.
  Future<Map<int, LibroRespaldo>> _cargarLibros({
    required bool conPortada,
  }) async {
    final libros = await (_db.select(
      _db.libros,
    )..where((l) => l.hashParcial.isNotNull())).get();

    final progresos = {
      for (final p in await _db.select(_db.progresoLectura).get()) p.libroId: p,
    };
    final periodos = <int, List<PeriodoRespaldo>>{};
    for (final p in await _db.select(_db.periodosLectura).get()) {
      periodos
          .putIfAbsent(p.libroId, () => [])
          .add(
            PeriodoRespaldo(
              uuid: p.uuid,
              inicioMs: p.inicio.millisecondsSinceEpoch,
              finMs: p.fin?.millisecondsSinceEpoch,
              esRelectura: p.esRelectura,
              nota: p.nota,
              actualizadoMs: p.actualizadoMs,
            ),
          );
    }
    final anotaciones = <int, List<AnotacionRespaldo>>{};
    for (final a in await _db.select(_db.anotaciones).get()) {
      anotaciones
          .putIfAbsent(a.libroId, () => [])
          .add(
            AnotacionRespaldo(
              uuid: a.uuid,
              tipo: a.tipo.name,
              localizador: a.localizador,
              texto: a.texto,
              nota: a.nota,
              color: a.color,
              creadaMs: a.creadaEn.millisecondsSinceEpoch,
              actualizadoMs: a.actualizadoMs,
            ),
          );
    }
    final sesiones = <int, List<SesionRespaldo>>{};
    for (final s in await _db.select(_db.sesionesLectura).get()) {
      sesiones
          .putIfAbsent(s.libroId, () => [])
          .add(
            SesionRespaldo(
              uuid: s.uuid,
              inicioMs: s.inicio.millisecondsSinceEpoch,
              segundos: s.segundos,
              unidades: s.unidades,
            ),
          );
    }
    final categorias = <int, List<String>>{};
    final conCategoria = _db.select(_db.librosCategorias).join([
      innerJoin(
        _db.categorias,
        _db.categorias.id.equalsExp(_db.librosCategorias.categoriaId),
      ),
    ]);
    for (final fila in await conCategoria.get()) {
      categorias
          .putIfAbsent(fila.readTable(_db.librosCategorias).libroId, () => [])
          .add(fila.readTable(_db.categorias).nombre);
    }
    final colecciones = <int, List<String>>{};
    final enColeccion = _db.select(_db.librosColecciones).join([
      innerJoin(
        _db.colecciones,
        _db.colecciones.id.equalsExp(_db.librosColecciones.coleccionId),
      ),
    ]);
    for (final fila in await enColeccion.get()) {
      colecciones
          .putIfAbsent(fila.readTable(_db.librosColecciones).libroId, () => [])
          .add(fila.readTable(_db.colecciones).nombre);
    }

    final resultado = <int, LibroRespaldo>{};
    for (final libro in libros) {
      final progreso = progresos[libro.id];
      resultado[libro.id] = LibroRespaldo(
        hash: libro.hashParcial!,
        ruta: libro.ruta,
        nombreArchivo: libro.nombreArchivo,
        titulo: libro.titulo,
        campos: {
          CamposLibro.estado: libro.estado?.name,
          CamposLibro.puntaje: libro.puntaje,
          CamposLibro.favorito: libro.favorito,
          CamposLibro.tituloPersonalizado: libro.tituloPersonalizado,
          CamposLibro.autorPersonalizado: libro.autorPersonalizado,
          CamposLibro.portada: conPortada
              ? await _leerPortada(libro.rutaPortadaPersonalizada)
              : null,
          CamposLibro.numeroPaginas: libro.numeroPaginas,
          CamposLibro.isbn: libro.isbn,
          CamposLibro.ajustesPropios: libro.ajustesPropios,
          CamposLibro.quitado: libro.quitado,
          CamposLibro.categorias: categorias[libro.id] ?? const <String>[],
          CamposLibro.colecciones: colecciones[libro.id] ?? const <String>[],
        },
        marcas: _leerMarcas(libro.marcas),
        ultimaLecturaMs: libro.ultimaLectura?.millisecondsSinceEpoch,
        progreso: progreso == null
            ? null
            : ProgresoRespaldo(
                posicion: progreso.posicion,
                progreso: progreso.progreso,
                actualizadoMs: progreso.actualizadoEn.millisecondsSinceEpoch,
              ),
        periodos: periodos[libro.id] ?? const [],
        anotaciones: anotaciones[libro.id] ?? const [],
        sesiones: sesiones[libro.id] ?? const [],
      );
    }
    return resultado;
  }

  static Map<String, int> _leerMarcas(String json) {
    try {
      final mapa = jsonDecode(json);
      if (mapa is! Map) return {};
      return {
        for (final MapEntry(:key, :value) in mapa.entries)
          if (key is String && value is num) key: value.toInt(),
      };
    } on FormatException {
      return {};
    }
  }

  Future<Map<String, Object?>?> _leerPortada(String? ruta) async {
    if (ruta == null) return null;
    final archivo = File(ruta);
    if (!await archivo.exists()) return null;
    return {
      'jpeg': base64Encode(await archivo.readAsBytes()),
      'web': PortadasPropias.esDeInternet(ruta),
    };
  }

  Future<MapaBorrados> _leerBorrados() async => {
    for (final b in await _db.select(_db.borrados).get())
      (b.tabla, b.clave): b.borradoMs,
  };

  Future<List<ColeccionRespaldo>> _leerColecciones() async => [
    for (final c in await _db.select(_db.colecciones).get())
      ColeccionRespaldo(
        nombre: c.nombre,
        creadaMs: c.creadaEn.millisecondsSinceEpoch,
      ),
  ];

  Future<List<CategoriaRespaldo>> _leerCategorias() async => [
    for (final c in await _db.select(_db.categorias).get())
      CategoriaRespaldo(nombre: c.nombre, origen: c.origen.name),
  ];

  Future<List<MetaRespaldo>> _leerMetas() async => [
    for (final m in await _db.select(_db.metasLectura).get())
      MetaRespaldo(anio: m.anio, meta: m.meta, actualizadoMs: m.actualizadoMs),
  ];

  // -------------------------------------------------------------------------
  // Escribir

  /// Guarda las marcas de borrado de otra copia, quedándose con la más
  /// reciente si ya había una.
  Future<void> _guardarBorrados(MapaBorrados borrados) async {
    for (final MapEntry(key: (tabla, clave), value: ms) in borrados.entries) {
      await _db.customInsert(
        'INSERT INTO borrados (tabla, clave, borrado_ms) VALUES (?, ?, ?) '
        'ON CONFLICT (tabla, clave) DO UPDATE SET '
        'borrado_ms = max(borrado_ms, excluded.borrado_ms)',
        variables: [
          Variable.withString(tabla),
          Variable.withString(clave),
          Variable.withInt(ms),
        ],
        updates: {_db.borrados},
      );
    }
  }

  Future<void> _aplicarColecciones(
    List<ColeccionRespaldo> entrantes,
    MapaBorrados borrados,
  ) async {
    final locales = await _db.select(_db.colecciones).get();
    final combinadas = combinarColecciones(
      await _leerColecciones(),
      entrantes,
      borrados,
      claveNombre,
    );
    final claves = {for (final c in combinadas) claveNombre(c.nombre)};
    for (final local in locales) {
      if (!claves.contains(local.clave)) {
        await (_db.delete(
          _db.colecciones,
        )..where((c) => c.id.equals(local.id))).go();
      }
    }
    for (final c in combinadas) {
      await _db
          .into(_db.colecciones)
          .insert(
            ColeccionesCompanion.insert(
              nombre: c.nombre.trim().replaceAll(RegExp(r'\s+'), ' '),
              clave: claveNombre(c.nombre),
              creadaEn: Value(DateTime.fromMillisecondsSinceEpoch(c.creadaMs)),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Future<void> _aplicarCategorias(List<CategoriaRespaldo> entrantes) async {
    for (final c in entrantes) {
      final clave = claveNombre(c.nombre);
      if (clave.isEmpty) continue;
      await _db
          .into(_db.categorias)
          .insert(
            CategoriasCompanion.insert(
              nombre: c.nombre.trim().replaceAll(RegExp(r'\s+'), ' '),
              clave: clave,
              origen: Value(
                OrigenCategoria.values.asNameMap()[c.origen] ??
                    OrigenCategoria.manual,
              ),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Future<void> _aplicarMetas(
    List<MetaRespaldo> entrantes,
    MapaBorrados borrados, {
    required bool empateGanaEntrante,
  }) async {
    final locales = await _leerMetas();
    final combinadas = combinarMetas(
      locales,
      entrantes,
      borrados,
      empateGanaEntrante: empateGanaEntrante,
    );
    final anios = {for (final m in combinadas) m.anio};
    for (final local in locales) {
      if (!anios.contains(local.anio)) {
        await (_db.delete(
          _db.metasLectura,
        )..where((m) => m.anio.equals(local.anio))).go();
      }
    }
    final porAnio = {for (final m in locales) m.anio: m};
    for (final m in combinadas) {
      if (porAnio[m.anio]?.actualizadoMs == m.actualizadoMs &&
          porAnio[m.anio]?.meta == m.meta) {
        continue;
      }
      await _db
          .into(_db.metasLectura)
          .insertOnConflictUpdate(
            MetasLecturaCompanion.insert(
              anio: Value(m.anio),
              meta: m.meta,
              actualizadoMs: Value(m.actualizadoMs),
            ),
          );
    }
  }

  /// Escribe en el libro [libroId] lo que cambia de [antes] a [despues]
  /// (el resultado de combinar). Devuelve si cambió algo.
  Future<bool> _escribir(
    int libroId,
    LibroRespaldo antes,
    LibroRespaldo despues,
  ) async {
    var cambio = false;
    // También cuenta un valor distinto con la misma marca: datos de antes de
    // la v8 (hora 0) que difieren entre dispositivos. La portada no se lee
    // al combinar (ver datosParaSincronizar), así que solo cuenta su marca.
    final cambiados = {
      for (final campo in CamposLibro.todos)
        if (despues.marca(campo) != antes.marca(campo) ||
            (campo != CamposLibro.portada &&
                !_mismoValor(antes.campos[campo], despues.campos[campo])))
          campo,
    };

    if (cambiados.contains(CamposLibro.categorias)) {
      await (_db.delete(
        _db.librosCategorias,
      )..where((r) => r.libroId.equals(libroId))).go();
      for (final nombre in despues.campos[CamposLibro.categorias]! as List) {
        final categoria = await _categoria(nombre as String);
        if (categoria == null) continue;
        await _db
            .into(_db.librosCategorias)
            .insert(
              LibrosCategoriasCompanion.insert(
                libroId: libroId,
                categoriaId: categoria,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    }
    if (cambiados.contains(CamposLibro.colecciones)) {
      await (_db.delete(
        _db.librosColecciones,
      )..where((r) => r.libroId.equals(libroId))).go();
      for (final nombre in despues.campos[CamposLibro.colecciones]! as List) {
        // Una colección borrada (o que no llegó en el catálogo) se omite.
        final coleccion =
            await (_db.select(_db.colecciones)
                  ..where((c) => c.clave.equals(claveNombre(nombre as String))))
                .getSingleOrNull();
        if (coleccion == null) continue;
        await _db
            .into(_db.librosColecciones)
            .insert(
              LibrosColeccionesCompanion.insert(
                libroId: libroId,
                coleccionId: coleccion.id,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    }

    final ultimaLectura = despues.ultimaLecturaMs;
    final cambiaLectura =
        ultimaLectura != null && ultimaLectura != antes.ultimaLecturaMs;
    if (cambiados.isNotEmpty || cambiaLectura) {
      final c = despues.campos;
      final estado = c[CamposLibro.estado] as String?;
      var portada = const Value<String?>.absent();
      if (cambiados.contains(CamposLibro.portada)) {
        final datos = c[CamposLibro.portada] as Map<String, Object?>?;
        portada = Value(
          datos == null
              ? null
              : await _portadas.guardar(
                  libroId,
                  base64Decode(datos['jpeg']! as String),
                  deInternet: datos['web'] == true,
                ),
        );
      }
      Value<T> si<T>(String campo, T valor) =>
          cambiados.contains(campo) ? Value(valor) : const Value.absent();

      // Los disparadores ponen la hora de ahora (ver disparadores.drift). Las
      // marcas originales se escriben después, en otra sentencia: en la
      // misma, si no cambian (dos datos de antes de la v8, con hora 0), el
      // disparador no las distingue de un cambio del usuario.
      await (_db.update(_db.libros)..where((l) => l.id.equals(libroId))).write(
        LibrosCompanion(
          estado: si(
            CamposLibro.estado,
            estado == null ? null : EstadoLectura.values.asNameMap()[estado],
          ),
          puntaje: si(CamposLibro.puntaje, c[CamposLibro.puntaje] as double?),
          favorito: si(CamposLibro.favorito, c[CamposLibro.favorito]! as bool),
          tituloPersonalizado: si(
            CamposLibro.tituloPersonalizado,
            c[CamposLibro.tituloPersonalizado] as String?,
          ),
          autorPersonalizado: si(
            CamposLibro.autorPersonalizado,
            c[CamposLibro.autorPersonalizado] as String?,
          ),
          rutaPortadaPersonalizada: portada,
          numeroPaginas: si(
            CamposLibro.numeroPaginas,
            c[CamposLibro.numeroPaginas] as int?,
          ),
          isbn: si(CamposLibro.isbn, c[CamposLibro.isbn] as String?),
          ajustesPropios: si(
            CamposLibro.ajustesPropios,
            c[CamposLibro.ajustesPropios] as String?,
          ),
          quitado: si(CamposLibro.quitado, c[CamposLibro.quitado]! as bool),
          ultimaLectura: cambiaLectura
              ? Value(DateTime.fromMillisecondsSinceEpoch(ultimaLectura))
              : const Value.absent(),
        ),
      );
      if (cambiados.isNotEmpty) {
        await (_db.update(_db.libros)..where((l) => l.id.equals(libroId)))
            .write(LibrosCompanion(marcas: Value(jsonEncode(despues.marcas))));
      }
      cambio = true;
    }

    final progreso = despues.progreso;
    if (progreso != null &&
        progreso.actualizadoMs != antes.progreso?.actualizadoMs) {
      await _db
          .into(_db.progresoLectura)
          .insertOnConflictUpdate(
            ProgresoLecturaCompanion.insert(
              libroId: Value(libroId),
              posicion: progreso.posicion,
              progreso: Value(progreso.progreso),
              actualizadoEn: Value(
                DateTime.fromMillisecondsSinceEpoch(progreso.actualizadoMs),
              ),
            ),
          );
      cambio = true;
    }

    if (await _escribirPeriodos(libroId, antes.periodos, despues.periodos)) {
      cambio = true;
    }
    if (await _escribirAnotaciones(
      libroId,
      antes.anotaciones,
      despues.anotaciones,
    )) {
      cambio = true;
    }
    if (await _escribirSesiones(libroId, antes.sesiones, despues.sesiones)) {
      cambio = true;
    }
    return cambio;
  }

  /// Dos valores de un dato del libro son el mismo. Las listas (categorías,
  /// colecciones) se comparan por la clave de cada nombre, sin orden.
  static bool _mismoValor(Object? a, Object? b) {
    if (a is List && b is List) {
      Set<String> claves(List lista) => {
        for (final nombre in lista) claveNombre(nombre as String),
      };
      final ca = claves(a);
      final cb = claves(b);
      return ca.length == cb.length && ca.containsAll(cb);
    }
    return a == b;
  }

  Future<int?> _categoria(String nombre) async {
    final clave = claveNombre(nombre);
    if (clave.isEmpty) return null;
    await _db
        .into(_db.categorias)
        .insert(
          CategoriasCompanion.insert(
            nombre: nombre.trim().replaceAll(RegExp(r'\s+'), ' '),
            clave: clave,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final categoria = await (_db.select(
      _db.categorias,
    )..where((c) => c.clave.equals(clave))).getSingle();
    return categoria.id;
  }

  /// Primero se borra, luego se edita y al final se inserta: así nunca hay
  /// dos períodos abiertos a la vez (lo impide un índice único).
  Future<bool> _escribirPeriodos(
    int libroId,
    List<PeriodoRespaldo> antes,
    List<PeriodoRespaldo> despues,
  ) async {
    final previos = {for (final p in antes) p.uuid: p};
    final nuevos = {for (final p in despues) p.uuid: p};
    var cambio = false;
    for (final uuid in previos.keys) {
      if (nuevos.containsKey(uuid)) continue;
      await (_db.delete(
        _db.periodosLectura,
      )..where((p) => p.uuid.equals(uuid))).go();
      cambio = true;
    }
    final insertar = <PeriodoRespaldo>[];
    for (final p in despues) {
      final previo = previos[p.uuid];
      if (previo == null) {
        insertar.add(p);
      } else if (previo.actualizadoMs != p.actualizadoMs) {
        await (_db.update(
          _db.periodosLectura,
        )..where((f) => f.uuid.equals(p.uuid))).write(_periodo(libroId, p));
        cambio = true;
      }
    }
    for (final p in insertar) {
      // Si choca (el uuid ya está en otro libro), se omite en vez de
      // abortar toda la importación.
      await _db
          .into(_db.periodosLectura)
          .insert(_periodo(libroId, p), mode: InsertMode.insertOrIgnore);
      cambio = true;
    }
    return cambio;
  }

  static PeriodosLecturaCompanion _periodo(int libroId, PeriodoRespaldo p) =>
      PeriodosLecturaCompanion(
        libroId: Value(libroId),
        inicio: Value(DateTime.fromMillisecondsSinceEpoch(p.inicioMs)),
        fin: Value(
          p.finMs == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(p.finMs!),
        ),
        esRelectura: Value(p.esRelectura),
        nota: Value(p.nota),
        uuid: Value(p.uuid),
        actualizadoMs: Value(p.actualizadoMs),
      );

  Future<bool> _escribirAnotaciones(
    int libroId,
    List<AnotacionRespaldo> antes,
    List<AnotacionRespaldo> despues,
  ) async {
    final previas = {for (final a in antes) a.uuid: a};
    final nuevas = {for (final a in despues) a.uuid};
    var cambio = false;
    for (final uuid in previas.keys) {
      if (nuevas.contains(uuid)) continue;
      await (_db.delete(
        _db.anotaciones,
      )..where((a) => a.uuid.equals(uuid))).go();
      cambio = true;
    }
    for (final a in despues) {
      final previa = previas[a.uuid];
      if (previa != null && previa.actualizadoMs == a.actualizadoMs) continue;
      final tipo = TipoAnotacion.values.asNameMap()[a.tipo];
      if (tipo == null) continue;
      final fila = AnotacionesCompanion(
        libroId: Value(libroId),
        tipo: Value(tipo),
        localizador: Value(a.localizador),
        texto: Value(a.texto),
        nota: Value(a.nota),
        color: Value(a.color),
        creadaEn: Value(DateTime.fromMillisecondsSinceEpoch(a.creadaMs)),
        uuid: Value(a.uuid),
        actualizadoMs: Value(a.actualizadoMs),
      );
      if (previa == null) {
        await _db
            .into(_db.anotaciones)
            .insert(fila, mode: InsertMode.insertOrIgnore);
      } else {
        await (_db.update(
          _db.anotaciones,
        )..where((f) => f.uuid.equals(a.uuid))).write(fila);
      }
      cambio = true;
    }
    return cambio;
  }

  Future<bool> _escribirSesiones(
    int libroId,
    List<SesionRespaldo> antes,
    List<SesionRespaldo> despues,
  ) async {
    final previas = {for (final s in antes) s.uuid: s};
    var cambio = false;
    for (final s in despues) {
      final previa = previas[s.uuid];
      if (previa != null && previa.segundos == s.segundos) continue;
      final fila = SesionesLecturaCompanion(
        libroId: Value(libroId),
        inicio: Value(DateTime.fromMillisecondsSinceEpoch(s.inicioMs)),
        segundos: Value(s.segundos),
        unidades: Value(s.unidades),
        uuid: Value(s.uuid),
      );
      if (previa == null) {
        await _db
            .into(_db.sesionesLectura)
            .insert(fila, mode: InsertMode.insertOrIgnore);
      } else {
        await (_db.update(
          _db.sesionesLectura,
        )..where((f) => f.uuid.equals(s.uuid))).write(fila);
      }
      cambio = true;
    }
    return cambio;
  }
}

final respaldoRepositoryProvider = Provider<RespaldoRepository>(
  (ref) => RespaldoRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(portadasPropiasProvider),
  ),
);

final pendientesRespaldoProvider = StreamProvider<int>(
  (ref) => ref.watch(respaldoRepositoryProvider).observarPendientes(),
);
