// Tests de migración de la base de datos. Los esquemas de cada versión están
// en drift_schemas/ y test/drift/milector/generated/ (los genera
// `dart run drift_dev make-migrations`).
import 'package:book_reader/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;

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

  test('v5 → v6 conserva todo y deduce los períodos de lectura', () async {
    const alta = 1762900000;
    const dia = 86400;

    v5.LibrosData libro(
      int id,
      String estado, {
      int? ultimaLectura,
      bool favorito = false,
    }) => v5.LibrosData(
      id: id,
      ruta: '/sdcard/Books/$id.epub',
      carpeta: '/sdcard/Books',
      nombreArchivo: '$id.epub',
      formato: 'epub',
      tamano: 1000 + id,
      modificadoMs: 1762000000000,
      hashParcial: 'hash$id',
      titulo: 'Libro $id',
      autor: id.isEven ? 'Autora' : null,
      rutaPortada: '/datos/portadas/$id.jpg',
      portadaPendiente: 0,
      anadidoEn: alta,
      ultimaLectura: ultimaLectura,
      ajustesPropios: id == 1 ? '{"tamano":20}' : null,
      estado: estado,
      favorito: favorito ? 1 : 0,
      quitado: 0,
      noDisponibleDesde: id == 7 ? alta + dia : null,
    );

    final librosV5 = [
      // Leyendo con sesiones: desde la primera sesión.
      libro(1, 'leyendo', ultimaLectura: alta + 9 * dia, favorito: true),
      // Leyendo sin sesiones: desde la última apertura.
      libro(2, 'leyendo', ultimaLectura: alta + 4 * dia),
      // Leyendo marcado a mano, nunca abierto: sin período.
      libro(3, 'leyendo'),
      // Terminado con sesiones: de la primera al final de la última.
      libro(4, 'terminado', ultimaLectura: alta + 20 * dia),
      // Terminado sin sesiones: sin período.
      libro(5, 'terminado'),
      // Por leer: sigue por leer y sin período.
      libro(6, 'porLeer'),
      // No disponible y leyendo: también conserva su período.
      libro(7, 'leyendo', ultimaLectura: alta + 2 * dia),
    ];
    final sesiones = [
      v5.SesionesLecturaData(
        id: 1,
        libroId: 1,
        inicio: alta + 3 * dia,
        segundos: 600,
        unidades: 5,
      ),
      v5.SesionesLecturaData(
        id: 2,
        libroId: 1,
        inicio: alta + dia,
        segundos: 300,
        unidades: 2,
      ),
      v5.SesionesLecturaData(
        id: 3,
        libroId: 4,
        inicio: alta + 10 * dia,
        segundos: 1200,
        unidades: 30,
      ),
      v5.SesionesLecturaData(
        id: 4,
        libroId: 4,
        inicio: alta + 15 * dia,
        segundos: 1800,
        unidades: 40,
      ),
    ];
    const progresos = [
      v5.ProgresoLecturaData(
        libroId: 1,
        posicion: 'epubcfi(/6/4!/4/2)',
        progreso: 0.25,
        actualizadoEn: alta,
      ),
    ];
    const colecciones = [
      v5.ColeccionesData(id: 1, nombre: 'Novela', creadaEn: alta),
    ];
    const enColecciones = [
      v5.LibrosColeccionesData(libroId: 1, coleccionId: 1),
      v5.LibrosColeccionesData(libroId: 4, coleccionId: 1),
    ];
    const anotaciones = [
      v5.AnotacionesData(
        id: 1,
        libroId: 4,
        tipo: 'subrayado',
        localizador: 'epubcfi(/6/4!/4/2,/1:0,/1:10)',
        texto: 'Érase una vez',
        nota: 'Inicio',
        color: 0xFFFFEB3B,
        creadaEn: alta,
      ),
    ];

    await verificador.testWithDataIntegrity(
      oldVersion: 5,
      newVersion: 6,
      createOld: v5.DatabaseAtV5.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (lote, antigua) {
        lote
          ..insertAll(antigua.libros, librosV5)
          ..insertAll(antigua.sesionesLectura, sesiones)
          ..insertAll(antigua.progresoLectura, progresos)
          ..insertAll(antigua.colecciones, colecciones)
          ..insertAll(antigua.librosColecciones, enColecciones)
          ..insertAll(antigua.anotaciones, anotaciones);
      },
      validateItems: (nueva) async {
        // Los libros, idénticos (estado incluido) y con los datos nuevos
        // vacíos.
        const nuevas = [
          'puntaje',
          'tituloPersonalizado',
          'autorPersonalizado',
          'rutaPortadaPersonalizada',
          'numeroPaginas',
          'isbn',
        ];
        final libros = await nueva.select(nueva.libros).get();
        expect(libros, hasLength(librosV5.length));
        for (final (i, fila) in libros.indexed) {
          final json = fila.toJson();
          for (final clave in nuevas) {
            expect(json.remove(clave), isNull, reason: clave);
          }
          expect(json, librosV5[i].toJson());
        }

        final periodos = await (nueva.select(
          nueva.periodosLectura,
        )..orderBy([(p) => OrderingTerm.asc(p.libroId)])).get();
        expect(
          [
            for (final p in periodos)
              (p.libroId, p.inicio, p.fin, p.esRelectura),
          ],
          [
            (1, alta + dia, null, 0),
            (2, alta + 4 * dia, null, 0),
            (4, alta + 10 * dia, alta + 15 * dia + 1800, 0),
            (7, alta + 2 * dia, null, 0),
          ],
        );

        expect(await nueva.select(nueva.categorias).get(), isEmpty);
        expect(await nueva.select(nueva.metasLectura).get(), isEmpty);

        // El resto, intacto.
        Future<List<Map<String, Object?>>> json(
          TableInfo<Table, DataClass> tabla,
        ) async => [
          for (final fila in await nueva.select(tabla).get()) fila.toJson(),
        ];
        expect(await json(nueva.sesionesLectura), [
          for (final s in sesiones) s.toJson(),
        ]);
        expect(await json(nueva.progresoLectura), [
          for (final p in progresos) p.toJson(),
        ]);
        expect(await json(nueva.colecciones), [
          for (final c in colecciones) c.toJson(),
        ]);
        expect(await json(nueva.librosColecciones), [
          for (final r in enColecciones) r.toJson(),
        ]);
        expect(await json(nueva.anotaciones), [
          for (final a in anotaciones) a.toJson(),
        ]);

        // Los índices de `libros` siguen ahí tras reconstruirla.
        final indices = await nueva
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'index' "
              "AND tbl_name = 'libros' AND name LIKE 'libros_%'",
            )
            .get();
        expect(indices.map((f) => f.read<String>('name')), hasLength(5));

        final rotas = await nueva
            .customSelect('PRAGMA foreign_key_check')
            .get();
        expect(rotas, isEmpty);
      },
    );
  });
}
