// Tests de migración de la base de datos. Los esquemas de cada versión están
// en drift_schemas/ y test/drift/milector/generated/ (los genera
// `dart run drift_dev make-migrations`).
import 'package:book_reader/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verificador;

  setUpAll(() {
    verificador = SchemaVerifier(GeneratedHelper());
  });

  group('el esquema migrado coincide con el exportado', () {
    const versiones = GeneratedHelper.versions;
    for (final (i, desde) in versiones.indexed) {
      for (final hasta in versiones.skip(i + 1)) {
        test('de v$desde a v$hasta', () async {
          final esquema = await verificador.schemaAt(desde);
          final db = AppDatabase(esquema.newConnection());
          await verificador.migrateAndValidate(db, hasta);
          await db.close();
        });
      }
    }
  });

  test('v4 → v5 conserva libros, progreso, anotaciones, sesiones y '
      'colecciones', () async {
    // Fechas tal como las guarda drift: segundos desde 1970.
    const alta = 1762900000;
    const lectura = 1763000000;

    const carpetas = [
      v4.CarpetasData(
        id: 1,
        uri: 'content://tree/libros',
        nombre: 'Libros',
        anadidaEn: alta,
      ),
    ];
    const preferencias = [v4.PreferenciasData(clave: 'tema', valor: 'oscuro')];
    const librosV4 = [
      v4.LibrosData(
        id: 1,
        ruta: '/sdcard/Books/a.epub',
        carpeta: '/sdcard/Books',
        nombreArchivo: 'a.epub',
        formato: 'epub',
        tamano: 1000,
        modificadoMs: 1762000000000,
        hashParcial: 'abc',
        titulo: 'Libro A',
        autor: 'Autora',
        rutaPortada: '/datos/portadas/abc.jpg',
        portadaPendiente: 0,
        anadidoEn: alta,
        ultimaLectura: lectura,
        posicion: 'epubcfi(/6/4!/4/2)',
        progreso: 0.25,
        ajustesPropios: '{"tamano":20}',
        estado: 'leyendo',
        favorito: 1,
        quitado: 0,
      ),
      // Nunca abierto: no debe aparecer en progreso_lectura.
      v4.LibrosData(
        id: 2,
        ruta: '/sdcard/Books/b.pdf',
        carpeta: '/sdcard/Books',
        nombreArchivo: 'b.pdf',
        formato: 'pdf',
        tamano: 2000,
        modificadoMs: 1762000000000,
        titulo: 'Libro B',
        portadaPendiente: 1,
        anadidoEn: alta,
        progreso: 0,
        estado: 'porLeer',
        favorito: 0,
        quitado: 1,
      ),
    ];
    const colecciones = [
      v4.ColeccionesData(id: 1, nombre: 'Novela', creadaEn: alta),
    ];
    const enColecciones = [
      v4.LibrosColeccionesData(libroId: 1, coleccionId: 1),
      v4.LibrosColeccionesData(libroId: 2, coleccionId: 1),
    ];
    const anotaciones = [
      v4.AnotacionesData(
        id: 1,
        libroId: 1,
        tipo: 'subrayado',
        localizador: 'epubcfi(/6/4!/4/2,/1:0,/1:10)',
        texto: 'Érase una vez',
        nota: 'Inicio',
        color: 0xFFFFEB3B,
        creadaEn: lectura,
      ),
      v4.AnotacionesData(
        id: 2,
        libroId: 1,
        tipo: 'marcador',
        localizador: 'epubcfi(/6/8!/4/2)',
        creadaEn: lectura,
      ),
    ];
    const sesiones = [
      v4.SesionesLecturaData(
        id: 1,
        libroId: 1,
        inicio: lectura,
        segundos: 600,
        unidades: 12,
      ),
    ];

    await verificador.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (lote, antigua) {
        lote
          ..insertAll(antigua.carpetas, carpetas)
          ..insertAll(antigua.preferencias, preferencias)
          ..insertAll(antigua.libros, librosV4)
          ..insertAll(antigua.colecciones, colecciones)
          ..insertAll(antigua.librosColecciones, enColecciones)
          ..insertAll(antigua.anotaciones, anotaciones)
          ..insertAll(antigua.sesionesLectura, sesiones);
      },
      validateItems: (nueva) async {
        expect(await nueva.select(nueva.libros).get(), const [
          v5.LibrosData(
            id: 1,
            ruta: '/sdcard/Books/a.epub',
            carpeta: '/sdcard/Books',
            nombreArchivo: 'a.epub',
            formato: 'epub',
            tamano: 1000,
            modificadoMs: 1762000000000,
            hashParcial: 'abc',
            titulo: 'Libro A',
            autor: 'Autora',
            rutaPortada: '/datos/portadas/abc.jpg',
            portadaPendiente: 0,
            anadidoEn: alta,
            ultimaLectura: lectura,
            ajustesPropios: '{"tamano":20}',
            estado: 'leyendo',
            favorito: 1,
            quitado: 0,
          ),
          v5.LibrosData(
            id: 2,
            ruta: '/sdcard/Books/b.pdf',
            carpeta: '/sdcard/Books',
            nombreArchivo: 'b.pdf',
            formato: 'pdf',
            tamano: 2000,
            modificadoMs: 1762000000000,
            titulo: 'Libro B',
            portadaPendiente: 1,
            anadidoEn: alta,
            estado: 'porLeer',
            favorito: 0,
            quitado: 1,
          ),
        ]);
        expect(await nueva.select(nueva.progresoLectura).get(), const [
          v5.ProgresoLecturaData(
            libroId: 1,
            posicion: 'epubcfi(/6/4!/4/2)',
            progreso: 0.25,
            actualizadoEn: lectura,
          ),
        ]);

        // El resto de tablas, intactas: reconstruir `libros` no debe borrar
        // en cascada nada de lo que cuelga de él.
        expect(
          (await nueva.select(nueva.carpetas).get()).map((c) => c.toJson()),
          carpetas.map((c) => c.toJson()),
        );
        expect(
          (await nueva.select(nueva.preferencias).get()).map((p) => p.toJson()),
          preferencias.map((p) => p.toJson()),
        );
        expect(
          (await nueva.select(nueva.colecciones).get()).map((c) => c.toJson()),
          colecciones.map((c) => c.toJson()),
        );
        expect(
          (await nueva.select(nueva.librosColecciones).get()).map(
            (r) => r.toJson(),
          ),
          enColecciones.map((r) => r.toJson()),
        );
        expect(
          (await nueva.select(nueva.anotaciones).get()).map((a) => a.toJson()),
          anotaciones.map((a) => a.toJson()),
        );
        expect(
          (await nueva.select(nueva.sesionesLectura).get()).map(
            (s) => s.toJson(),
          ),
          sesiones.map((s) => s.toJson()),
        );

        // Ninguna referencia rota tras la reconstrucción.
        final rotas = await nueva
            .customSelect('PRAGMA foreign_key_check')
            .get();
        expect(rotas, isEmpty);
      },
    );
  });
}
