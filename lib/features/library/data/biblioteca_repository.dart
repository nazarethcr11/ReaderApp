import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import 'escaner/modelos_escaneo.dart';

/// Colección junto con el número de libros que contiene.
typedef ColeccionConTotal = ({Coleccion coleccion, int total});

/// Acceso a los libros y colecciones guardados en la base de datos.
class BibliotecaRepository {
  BibliotecaRepository(this._db);

  final AppDatabase _db;

  // ------------------------------------------------------------- Lectura

  /// Libros visibles: ni quitados por el usuario ni no disponibles.
  Expression<bool> _visible($LibrosTable l) =>
      l.quitado.equals(false) & l.noDisponibleDesde.isNull();

  Stream<List<Libro>> observarLibros() {
    return (_db.select(_db.libros)..where(_visible)).watch();
  }

  /// Libros cuyo archivo no encontró el último escaneo, del más reciente al
  /// más antiguo.
  Stream<List<Libro>> observarNoDisponibles() {
    return (_db.select(_db.libros)
          ..where((l) => l.noDisponibleDesde.isNotNull())
          ..orderBy([(l) => OrderingTerm.desc(l.noDisponibleDesde)]))
        .watch();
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
          (l) =>
              l.hashParcial.equals(hash) &
              l.id.equals(libro.id).not() &
              l.noDisponibleDesde.isNull(),
        ))
        .get();
  }

  // ------------------------------------------------------------- Escaneo

  /// Huella (tamaño y fecha) de todos los archivos registrados, incluidos
  /// los quitados y los no disponibles, para que el escáner no los
  /// reprocese; y las rutas de los no disponibles.
  Future<({Map<String, HuellaArchivo> huellas, Set<String> noDisponibles})>
  archivosConocidos() async {
    final filas = await _db.select(_db.libros).get();
    return (
      huellas: {for (final l in filas) l.ruta: (l.tamano, l.modificadoMs)},
      noDisponibles: {
        for (final l in filas)
          if (l.noDisponibleDesde != null) l.ruta,
      },
    );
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
              // Si estaba no disponible, ha vuelto (aunque modificado).
              noDisponibleDesde: const Value(null),
            ),
            target: [_db.libros.ruta],
          ),
        );
      }
    });
  }

  /// Aplica el resultado de un escaneo terminado sin errores: los
  /// [desaparecidos] pasan a no disponibles (con [fecha]) y los
  /// [reaparecidos] vuelven a la biblioteca. No se borra nada.
  Future<void> aplicarDisponibilidad({
    required List<String> desaparecidos,
    required List<String> reaparecidos,
    DateTime? fecha,
  }) {
    final cuando = fecha ?? DateTime.now();
    return _db.transaction(() async {
      // Por tandas: SQLite limita el número de parámetros por consulta.
      for (final tanda in _tandas(desaparecidos)) {
        await (_db.update(_db.libros)
              ..where((l) => l.ruta.isIn(tanda) & l.noDisponibleDesde.isNull()))
            .write(LibrosCompanion(noDisponibleDesde: Value(cuando)));
      }
      for (final tanda in _tandas(reaparecidos)) {
        await (_db.update(_db.libros)..where((l) => l.ruta.isIn(tanda))).write(
          const LibrosCompanion(noDisponibleDesde: Value(null)),
        );
      }
    });
  }

  static Iterable<List<String>> _tandas(List<String> rutas) sync* {
    for (var i = 0; i < rutas.length; i += 500) {
      yield rutas.sublist(i, i + 500 < rutas.length ? i + 500 : rutas.length);
    }
  }

  /// Borra un libro no disponible con todo su historial (progreso,
  /// anotaciones, sesiones y colecciones, en cascada).
  Future<void> purgarNoDisponible(int id) {
    return (_db.delete(
      _db.libros,
    )..where((l) => l.id.equals(id) & l.noDisponibleDesde.isNotNull())).go();
  }

  /// Borra todos los libros no disponibles. Devuelve cuántos.
  Future<int> purgarNoDisponibles() {
    return (_db.delete(
      _db.libros,
    )..where((l) => l.noDisponibleDesde.isNotNull())).go();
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

  /// Portadas que no se deben borrar al limpiar la caché: las extraídas y
  /// las elegidas por el usuario.
  Future<Set<String>> portadasEnUso() async {
    final extraida = _db.libros.rutaPortada;
    final propia = _db.libros.rutaPortadaPersonalizada;
    final consulta = _db.selectOnly(_db.libros)
      ..addColumns([extraida, propia])
      ..where(extraida.isNotNull() | propia.isNotNull());
    final filas = await consulta.get();
    return {
      for (final f in filas) ...[?f.read(extraida), ?f.read(propia)],
    };
  }

  // ------------------------------------------------------ Acciones libro

  Future<void> _actualizar(int id, LibrosCompanion cambios) {
    return (_db.update(
      _db.libros,
    )..where((l) => l.id.equals(id))).write(cambios);
  }

  Future<void> cambiarFavorito(int id, bool favorito) =>
      _actualizar(id, LibrosCompanion(favorito: Value(favorito)));

  // El estado de lectura no se cambia aquí: pasa por ServicioEstadoLectura
  // (features/seguimiento), que mantiene los períodos de lectura.

  /// Guarda los datos corregidos a mano. Un texto vacío vuelve al dato del
  /// archivo. Solo cambia lo que se pasa.
  Future<void> guardarPersonalizacion(
    int id, {
    Value<String?> titulo = const Value.absent(),
    Value<String?> autor = const Value.absent(),
    Value<String?> rutaPortada = const Value.absent(),
    Value<int?> numeroPaginas = const Value.absent(),
    Value<String?> isbn = const Value.absent(),
  }) {
    Value<String?> limpio(Value<String?> valor) {
      if (!valor.present) return valor;
      final texto = valor.value?.trim();
      return Value(texto == null || texto.isEmpty ? null : texto);
    }

    return _actualizar(
      id,
      LibrosCompanion(
        tituloPersonalizado: limpio(titulo),
        autorPersonalizado: limpio(autor),
        rutaPortadaPersonalizada: limpio(rutaPortada),
        numeroPaginas: numeroPaginas,
        isbn: limpio(isbn),
      ),
    );
  }

  Future<Libro?> obtenerLibro(int id) {
    return (_db.select(
      _db.libros,
    )..where((l) => l.id.equals(id))).getSingleOrNull();
  }

  /// Anota la hora de lectura (al cerrar el lector o pasar a segundo plano).
  /// No se hace con cada página para no recalcular la biblioteca.
  Future<void> anotarUltimaLectura(int id) =>
      _actualizar(id, LibrosCompanion(ultimaLectura: Value(DateTime.now())));

  /// Guarda dónde se quedó la lectura, en `progreso_lectura`. Nunca cambia
  /// el estado: al llegar al final el lector pregunta si se terminó.
  Future<void> guardarProgreso(
    int id, {
    required String posicion,
    required double progreso,
  }) async {
    await _db
        .into(_db.progresoLectura)
        .insertOnConflictUpdate(
          ProgresoLecturaCompanion.insert(
            libroId: Value(id),
            posicion: posicion,
            progreso: Value(progreso),
            actualizadoEn: Value(DateTime.now()),
          ),
        );
  }

  Future<Progreso?> obtenerProgreso(int id) {
    return (_db.select(
      _db.progresoLectura,
    )..where((p) => p.libroId.equals(id))).getSingleOrNull();
  }

  /// Avance (0–1) de cada libro con progreso guardado, por id.
  Stream<Map<int, double>> observarProgresos() {
    final consulta = _db.selectOnly(_db.progresoLectura)
      ..addColumns([_db.progresoLectura.libroId, _db.progresoLectura.progreso]);
    return consulta.watch().map(
      (filas) => {
        for (final f in filas)
          f.read(_db.progresoLectura.libroId)!: f.read(
            _db.progresoLectura.progreso,
          )!,
      },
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
    // Solo cuentan los libros visibles, los mismos que muestra la colección.
    final total = _db.libros.id.count(filter: _visible(_db.libros));
    final consulta =
        _db.select(_db.colecciones).join([
            leftOuterJoin(
              _db.librosColecciones,
              _db.librosColecciones.coleccionId.equalsExp(_db.colecciones.id),
            ),
            leftOuterJoin(
              _db.libros,
              _db.libros.id.equalsExp(_db.librosColecciones.libroId),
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
                _visible(_db.libros),
          )
          // Por el título visible (el personalizado, si lo hay).
          ..orderBy([
            OrderingTerm.asc(
              coalesce([_db.libros.tituloPersonalizado, _db.libros.titulo]),
            ),
          ]);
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

final noDisponiblesProvider = StreamProvider<List<Libro>>(
  (ref) => ref.watch(bibliotecaRepositoryProvider).observarNoDisponibles(),
);

/// Avance de lectura por id de libro. Cada fila de la biblioteca lee solo el
/// suyo, así guardar la posición no recalcula toda la biblioteca.
final progresosProvider = StreamProvider<Map<int, double>>(
  (ref) => ref.watch(bibliotecaRepositoryProvider).observarProgresos(),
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
