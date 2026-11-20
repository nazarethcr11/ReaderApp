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
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;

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

  group('v6 → v7 (nombres de colección únicos sin mayúsculas)', () {
    const alta = 1762900000;

    v6.LibrosData libro(int id) => v6.LibrosData(
      id: id,
      ruta: '/sdcard/Books/$id.epub',
      carpeta: '/sdcard/Books',
      nombreArchivo: '$id.epub',
      formato: 'epub',
      tamano: 1000,
      modificadoMs: 1762000000000,
      titulo: 'Libro $id',
      portadaPendiente: 0,
      anadidoEn: alta,
      estado: 'leyendo',
      favorito: 0,
      quitado: 0,
    );

    Future<void> migrar({
      required List<v6.ColeccionesData> colecciones,
      required List<v6.LibrosColeccionesData> enColecciones,
      required Future<void> Function(v7.DatabaseAtV7 nueva) comprobar,
    }) {
      return verificador.testWithDataIntegrity(
        oldVersion: 6,
        newVersion: 7,
        createOld: v6.DatabaseAtV6.new,
        createNew: v7.DatabaseAtV7.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (lote, antigua) {
          lote
            ..insertAll(antigua.libros, [libro(1), libro(2), libro(3)])
            ..insertAll(antigua.colecciones, colecciones)
            ..insertAll(antigua.librosColecciones, enColecciones)
            ..insertAll(antigua.preferencias, const [
              v6.PreferenciasData(clave: 'modo_tema', valor: 'oscuro'),
            ]);
        },
        validateItems: comprobar,
      );
    }

    test('los choques se renombran conservando los libros y dejan un '
        'aviso', () async {
      await migrar(
        colecciones: const [
          v6.ColeccionesData(id: 1, nombre: 'Ciencia', creadaEn: alta),
          v6.ColeccionesData(id: 2, nombre: 'Arte', creadaEn: alta),
          v6.ColeccionesData(id: 3, nombre: 'ciencia', creadaEn: alta),
          v6.ColeccionesData(id: 4, nombre: ' CIENCIA  ', creadaEn: alta),
          // Ya existe el nombre que tocaría a la tercera "ciencia".
          v6.ColeccionesData(id: 5, nombre: 'Ciencia (3)', creadaEn: alta),
        ],
        enColecciones: const [
          v6.LibrosColeccionesData(libroId: 1, coleccionId: 1),
          v6.LibrosColeccionesData(libroId: 2, coleccionId: 3),
          v6.LibrosColeccionesData(libroId: 3, coleccionId: 4),
        ],
        comprobar: (nueva) async {
          final colecciones = await (nueva.select(
            nueva.colecciones,
          )..orderBy([(c) => OrderingTerm.asc(c.id)])).get();
          expect(
            [for (final c in colecciones) (c.id, c.nombre, c.clave)],
            [
              (1, 'Ciencia', 'ciencia'),
              (2, 'Arte', 'arte'),
              (3, 'ciencia (2)', 'ciencia (2)'),
              (4, 'CIENCIA (4)', 'ciencia (4)'),
              (5, 'Ciencia (3)', 'ciencia (3)'),
            ],
          );
          expect(colecciones.map((c) => c.creadaEn), everyElement(alta));

          // Cada libro sigue en su colección.
          final enColecciones = await nueva
              .select(nueva.librosColecciones)
              .get();
          expect(
            [for (final r in enColecciones) (r.libroId, r.coleccionId)],
            [(1, 1), (2, 3), (3, 4)],
          );

          final preferencias = {
            for (final p in await nueva.select(nueva.preferencias).get())
              p.clave: p.valor,
          };
          expect(preferencias['modo_tema'], 'oscuro');
          expect(
            preferencias[claveAvisoColecciones],
            allOf(
              contains('«ciencia» → «ciencia (2)»'),
              contains('« CIENCIA  » → «CIENCIA (4)»'),
            ),
          );

          final rotas = await nueva
              .customSelect('PRAGMA foreign_key_check')
              .get();
          expect(rotas, isEmpty);
        },
      );
    });

    test('sin choques no cambia ningún nombre ni avisa', () async {
      await migrar(
        colecciones: const [
          v6.ColeccionesData(id: 1, nombre: 'Novela', creadaEn: alta),
          v6.ColeccionesData(id: 2, nombre: 'Ética', creadaEn: alta),
          v6.ColeccionesData(id: 3, nombre: 'Etica', creadaEn: alta),
        ],
        enColecciones: const [
          v6.LibrosColeccionesData(libroId: 1, coleccionId: 1),
        ],
        comprobar: (nueva) async {
          final colecciones = await nueva.select(nueva.colecciones).get();
          expect(
            [for (final c in colecciones) (c.nombre, c.clave)],
            [('Novela', 'novela'), ('Ética', 'ética'), ('Etica', 'etica')],
          );
          final aviso = await (nueva.select(
            nueva.preferencias,
          )..where((p) => p.clave.equals(claveAvisoColecciones))).get();
          expect(aviso, isEmpty);
        },
      );
    });
  });

  test('v7 → v8 conserva el historial, da un uuid a cada fila y deja los '
      'disparadores funcionando', () async {
    const alta = 1762900000;
    await verificador.testWithDataIntegrity(
      oldVersion: 7,
      newVersion: 8,
      createOld: v7.DatabaseAtV7.new,
      createNew: v8.DatabaseAtV8.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (lote, antigua) {
        lote
          ..insertAll(antigua.libros, [
            for (final id in [1, 2])
              v7.LibrosData(
                id: id,
                ruta: '/sdcard/Books/$id.epub',
                carpeta: '/sdcard/Books',
                nombreArchivo: '$id.epub',
                formato: 'epub',
                tamano: 1000,
                modificadoMs: 1762000000000,
                hashParcial: 'hash$id',
                titulo: 'Libro $id',
                portadaPendiente: 0,
                anadidoEn: alta,
                estado: 'terminado',
                puntaje: 4.5,
                favorito: 1,
                quitado: 0,
              ),
          ])
          ..insertAll(antigua.periodosLectura, const [
            v7.PeriodosLecturaData(
              id: 1,
              libroId: 1,
              inicio: alta,
              fin: alta + 86400,
              esRelectura: 0,
              nota: 'Primera',
            ),
            v7.PeriodosLecturaData(
              id: 2,
              libroId: 1,
              inicio: alta + 90000,
              esRelectura: 1,
            ),
          ])
          ..insertAll(antigua.anotaciones, const [
            v7.AnotacionesData(
              id: 1,
              libroId: 1,
              tipo: 'subrayado',
              localizador: 'epubcfi(/6/4)',
              texto: 'Frase',
              nota: 'Nota',
              color: 0xFFFFEB3B,
              creadaEn: alta,
            ),
          ])
          ..insertAll(antigua.sesionesLectura, const [
            v7.SesionesLecturaData(
              id: 1,
              libroId: 1,
              inicio: alta,
              segundos: 600,
              unidades: 12,
            ),
            v7.SesionesLecturaData(
              id: 2,
              libroId: 2,
              inicio: alta,
              segundos: 60,
              unidades: 1,
            ),
          ])
          ..insertAll(antigua.metasLectura, const [
            v7.MetasLecturaData(anio: 2026, meta: 12),
          ]);
      },
      validateItems: (nueva) async {
        final libros = await nueva.select(nueva.libros).get();
        expect([for (final l in libros) l.marcas], ['{}', '{}']);
        expect([for (final l in libros) l.puntaje], [4.5, 4.5]);

        final periodos = await nueva.select(nueva.periodosLectura).get();
        expect(
          [for (final p in periodos) (p.id, p.nota, p.actualizadoMs)],
          [(1, 'Primera', 0), (2, null, 0)],
        );
        final anotaciones = await nueva.select(nueva.anotaciones).get();
        expect(anotaciones.single.texto, 'Frase');
        expect(anotaciones.single.actualizadoMs, 0);
        final sesiones = await nueva.select(nueva.sesionesLectura).get();
        expect([for (final s in sesiones) s.segundos], [600, 60]);
        final metas = await nueva.select(nueva.metasLectura).get();
        expect((metas.single.meta, metas.single.actualizadoMs), (12, 0));

        // Un uuid distinto por fila, de 32 caracteres hexadecimales.
        final uuids = [
          for (final p in periodos) p.uuid,
          for (final a in anotaciones) a.uuid,
          for (final s in sesiones) s.uuid,
        ];
        expect(uuids.toSet(), hasLength(5));
        expect(uuids, everyElement(matches(RegExp(r'^[0-9a-f]{32}$'))));
        expect(await nueva.select(nueva.borrados).get(), isEmpty);
        expect(await nueva.select(nueva.datosPendientes).get(), isEmpty);

        // Los disparadores existen tras migrar.
        await nueva.customStatement(
          "UPDATE libros SET estado = 'leyendo' WHERE id = 1",
        );
        await nueva.customStatement(
          'DELETE FROM periodos_lectura WHERE id = 1',
        );
        final libro1 = await (nueva.select(
          nueva.libros,
        )..where((l) => l.id.equals(1))).getSingle();
        expect(libro1.marcas, contains('"estado":'));
        final borrado = await nueva.select(nueva.borrados).getSingle();
        expect(
          (borrado.tabla, borrado.clave),
          ('periodos', periodos.first.uuid),
        );
      },
    );
  });
}
