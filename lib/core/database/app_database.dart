// Este archivo no debe importar nada de Flutter (ni Riverpod ni
// drift_flutter): `drift_dev make-migrations` lo ejecuta en Dart puro para
// exportar el esquema. La apertura del archivo está en database_provider.dart.
import 'package:drift/drift.dart';

import '../formats/formato_libro.dart';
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

enum EstadoLectura {
  porLeer('Por leer'),
  leyendo('Leyendo'),
  terminado('Terminado');

  const EstadoLectura(this.etiqueta);

  final String etiqueta;
}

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

  TextColumn get estado => textEnum<EstadoLectura>().withDefault(
    Constant(EstadoLectura.porLeer.name),
  )();

  BoolColumn get favorito => boolean().withDefault(const Constant(false))();

  /// El usuario lo quitó de la biblioteca sin borrar el archivo. La fila se
  /// conserva para que el siguiente escaneo no lo vuelva a añadir.
  BoolColumn get quitado => boolean().withDefault(const Constant(false))();

  /// Desde cuándo el escáner no encuentra el archivo en su ruta. Null si está
  /// disponible. A diferencia de [quitado], no lo decide el usuario: la fila
  /// (con su historial) se conserva y se reactiva si el archivo reaparece.
  DateTimeColumn get noDisponibleDesde => dateTime().nullable()();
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

@DataClassName('Coleccion')
class Colecciones extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nombre => text().unique()();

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
}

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
  ],
)
class AppDatabase extends _$AppDatabase {
  /// En la app el ejecutor lo da `abrirBaseDatos()`; en las pruebas, una
  /// base de datos en memoria.
  AppDatabase(super.ejecutor);

  @override
  int get schemaVersion => 5;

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
      await stepByStep(from4To5: _de4a5)(m, desde, hasta);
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
}
