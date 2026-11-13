import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import 'escaner/modelos_escaneo.dart';

/// Colección junto con el número de libros que contiene.
typedef ColeccionConTotal = ({Coleccion coleccion, int total});

/// Acceso a los libros y colecciones guardados en la base de datos.
class BibliotecaRepository {
  BibliotecaRepository(this._db);

  final AppDatabase _db;

  // ------------------------------------------------------------- Lectura

  /// Libros visibles (sin los que el usuario quitó de la biblioteca).
  Stream<List<Libro>> observarLibros() {
    return (_db.select(
      _db.libros,
    )..where((l) => l.quitado.equals(false))).watch();
  }

  Stream<Libro?> observarLibro(int id) {
    return (_db.select(
      _db.libros,
    )..where((l) => l.id.equals(id))).watchSingleOrNull();
  }

  Stream<int> observarNumQuitados() {
    final total = _db.libros.id.count();
    final consulta = _db.selectOnly(_db.libros)
      ..addColumns([total])
      ..where(_db.libros.quitado.equals(true));
    return consulta.watchSingle().map((fila) => fila.read(total) ?? 0);
  }

  /// Otros archivos con el mismo hash parcial que [libro].
  Future<List<Libro>> copiasDe(Libro libro) {
    final hash = libro.hashParcial;
    if (hash == null) return Future.value(const []);
    return (_db.select(_db.libros)..where(
          (l) => l.hashParcial.equals(hash) & l.id.equals(libro.id).not(),
        ))
        .get();
  }

  // ------------------------------------------------------------- Escaneo

  /// Huella (tamaño y fecha) de todos los archivos registrados, incluidos
  /// los quitados, para que el escáner no los reprocese.
  Future<Map<String, HuellaArchivo>> archivosConocidos() async {
    final filas = await _db.select(_db.libros).get();
    return {for (final l in filas) l.ruta: (l.tamano, l.modificadoMs)};
  }

  /// Inserta libros nuevos y actualiza los modificados. En los modificados
  /// se conservan favorito, estado de lectura, colecciones y fecha de alta.
  Future<void> guardarEscaneados(List<ArchivoEscaneado> archivos) {
    return _db.batch((lote) {
      for (final a in archivos) {
        lote.insert(
          _db.libros,
          LibrosCompanion.insert(
            ruta: a.ruta,
            carpeta: a.carpeta,
            nombreArchivo: a.nombreArchivo,
            formato: a.formato,
            tamano: a.tamano,
            modificadoMs: a.modificadoMs,
            hashParcial: Value(a.hashParcial),
            titulo: a.titulo,
            autor: Value(a.autor),
            rutaPortada: Value(a.rutaPortada),
            portadaPendiente: Value(a.portadaPendiente),
          ),
          onConflict: DoUpdate(
            (_) => LibrosCompanion(
              formato: Value(a.formato),
              tamano: Value(a.tamano),
              modificadoMs: Value(a.modificadoMs),
              hashParcial: Value(a.hashParcial),
              titulo: Value(a.titulo),
              autor: Value(a.autor),
              rutaPortada: Value(a.rutaPortada),
              portadaPendiente: Value(a.portadaPendiente),
            ),
            target: [_db.libros.ruta],
          ),
        );
      }
    });
  }

  Future<void> eliminarRutas(List<String> rutas) async {
    // Por tandas: SQLite limita el número de parámetros por consulta.
    for (var i = 0; i < rutas.length; i += 500) {
      final fin = i + 500 < rutas.length ? i + 500 : rutas.length;
      final tanda = rutas.sublist(i, fin);
      await (_db.delete(_db.libros)..where((l) => l.ruta.isIn(tanda))).go();
    }
  }

  Future<List<Libro>> pdfSinPortada() {
    return (_db.select(
      _db.libros,
    )..where((l) => l.portadaPendiente.equals(true))).get();
  }

  Future<void> guardarPortada(int id, String? rutaPortada) {
    return (_db.update(_db.libros)..where((l) => l.id.equals(id))).write(
      LibrosCompanion(
        rutaPortada: Value(rutaPortada),
        portadaPendiente: const Value(false),
      ),
    );
  }

  Future<Set<String>> portadasEnUso() async {
    final consulta = _db.selectOnly(_db.libros, distinct: true)
      ..addColumns([_db.libros.rutaPortada])
      ..where(_db.libros.rutaPortada.isNotNull());
    final filas = await consulta.get();
    return {for (final f in filas) f.read(_db.libros.rutaPortada)!};
  }

  // ------------------------------------------------------ Acciones libro

  Future<void> _actualizar(int id, LibrosCompanion cambios) {
    return (_db.update(
      _db.libros,
    )..where((l) => l.id.equals(id))).write(cambios);
  }

  Future<void> cambiarFavorito(int id, bool favorito) =>
      _actualizar(id, LibrosCompanion(favorito: Value(favorito)));

  Future<void> cambiarEstado(int id, EstadoLectura estado) =>
      _actualizar(id, LibrosCompanion(estado: Value(estado)));

  /// Al abrir un libro se anota la fecha y, si estaba por leer, pasa a
  /// "Leyendo".
  Future<void> registrarApertura(int id) async {
    await _actualizar(
      id,
      LibrosCompanion(ultimaLectura: Value(DateTime.now())),
    );
    await (_db.update(_db.libros)..where(
          (l) => l.id.equals(id) & l.estado.equalsValue(EstadoLectura.porLeer),
        ))
        .write(const LibrosCompanion(estado: Value(EstadoLectura.leyendo)));
  }

  Future<Libro?> obtenerLibro(int id) {
    return (_db.select(
      _db.libros,
    )..where((l) => l.id.equals(id))).getSingleOrNull();
  }

  /// Guarda dónde se quedó la lectura. Con [terminado] el libro pasa a
  /// "Terminado"; nunca se le quita ese estado desde aquí.
  Future<void> guardarProgreso(
    int id, {
    required String posicion,
    required double progreso,
    bool terminado = false,
  }) {
    return _actualizar(
      id,
      LibrosCompanion(
        posicion: Value(posicion),
        progreso: Value(progreso),
        ultimaLectura: Value(DateTime.now()),
        estado: terminado
            ? const Value(EstadoLectura.terminado)
            : const Value.absent(),
      ),
    );
  }

  /// Guarda los ajustes de lectura propios del libro; null vuelve a los
  /// ajustes globales.
  Future<void> guardarAjustesPropios(int id, String? ajustes) =>
      _actualizar(id, LibrosCompanion(ajustesPropios: Value(ajustes)));

  /// Oculta el libro (o lo restaura) sin tocar el archivo.
  Future<void> cambiarQuitado(int id, bool quitado) =>
      _actualizar(id, LibrosCompanion(quitado: Value(quitado)));

  Future<int> restaurarQuitados() {
    return (_db.update(_db.libros)..where((l) => l.quitado.equals(true))).write(
      const LibrosCompanion(quitado: Value(false)),
    );
  }

  /// Borra el archivo del almacenamiento y su registro.
  /// Lanza [FileSystemException] si el sistema no permite borrarlo.
  Future<void> borrarDelDispositivo(Libro libro) async {
    final archivo = File(libro.ruta);
    if (await archivo.exists()) await archivo.delete();
    await (_db.delete(_db.libros)..where((l) => l.id.equals(libro.id))).go();
  }

  // --------------------------------------------------------- Colecciones

  Stream<List<ColeccionConTotal>> observarColecciones() {
    final total = _db.librosColecciones.libroId.count();
    final consulta =
        _db.select(_db.colecciones).join([
            leftOuterJoin(
              _db.librosColecciones,
              _db.librosColecciones.coleccionId.equalsExp(_db.colecciones.id),
            ),
          ])
          ..addColumns([total])
          ..groupBy([_db.colecciones.id])
          ..orderBy([OrderingTerm.asc(_db.colecciones.nombre)]);
    return consulta.watch().map(
      (filas) => [
        for (final fila in filas)
          (
            coleccion: fila.readTable(_db.colecciones),
            total: fila.read(total) ?? 0,
          ),
      ],
    );
  }

  Stream<Coleccion?> observarColeccion(int id) {
    return (_db.select(
      _db.colecciones,
    )..where((c) => c.id.equals(id))).watchSingleOrNull();
  }

  Stream<List<Libro>> observarLibrosDeColeccion(int coleccionId) {
    final consulta =
        _db.select(_db.libros).join([
            innerJoin(
              _db.librosColecciones,
              _db.librosColecciones.libroId.equalsExp(_db.libros.id),
            ),
          ])
          ..where(
            _db.librosColecciones.coleccionId.equals(coleccionId) &
                _db.libros.quitado.equals(false),
          )
          ..orderBy([OrderingTerm.asc(_db.libros.titulo)]);
    return consulta.watch().map(
      (filas) => [for (final fila in filas) fila.readTable(_db.libros)],
    );
  }

  /// Crea la colección si no existe y devuelve su id.
  Future<int> crearColeccion(String nombre) async {
    await _db
        .into(_db.colecciones)
        .insert(
          ColeccionesCompanion.insert(nombre: nombre),
          mode: InsertMode.insertOrIgnore,
        );
    final coleccion = await (_db.select(
      _db.colecciones,
    )..where((c) => c.nombre.equals(nombre))).getSingle();
    return coleccion.id;
  }

  Future<void> eliminarColeccion(int id) {
    return (_db.delete(_db.colecciones)..where((c) => c.id.equals(id))).go();
  }

  Future<Set<int>> coleccionesDeLibro(int libroId) async {
    final filas = await (_db.select(
      _db.librosColecciones,
    )..where((r) => r.libroId.equals(libroId))).get();
    return {for (final fila in filas) fila.coleccionId};
  }

  Future<void> ponerEnColeccion(int libroId, int coleccionId, bool dentro) {
    if (dentro) {
      return _db
          .into(_db.librosColecciones)
          .insert(
            LibrosColeccionesCompanion.insert(
              libroId: libroId,
              coleccionId: coleccionId,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    return (_db.delete(_db.librosColecciones)..where(
          (r) => r.libroId.equals(libroId) & r.coleccionId.equals(coleccionId),
        ))
        .go();
  }
}

final bibliotecaRepositoryProvider = Provider<BibliotecaRepository>(
  (ref) => BibliotecaRepository(ref.watch(appDatabaseProvider)),
);

final librosProvider = StreamProvider<List<Libro>>(
  (ref) => ref.watch(bibliotecaRepositoryProvider).observarLibros(),
);

final libroProvider = StreamProvider.family<Libro?, int>(
  (ref, id) => ref.watch(bibliotecaRepositoryProvider).observarLibro(id),
);

final numQuitadosProvider = StreamProvider<int>(
  (ref) => ref.watch(bibliotecaRepositoryProvider).observarNumQuitados(),
);

final coleccionesProvider = StreamProvider<List<ColeccionConTotal>>(
  (ref) => ref.watch(bibliotecaRepositoryProvider).observarColecciones(),
);

final coleccionProvider = StreamProvider.family<Coleccion?, int>(
  (ref, id) => ref.watch(bibliotecaRepositoryProvider).observarColeccion(id),
);

final librosDeColeccionProvider = StreamProvider.family<List<Libro>, int>(
  (ref, id) =>
      ref.watch(bibliotecaRepositoryProvider).observarLibrosDeColeccion(id),
);
