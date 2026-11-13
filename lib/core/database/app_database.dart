import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../formats/formato_libro.dart';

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

  DateTimeColumn get ultimaLectura => dateTime().nullable()();

  /// Última posición de lectura, como localizador del motor de su formato
  /// (en PDF, el número de página). Null si nunca se ha abierto.
  TextColumn get posicion => text().nullable()();

  /// Avance de la lectura, de 0 a 1.
  RealColumn get progreso => real().withDefault(const Constant(0))();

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
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [ejecutor] permite usar una base de datos en memoria en las pruebas.
  AppDatabase([QueryExecutor? ejecutor])
    : super(ejecutor ?? driftDatabase(name: 'milector'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, desde, hasta) async {
      if (desde < 2) {
        // Fase 2: biblioteca y colecciones. La tabla de libros se crea ya
        // con todas sus columnas actuales.
        await m.createTable(libros);
        await m.createTable(colecciones);
        await m.createTable(librosColecciones);
      } else {
        if (desde < 3) {
          // Fase 3: posición de lectura.
          await m.addColumn(libros, libros.posicion);
          await m.addColumn(libros, libros.progreso);
        }
        if (desde < 4) {
          // Fase 7: ajustes de lectura propios de un libro.
          await m.addColumn(libros, libros.ajustesPropios);
        }
      }
      if (desde < 4) {
        // Fase 7: marcadores, subrayados y estadísticas.
        await m.createTable(anotaciones);
        await m.createTable(sesionesLectura);
      }
    },
    beforeOpen: (detalles) async {
      // Necesario para que funcione el borrado en cascada.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
