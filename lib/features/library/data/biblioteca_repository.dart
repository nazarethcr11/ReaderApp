import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/funciones_sql.dart';
import '../../../core/formats/formato_libro.dart';
import '../../../core/utils/formato.dart';
import '../domain/colecciones_sistema.dart';
import '../domain/consulta_biblioteca.dart';
import 'escaner/modelos_escaneo.dart';

/// Colección junto con el número de libros que contiene.
typedef ColeccionConTotal = ({Coleccion coleccion, int total});

/// Libro de una colección del sistema y, si se terminó, cuándo (fin del
/// último período de lectura).
typedef LibroDeColeccion = ({Libro libro, DateTime? terminadoEn});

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

  // ---------------------------------------------------------- Biblioteca

  /// Texto personalizado si tiene algo, como `LibroVisible`.
  static Expression<String> _conTexto(Expression<String> valor) =>
      valor.trim().nullIf(const Constant(''));

  static Expression<String> _tituloVisible($LibrosTable l) =>
      coalesce([_conTexto(l.tituloPersonalizado), l.titulo]);

  static Expression<String> _autorVisible($LibrosTable l) =>
      coalesce([_conTexto(l.autorPersonalizado), l.autor]);

  /// `normalizar(…)`: sin acentos ni mayúsculas (ver funciones_sql.dart).
  static Expression<String> _normalizar(Expression<String> texto) =>
      FunctionCallExpression<String>(funcionNormalizar, [texto]);

  Expression<bool> _cumple($LibrosTable l, ConsultaBiblioteca consulta) {
    final condiciones = <Expression<bool>>[_visible(l)];

    if (consulta.formatos.isNotEmpty) {
      condiciones.add(l.formato.isInValues(consulta.formatos));
    }

    final rango = consulta.rango;
    if (rango != null) {
      final desde = rango.inicio, hasta = rango.finExclusivo;
      condiciones.add(switch (consulta.campoFecha) {
        CampoFecha.anadido =>
          l.anadidoEn.isBiggerOrEqualValue(desde) &
              l.anadidoEn.isSmallerThanValue(hasta),
        // Un libro nunca abierto (NULL) no cumple ninguna de las dos.
        CampoFecha.ultimoAbierto =>
          l.ultimaLectura.isBiggerOrEqualValue(desde) &
              l.ultimaLectura.isSmallerThanValue(hasta),
        CampoFecha.modificado =>
          l.modificadoMs.isBiggerOrEqualValue(desde.millisecondsSinceEpoch) &
              l.modificadoMs.isSmallerThanValue(hasta.millisecondsSinceEpoch),
      });
    }

    // Busca en título y autor visibles y en el nombre del archivo. `instr`
    // en vez de LIKE: así no hay que escapar % ni _.
    final texto = normalizarBusqueda(consulta.busqueda.trim());
    if (texto.isNotEmpty) {
      final dondeBuscar = _normalizar(
        _tituloVisible(l) +
            const Constant(' ') +
            coalesce([_autorVisible(l), const Constant('')]) +
            const Constant(' ') +
            l.nombreArchivo,
      );
      condiciones.add(
        FunctionCallExpression<int>('instr', [
          dondeBuscar,
          Variable.withString(texto),
        ]).isBiggerThanValue(0),
      );
    }
    return Expression.and(condiciones);
  }

  List<OrderClauseGenerator<$LibrosTable>> _ordenDe(OrdenBiblioteca orden) {
    OrderingTerm porTitulo($LibrosTable l) =>
        OrderingTerm.asc(_normalizar(_tituloVisible(l)));
    return switch (orden) {
      OrdenBiblioteca.nombre => [porTitulo],
      // Los libros sin autor van al final.
      OrdenBiblioteca.autor => [
        (l) => OrderingTerm(
          expression: _normalizar(_autorVisible(l)),
          nulls: NullsOrder.last,
        ),
        porTitulo,
      ],
      OrdenBiblioteca.fechaAnadida => [
        (l) => OrderingTerm.desc(l.anadidoEn),
        porTitulo,
      ],
      // Los nunca abiertos van al final.
      OrdenBiblioteca.ultimoLeido => [
        (l) => OrderingTerm(
          expression: l.ultimaLectura,
          mode: OrderingMode.desc,
          nulls: NullsOrder.last,
        ),
        porTitulo,
      ],
      OrdenBiblioteca.tamano => [(l) => OrderingTerm.desc(l.tamano), porTitulo],
    };
  }

  /// La consulta de la Biblioteca; aparte para poder ver su plan en los
  /// tests.
  @visibleForTesting
  SimpleSelectStatement<$LibrosTable, Libro> consultaBiblioteca(
    ConsultaBiblioteca consulta,
  ) {
    return _db.select(_db.libros)
      ..where((l) => _cumple(l, consulta))
      ..orderBy(_ordenDe(consulta.orden));
  }

  /// Libros visibles que cumplen [consulta], ya ordenados.
  Stream<List<Libro>> observarBiblioteca(ConsultaBiblioteca consulta) =>
      consultaBiblioteca(consulta).watch();

  /// Cuántos libros visibles hay de cada formato (solo los presentes).
  Stream<Map<FormatoLibro, int>> observarConteoFormatos() {
    final libros = _db.libros;
    final total = libros.id.count();
    final consulta = _db.selectOnly(libros)
      ..addColumns([libros.formato, total])
      ..where(_visible(libros))
      ..groupBy([libros.formato]);
    return consulta.watch().map(
      (filas) => {
        for (final fila in filas)
          fila.readWithConverter(libros.formato)!: fila.read(total) ?? 0,
      },
    );
  }

  /// Hashes parciales que comparten dos o más libros visibles.
  Stream<Set<String>> observarHashesDuplicados() {
    final libros = _db.libros;
    final hash = libros.hashParcial;
    final consulta = _db.selectOnly(libros)
      ..addColumns([hash])
      ..where(_visible(libros) & hash.isNotNull())
      ..groupBy([hash], having: libros.id.count().isBiggerThanValue(1));
    return consulta.watch().map(
      (filas) => {for (final fila in filas) fila.read(hash)!},
    );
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

  /// El libro registrado con esa ruta (incluidos quitados y no disponibles).
  Future<Libro?> libroPorRuta(String ruta) {
    return (_db.select(
      _db.libros,
    )..where((l) => l.ruta.equals(ruta))).getSingleOrNull();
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
          // Por la clave: sin distinguir mayúsculas.
          ..orderBy([OrderingTerm.asc(_db.colecciones.clave)]);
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
            OrderingTerm.asc(_normalizar(_tituloVisible(_db.libros))),
          ]);
    return consulta.watch().map(
      (filas) => [for (final fila in filas) fila.readTable(_db.libros)],
    );
  }

  /// Libros visibles de una colección del sistema, lo abierto más
  /// recientemente primero; los nunca abiertos al final, del añadido más
  /// reciente al más antiguo. [LibroDeColeccion.terminadoEn] es el fin del
  /// último período de lectura cerrado.
  Stream<List<LibroDeColeccion>> observarColeccionSistema(
    ColeccionSistema coleccion,
  ) {
    final libros = _db.libros, periodos = _db.periodosLectura;
    final terminadoEn = periodos.fin.max();
    final enColeccion = switch (coleccion) {
      ColeccionSistema.leyendo => libros.estado.equalsValue(
        EstadoLectura.leyendo,
      ),
      ColeccionSistema.porLeer => libros.estado.equalsValue(
        EstadoLectura.porLeer,
      ),
      ColeccionSistema.terminados => libros.estado.equalsValue(
        EstadoLectura.terminado,
      ),
      ColeccionSistema.favoritos => libros.favorito.equals(true),
    };
    // El join con los períodos hace además que la consulta se actualice
    // cuando cambian (al terminar un libro).
    final consulta =
        _db.select(libros).join([
            leftOuterJoin(periodos, periodos.libroId.equalsExp(libros.id)),
          ])
          ..addColumns([terminadoEn])
          ..where(_visible(libros) & enColeccion)
          ..groupBy([libros.id])
          ..orderBy([
            OrderingTerm(
              expression: libros.ultimaLectura,
              mode: OrderingMode.desc,
              nulls: NullsOrder.last,
            ),
            OrderingTerm.desc(libros.anadidoEn),
            OrderingTerm.asc(_normalizar(_tituloVisible(libros))),
          ]);
    return consulta.watch().map(
      (filas) => [
        for (final fila in filas)
          (libro: fila.readTable(libros), terminadoEn: fila.read(terminadoEn)),
      ],
    );
  }

  /// Crea la colección y devuelve su id. Si ya hay una con el mismo nombre
  /// sin contar mayúsculas ni espacios sobrantes, no crea nada y devuelve
  /// esa (`nueva: false`). Lanza [NombreColeccionReservado] con el nombre
  /// de una colección del sistema.
  Future<({int id, String nombre, bool nueva})> crearColeccion(
    String nombre,
  ) async {
    final reservada = ColeccionSistema.conNombre(nombre);
    if (reservada != null) throw NombreColeccionReservado(reservada);

    final limpio = nombre.trim().replaceAll(RegExp(r'\s+'), ' ');
    final clave = claveNombre(limpio);
    return _db.transaction(() async {
      final existente = await (_db.select(
        _db.colecciones,
      )..where((c) => c.clave.equals(clave))).getSingleOrNull();
      if (existente != null) {
        return (id: existente.id, nombre: existente.nombre, nueva: false);
      }
      final id = await _db
          .into(_db.colecciones)
          .insert(ColeccionesCompanion.insert(nombre: limpio, clave: clave));
      return (id: id, nombre: limpio, nueva: true);
    });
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

/// Libros visibles por formato; su suma es el total de la biblioteca.
final conteoFormatosProvider = StreamProvider<Map<FormatoLibro, int>>(
  (ref) => ref.watch(bibliotecaRepositoryProvider).observarConteoFormatos(),
);

/// Hashes parciales repetidos, para marcar los duplicados.
final duplicadosProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(bibliotecaRepositoryProvider).observarHashesDuplicados(),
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

final librosDeSistemaProvider =
    StreamProvider.family<List<LibroDeColeccion>, ColeccionSistema>(
      (ref, coleccion) => ref
          .watch(bibliotecaRepositoryProvider)
          .observarColeccionSistema(coleccion),
    );

final librosDeColeccionProvider = StreamProvider.family<List<Libro>, int>(
  (ref, id) =>
      ref.watch(bibliotecaRepositoryProvider).observarLibrosDeColeccion(id),
);
