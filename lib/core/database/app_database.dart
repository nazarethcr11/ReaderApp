// Este archivo no debe importar nada de Flutter (ni Riverpod ni
// drift_flutter): `drift_dev make-migrations` lo ejecuta en Dart puro para
// exportar el esquema. La apertura del archivo está en database_provider.dart.
import 'package:drift/drift.dart';

import '../formats/formato_libro.dart';
import '../utils/formato.dart';
import 'app_database.steps.dart';

part 'app_database.g.dart';

/// Carpetas que el usuario añadió con el selector del sistema (SAF).
@DataClassName('Carpeta')
class Carpetas extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// URI de árbol (content://…) con permiso de lectura persistente.
  TextColumn get uri => text().unique()();

  TextColumn get nombre => text()();

  DateTimeColumn get anadidaEn => dateTime().withDefault(currentDateAndTime)();
}

/// Ajustes simples en formato clave-valor.
@DataClassName('Preferencia')
class Preferencias extends Table {
  TextColumn get clave => text()();

  TextColumn get valor => text()();

  @override
  Set<Column<Object>> get primaryKey => {clave};
}

/// Estado de lectura que elige el usuario. Un libro también puede no tener
/// ninguno (null): así llegan los libros nuevos.
enum EstadoLectura {
  porLeer('Por leer'),
  leyendo('Leyendo'),
  terminado('Terminado');

  const EstadoLectura(this.etiqueta);

  final String etiqueta;
}

/// Texto para mostrar un estado, incluido "sin estado".
String etiquetaEstado(EstadoLectura? estado) =>
    estado?.etiqueta ?? 'Sin estado';

/// Libros encontrados por el escáner.
@DataClassName('Libro')
@TableIndex(name: 'libros_formato', columns: {#formato})
@TableIndex(name: 'libros_estado', columns: {#estado})
@TableIndex(name: 'libros_favorito', columns: {#favorito})
@TableIndex(name: 'libros_anadido_en', columns: {#anadidoEn})
@TableIndex(name: 'libros_ultima_lectura', columns: {#ultimaLectura})
class Libros extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Ruta absoluta del archivo.
  TextColumn get ruta => text().unique()();

  /// Carpeta que contiene el archivo (para la sección "Por carpeta").
  TextColumn get carpeta => text()();

  TextColumn get nombreArchivo => text()();

  /// Formato real, validado con los primeros bytes cuando es posible.
  TextColumn get formato => textEnum<FormatoLibro>()();

  IntColumn get tamano => integer()();

  /// Fecha de modificación en milisegundos. Junto con [tamano] decide si un
  /// archivo cambió desde el último escaneo.
  IntColumn get modificadoMs => integer()();

  /// SHA-1 de los primeros y últimos 64 KB más el tamaño. Dos libros con el
  /// mismo valor se consideran duplicados.
  TextColumn get hashParcial => text().nullable()();

  TextColumn get titulo => text()();

  TextColumn get autor => text().nullable()();

  /// Miniatura JPEG en la caché de portadas.
  TextColumn get rutaPortada => text().nullable()();

  /// PDF cuya portada aún no se ha generado (se hace fuera del Isolate).
  BoolColumn get portadaPendiente =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get anadidoEn => dateTime().withDefault(currentDateAndTime)();

  /// Última vez que se abrió o cerró el lector. No se actualiza con cada
  /// cambio de página (eso va en [ProgresoLectura]) para no recalcular la
  /// biblioteca mientras se lee.
  DateTimeColumn get ultimaLectura => dateTime().nullable()();

  /// Ajustes de lectura propios de este libro, en JSON. Null: usa los
  /// globales.
  TextColumn get ajustesPropios => text().nullable()();

  /// Null: sin estado (los libros recién encontrados). Los cambios pasan por
  /// `ServicioEstadoLectura`, que mantiene los períodos de lectura.
  TextColumn get estado => textEnum<EstadoLectura>().nullable()();

  /// Valoración de 1 a 5 en pasos de 0,25 (los pasos los valida el
  /// servicio); null si no tiene.
  RealColumn get puntaje =>
      // ignore: recursive_getters, así se refiere drift a la propia columna.
      real().nullable().check(puntaje.isBetweenValues(1, 5))();

  /// Datos que el usuario corrige a mano. Tienen prioridad sobre los
  /// leídos del archivo (ver `LibroVisible`); el escáner nunca los toca.
  TextColumn get tituloPersonalizado => text().nullable()();

  TextColumn get autorPersonalizado => text().nullable()();

  TextColumn get rutaPortadaPersonalizada => text().nullable()();

  IntColumn get numeroPaginas => integer().nullable()();

  TextColumn get isbn => text().nullable()();

  BoolColumn get favorito => boolean().withDefault(const Constant(false))();

  /// El usuario lo quitó de la biblioteca sin borrar el archivo. La fila se
  /// conserva para que el siguiente escaneo no lo vuelva a añadir.
  BoolColumn get quitado => boolean().withDefault(const Constant(false))();

  /// Desde cuándo el escáner no encuentra el archivo en su ruta. Null si está
  /// disponible. A diferencia de [quitado], no lo decide el usuario: la fila
  /// (con su historial) se conserva y se reactiva si el archivo reaparece.
  DateTimeColumn get noDisponibleDesde => dateTime().nullable()();

  /// Cuándo cambió por última vez cada dato del usuario, en JSON
  /// (`{"estado": 1763600000000, …}`, milisegundos). Lo mantienen los
  /// disparadores de `disparadores.drift`; el respaldo y la sincronización
  /// lo usan para que gane el cambio más reciente de cada campo. Un campo
  /// sin marca cuenta como 0 (más antiguo que cualquier cambio).
  TextColumn get marcas => text().withDefault(const Constant('{}'))();
}

/// Dónde se quedó la lectura de cada libro. Está fuera de [Libros] porque se
/// escribe cada pocos segundos mientras se lee, y así no se vuelve a calcular
/// la biblioteca con cada página.
@DataClassName('Progreso')
class ProgresoLectura extends Table {
  @override
  String get tableName => 'progreso_lectura';

  IntColumn get libroId =>
      integer().references(Libros, #id, onDelete: KeyAction.cascade)();

  /// Localizador del motor de su formato (en PDF, el número de página).
  TextColumn get posicion => text()();

  /// Avance de la lectura, de 0 a 1.
  RealColumn get progreso => real().withDefault(const Constant(0))();

  DateTimeColumn get actualizadoEn =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {libroId};
}

/// Colecciones creadas por el usuario. Las del sistema (Leyendo, Por
/// leer…) no son filas: salen del estado y del favorito de cada libro.
@DataClassName('Coleccion')
class Colecciones extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nombre => text().unique()();

  /// `claveNombre(nombre)`: hace el nombre único sin distinguir mayúsculas
  /// ("Ciencia" y "ciencia" chocan). Se calcula en Dart porque `lower()` de
  /// SQLite solo entiende ASCII.
  TextColumn get clave => text().unique()();

  DateTimeColumn get creadaEn => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('LibroEnColeccion')
class LibrosColecciones extends Table {
  IntColumn get libroId =>
      integer().references(Libros, #id, onDelete: KeyAction.cascade)();

  IntColumn get coleccionId =>
      integer().references(Colecciones, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {libroId, coleccionId};
}

enum TipoAnotacion { marcador, subrayado }

/// Marcadores y subrayados (con nota opcional) de un libro.
@DataClassName('Anotacion')
class Anotaciones extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get libroId =>
      integer().references(Libros, #id, onDelete: KeyAction.cascade)();

  TextColumn get tipo => textEnum<TipoAnotacion>()();

  /// Localizador del motor: página en PDF, CFI en libros de texto.
  TextColumn get localizador => text()();

  /// Texto subrayado, o descripción del lugar en un marcador.
  TextColumn get texto => text().nullable()();

  TextColumn get nota => text().nullable()();

  /// Color ARGB del subrayado.
  IntColumn get color => integer().nullable()();

  DateTimeColumn get creadaEn => dateTime().withDefault(currentDateAndTime)();

  /// Identidad entre dispositivos (ver [uuidNuevo]).
  TextColumn get uuid => text().unique().withDefault(uuidNuevo)();

  /// Último cambio, en milisegundos. Un disparador lo actualiza en cada
  /// UPDATE que no lo fije él mismo.
  IntColumn get actualizadoMs => integer().withDefault(ahoraMs)();
}

/// Expresión SQL que genera un identificador aleatorio de 32 caracteres
/// hexadecimales. Es el valor por defecto de las columnas `uuid`, así que
/// también vale para los INSERT escritos en SQL.
const uuidNuevo = CustomExpression<String>('lower(hex(randomblob(16)))');

/// Expresión SQL con la hora actual en milisegundos desde 1970 (la misma
/// que usan los disparadores).
const ahoraMs = CustomExpression<int>(
  "CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER)",
);

/// Cada vez que se abre un libro para leer: base de las estadísticas.
@DataClassName('SesionLectura')
class SesionesLectura extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get libroId =>
      integer().references(Libros, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get inicio => dateTime()();

  /// Tiempo con el lector en primer plano.
  IntColumn get segundos => integer()();

  /// Páginas (o ubicaciones) avanzadas durante la sesión.
  IntColumn get unidades => integer()();

  /// Identidad entre dispositivos. Una sesión solo crece mientras se lee:
  /// al combinar dos copias se queda la de más segundos.
  TextColumn get uuid => text().unique().withDefault(uuidNuevo)();
}

/// Cada vez que se lee un libro de principio a fin (o se deja): desde que
/// pasa a "Leyendo" hasta que se termina. Un libro releído tiene varios.
@DataClassName('PeriodoLectura')
@TableIndex(name: 'periodos_lectura_libro', columns: {#libroId})
// Como mucho un período abierto por libro, garantizado por SQLite.
@TableIndex.sql(
  'CREATE UNIQUE INDEX periodos_lectura_abierto '
  'ON periodos_lectura (libro_id) WHERE fin IS NULL',
)
class PeriodosLectura extends Table {
  @override
  String get tableName => 'periodos_lectura';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get libroId =>
      integer().references(Libros, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get inicio => dateTime()();

  /// Null mientras se está leyendo.
  DateTimeColumn get fin =>
      // ignore: recursive_getters, así se refiere drift a la propia columna.
      dateTime().nullable().check(fin.isBiggerOrEqual(inicio))();

  BoolColumn get esRelectura => boolean().withDefault(const Constant(false))();

  TextColumn get nota => text().nullable()();

  /// Identidad entre dispositivos (ver [uuidNuevo]).
  TextColumn get uuid => text().unique().withDefault(uuidNuevo)();

  /// Último cambio, en milisegundos (lo mantiene un disparador).
  IntColumn get actualizadoMs => integer().withDefault(ahoraMs)();
}

/// De dónde salió una categoría.
enum OrigenCategoria { manual, openlibrary, googlebooks }

/// Géneros o temas de los libros.
@DataClassName('Categoria')
class Categorias extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Tal como se muestra.
  TextColumn get nombre => text()();

  /// Nombre normalizado (`claveCategoria`) que hace únicas las categorías
  /// sin distinguir mayúsculas. Se calcula en Dart porque `NOCASE` de SQLite
  /// solo entiende ASCII ("Ética" y "ética" serían distintas).
  TextColumn get clave => text().unique()();

  TextColumn get origen => textEnum<OrigenCategoria>().withDefault(
    Constant(OrigenCategoria.manual.name),
  )();
}

@DataClassName('LibroEnCategoria')
class LibrosCategorias extends Table {
  @override
  String get tableName => 'libros_categorias';

  IntColumn get libroId =>
      integer().references(Libros, #id, onDelete: KeyAction.cascade)();

  IntColumn get categoriaId =>
      integer().references(Categorias, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {libroId, categoriaId};
}

/// Cuántos libros quiere terminar el usuario cada año.
@DataClassName('MetaLectura')
class MetasLectura extends Table {
  @override
  String get tableName => 'metas_lectura';

  /// Año natural (Dart no admite la ñ en los nombres).
  IntColumn get anio => integer()();

  // ignore: recursive_getters, así se refiere drift a la propia columna.
  IntColumn get meta => integer().check(meta.isBiggerThanValue(0))();

  /// Último cambio, en milisegundos. Lo escribe `MetasRepository`.
  IntColumn get actualizadoMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {anio};
}

/// Cosas borradas por el usuario, para que el borrado gane a una copia más
/// antigua al importar un respaldo o sincronizar. Las escriben los
/// disparadores de `disparadores.drift`.
///
/// [tabla]: `periodos`, `anotaciones`, `colecciones` o `metas`; [clave]: el
/// uuid, la clave del nombre o el año.
@DataClassName('Borrado')
class Borrados extends Table {
  TextColumn get tabla => text()();

  TextColumn get clave => text()();

  /// Cuándo se borró, en milisegundos.
  IntColumn get borradoMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {tabla, clave};
}

/// Datos de libros que llegaron de un respaldo (o de otro dispositivo) y
/// que aún no están en este: se aplican cuando el escáner encuentra un
/// archivo con el mismo [hash].
@DataClassName('DatoPendiente')
class DatosPendientes extends Table {
  @override
  String get tableName => 'datos_pendientes';

  /// `libros.hash_parcial` del libro.
  TextColumn get hash => text()();

  /// Los datos del libro en el formato del respaldo (JSON).
  TextColumn get datos => text()();

  IntColumn get recibidoMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {hash};
}

/// Base de datos local de MiLector.
///
/// Tras cambiar las tablas hay que regenerar el código con
/// `dart run build_runner build`, subir [schemaVersion] y añadir el paso
/// correspondiente en `onUpgrade`.
@DriftDatabase(
  tables: [
    Carpetas,
    Preferencias,
    Libros,
    Colecciones,
    LibrosColecciones,
    Anotaciones,
    SesionesLectura,
    ProgresoLectura,
    PeriodosLectura,
    Categorias,
    LibrosCategorias,
    MetasLectura,
    Borrados,
    DatosPendientes,
  ],
  include: {'disparadores.drift'},
)
class AppDatabase extends _$AppDatabase {
  /// En la app el ejecutor lo da `abrirBaseDatos()`; en las pruebas, una
  /// base de datos en memoria.
  AppDatabase(super.ejecutor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, desde, hasta) async {
      // Las claves foráneas siguen desactivadas aquí (se activan en
      // beforeOpen): reconstruir `libros` no borra en cascada su historial.
      if (desde < 2) {
        // Antes de la Fase 2 solo existían carpetas y preferencias: se crea
        // todo lo demás directamente en su forma actual.
        const existentes = {'carpetas', 'preferencias'};
        for (final entidad in allSchemaEntities) {
          if (!existentes.contains(entidad.entityName)) {
            await m.create(entidad);
          }
        }
        return;
      }
      if (desde < 4) {
        await _hastaV4(desde);
        desde = 4;
      }
      await stepByStep(
        from4To5: _de4a5,
        from5To6: _de5a6,
        from6To7: _de6a7,
        from7To8: _de7a8,
      )(m, desde, hasta);
    },
    beforeOpen: (detalles) async {
      // Necesario para que funcione el borrado en cascada.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Pasos antiguos (Fases 3 y 7) desde la v2 o v3. Se escriben en SQL porque
  /// las clases de las tablas ya tienen la forma de la última versión.
  Future<void> _hastaV4(int desde) async {
    if (desde < 3) {
      await customStatement('ALTER TABLE libros ADD COLUMN posicion TEXT NULL');
      await customStatement(
        'ALTER TABLE libros ADD COLUMN progreso REAL NOT NULL DEFAULT 0.0',
      );
    }
    await customStatement(
      'ALTER TABLE libros ADD COLUMN ajustes_propios TEXT NULL',
    );
    // Anotaciones y sesiones no han cambiado desde la v4.
    await customStatement(
      'CREATE TABLE IF NOT EXISTS anotaciones ('
      'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      'libro_id INTEGER NOT NULL REFERENCES libros (id) ON DELETE CASCADE, '
      'tipo TEXT NOT NULL, localizador TEXT NOT NULL, texto TEXT NULL, '
      'nota TEXT NULL, color INTEGER NULL, '
      "creada_en INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)))",
    );
    await customStatement(
      'CREATE TABLE IF NOT EXISTS sesiones_lectura ('
      'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      'libro_id INTEGER NOT NULL REFERENCES libros (id) ON DELETE CASCADE, '
      'inicio INTEGER NOT NULL, segundos INTEGER NOT NULL, '
      'unidades INTEGER NOT NULL)',
    );
  }

  /// v5: progreso en su propia tabla, libros no disponibles e índices.
  Future<void> _de4a5(Migrator m, Schema5 esquema) async {
    await m.createTable(esquema.progresoLectura);
    await customStatement(
      'INSERT INTO progreso_lectura '
      '(libro_id, posicion, progreso, actualizado_en) '
      'SELECT id, posicion, progreso, COALESCE(ultima_lectura, anadido_en) '
      'FROM libros WHERE posicion IS NOT NULL',
    );
    // Reconstruye `libros` sin posicion ni progreso y con la columna nueva.
    await m.alterTable(
      TableMigration(
        esquema.libros,
        newColumns: [esquema.libros.noDisponibleDesde],
      ),
    );
    for (final indice in [
      esquema.librosFormato,
      esquema.librosEstado,
      esquema.librosFavorito,
      esquema.librosAnadidoEn,
      esquema.librosUltimaLectura,
    ]) {
      await m.createIndex(indice);
    }
  }

  /// v6: puntaje y datos personalizados, `estado` admite "sin estado",
  /// períodos de lectura, categorías y metas anuales.
  Future<void> _de5a6(Migrator m, Schema6 esquema) async {
    final libros = esquema.libros;
    // Reconstruye `libros` (cambia la nulabilidad de `estado`); copia los
    // estados tal cual y vuelve a crear sus índices.
    await m.alterTable(
      TableMigration(
        libros,
        newColumns: [
          libros.puntaje,
          libros.tituloPersonalizado,
          libros.autorPersonalizado,
          libros.rutaPortadaPersonalizada,
          libros.numeroPaginas,
          libros.isbn,
        ],
      ),
    );
    await m.createTable(esquema.periodosLectura);
    await m.createIndex(esquema.periodosLecturaLibro);
    await m.createIndex(esquema.periodosLecturaAbierto);
    await m.createTable(esquema.categorias);
    await m.createTable(esquema.librosCategorias);
    await m.createTable(esquema.metasLectura);

    // Períodos deducidos del historial. No se inventan fechas: un libro sin
    // datos se queda sin período.
    // "Leyendo": abierto desde la primera sesión o, si no hay, desde la
    // última apertura.
    await customStatement(
      'INSERT INTO periodos_lectura (libro_id, inicio, fin, es_relectura) '
      'SELECT id, inicio, NULL, 0 FROM ('
      '  SELECT l.id, COALESCE('
      '    (SELECT MIN(s.inicio) FROM sesiones_lectura s '
      '     WHERE s.libro_id = l.id), l.ultima_lectura) AS inicio '
      "  FROM libros l WHERE l.estado = 'leyendo'"
      ') WHERE inicio IS NOT NULL',
    );
    // "Terminado" con sesiones: de la primera sesión al final de la última.
    await customStatement(
      'INSERT INTO periodos_lectura (libro_id, inicio, fin, es_relectura) '
      'SELECT s.libro_id, MIN(s.inicio), MAX(s.inicio + s.segundos), 0 '
      'FROM sesiones_lectura s JOIN libros l ON l.id = s.libro_id '
      "WHERE l.estado = 'terminado' GROUP BY s.libro_id",
    );
  }

  /// v7: nombre de colección único sin distinguir mayúsculas (`clave`). Si
  /// dos colecciones chocan, la más antigua conserva el nombre y las demás
  /// se renombran ("ciencia (2)") sin perder libros; el aviso queda en
  /// [claveAvisoColecciones] para que la pantalla Colecciones lo muestre.
  Future<void> _de6a7(Migrator m, Schema7 esquema) async {
    final colecciones = esquema.colecciones;
    // La columna es única: primero una clave provisional distinta por fila
    // (con un carácter que nadie escribe), luego la definitiva.
    await m.alterTable(
      TableMigration(
        colecciones,
        newColumns: [colecciones.clave],
        columnTransformer: {
          colecciones.clave: const CustomExpression<String>("char(1) || id"),
        },
      ),
    );

    final filas = await customSelect(
      'SELECT id, nombre FROM colecciones ORDER BY id',
    ).get();
    // Las claves de todos los nombres originales: un nombre nuevo no puede
    // coincidir con ninguno (tampoco con los de filas que aún no se han
    // tratado).
    final originales = {
      for (final fila in filas) claveNombre(fila.read<String>('nombre')),
    };
    final asignadas = <String>{};
    final renombradas = <String>[];
    for (final fila in filas) {
      final nombre = fila.read<String>('nombre');
      var nuevo = nombre;
      var clave = claveNombre(nombre);
      if (asignadas.contains(clave)) {
        final base = nombre.trim().replaceAll(RegExp(r'\s+'), ' ');
        for (var n = 2; ; n++) {
          nuevo = '$base ($n)';
          clave = claveNombre(nuevo);
          if (!asignadas.contains(clave) && !originales.contains(clave)) break;
        }
        renombradas.add('«$nombre» → «$nuevo»');
      }
      asignadas.add(clave);
      await customUpdate(
        'UPDATE colecciones SET nombre = ?, clave = ? WHERE id = ?',
        variables: [
          Variable.withString(nuevo),
          Variable.withString(clave),
          Variable.withInt(fila.read<int>('id')),
        ],
      );
    }

    if (renombradas.isNotEmpty) {
      await customInsert(
        'INSERT OR REPLACE INTO preferencias (clave, valor) VALUES (?, ?)',
        variables: [
          Variable.withString(claveAvisoColecciones),
          Variable.withString(
            'Había colecciones con el mismo nombre (sin contar mayúsculas) '
            'y se han renombrado: ${renombradas.join(', ')}.',
          ),
        ],
      );
    }
  }

  /// v8: preparación para el respaldo y la sincronización. Marcas de cambio
  /// por campo en `libros`, uuid en períodos, anotaciones y sesiones, hora
  /// de cambio en períodos, anotaciones y metas, marcas de borrado, datos
  /// pendientes y los disparadores que lo mantienen todo.
  ///
  /// Lo que ya existía queda con hora 0: más antiguo que cualquier cambio
  /// que se haga a partir de ahora en cualquier dispositivo.
  Future<void> _de7a8(Migrator m, Schema8 esquema) async {
    await m.addColumn(esquema.libros, esquema.libros.marcas);
    await m.addColumn(esquema.metasLectura, esquema.metasLectura.actualizadoMs);

    // uuid es único y su valor por defecto no es constante: hay que
    // reconstruir las tablas (ALTER TABLE ADD COLUMN no lo admite).
    const uuid = CustomExpression<String>('lower(hex(randomblob(16)))');
    const cero = Constant(0);
    await m.alterTable(
      TableMigration(
        esquema.periodosLectura,
        newColumns: [
          esquema.periodosLectura.uuid,
          esquema.periodosLectura.actualizadoMs,
        ],
        columnTransformer: {
          esquema.periodosLectura.uuid: uuid,
          esquema.periodosLectura.actualizadoMs: cero,
        },
      ),
    );
    await m.alterTable(
      TableMigration(
        esquema.anotaciones,
        newColumns: [
          esquema.anotaciones.uuid,
          esquema.anotaciones.actualizadoMs,
        ],
        columnTransformer: {
          esquema.anotaciones.uuid: uuid,
          esquema.anotaciones.actualizadoMs: cero,
        },
      ),
    );
    await m.alterTable(
      TableMigration(
        esquema.sesionesLectura,
        newColumns: [esquema.sesionesLectura.uuid],
        columnTransformer: {esquema.sesionesLectura.uuid: uuid},
      ),
    );

    await m.createTable(esquema.borrados);
    await m.createTable(esquema.datosPendientes);
    // Los disparadores, al final: usan las columnas nuevas.
    for (final disparador in esquema.entities.whereType<Trigger>()) {
      await m.create(disparador);
    }
  }
}

/// Preferencia con el aviso de la migración v7 cuando renombró colecciones
/// que chocaban. La pantalla Colecciones lo muestra y lo borra.
const claveAvisoColecciones = 'aviso_colecciones_renombradas';
