// Exportar e importar la copia entre dos bases de datos (dos
// "dispositivos").
import 'dart:convert';
import 'dart:io';

import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/preferencias_repository.dart';
import 'package:book_reader/features/library/data/portadas_propias.dart';
import 'package:book_reader/features/respaldo/data/respaldo_repository.dart';
import 'package:book_reader/features/respaldo/domain/respaldo.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

/// Pasa la copia por JSON, como si se guardara en un archivo.
Respaldo porArchivo(Respaldo respaldo) =>
    Respaldo.fromJson(jsonDecode(jsonEncode(respaldo.toJson())));

void main() {
  late Directory carpeta;
  late AppDatabase dbA;
  late AppDatabase dbB;
  late RespaldoRepository repoA;
  late RespaldoRepository repoB;

  setUp(() {
    carpeta = Directory.systemTemp.createTempSync('respaldo_test');
    dbA = baseDePrueba();
    dbB = baseDePrueba();
    repoA = RespaldoRepository(
      dbA,
      PortadasPropias(() async => '${carpeta.path}/a'),
    );
    repoB = RespaldoRepository(
      dbB,
      PortadasPropias(() async => '${carpeta.path}/b'),
    );
  });

  tearDown(() async {
    await dbA.close();
    await dbB.close();
    carpeta.deleteSync(recursive: true);
  });

  Future<Libro> leerLibro(AppDatabase db, int id) =>
      (db.select(db.libros)..where((l) => l.id.equals(id))).getSingle();

  /// Libro de A con datos de todo tipo.
  Future<int> prepararA() async {
    final id = await insertarLibro(dbA, 'Dune', hash: 'h1');
    final portada = File('${carpeta.path}/mia.jpg')
      ..writeAsBytesSync([1, 2, 3, 4]);
    await (dbA.update(dbA.libros)..where((l) => l.id.equals(id))).write(
      LibrosCompanion(
        estado: const Value(EstadoLectura.terminado),
        puntaje: const Value(4.5),
        favorito: const Value(true),
        tituloPersonalizado: const Value('Dune (mi edición)'),
        rutaPortadaPersonalizada: Value(portada.path),
        ultimaLectura: Value(DateTime(2026, 3, 1)),
      ),
    );
    final categoria = await dbA
        .into(dbA.categorias)
        .insert(
          CategoriasCompanion.insert(
            nombre: 'Ciencia ficción',
            clave: 'ciencia ficcion',
            origen: const Value(OrigenCategoria.openlibrary),
          ),
        );
    await dbA
        .into(dbA.librosCategorias)
        .insert(
          LibrosCategoriasCompanion.insert(libroId: id, categoriaId: categoria),
        );
    final coleccion = await dbA
        .into(dbA.colecciones)
        .insert(ColeccionesCompanion.insert(nombre: 'Playa', clave: 'playa'));
    await dbA
        .into(dbA.librosColecciones)
        .insert(
          LibrosColeccionesCompanion.insert(
            libroId: id,
            coleccionId: coleccion,
          ),
        );
    await dbA
        .into(dbA.progresoLectura)
        .insert(
          ProgresoLecturaCompanion.insert(
            libroId: Value(id),
            posicion: 'epubcfi(/6/8)',
            progreso: const Value(1),
            actualizadoEn: Value(DateTime(2026, 3, 1)),
          ),
        );
    for (final (inicio, fin) in [
      (DateTime(2025, 1, 1), DateTime(2025, 2, 1)),
      (DateTime(2026, 2, 1), DateTime(2026, 3, 1)),
    ]) {
      await dbA
          .into(dbA.periodosLectura)
          .insert(
            PeriodosLecturaCompanion.insert(
              libroId: id,
              inicio: inicio,
              fin: Value(fin),
            ),
          );
    }
    await dbA
        .into(dbA.anotaciones)
        .insert(
          AnotacionesCompanion.insert(
            libroId: id,
            tipo: TipoAnotacion.subrayado,
            localizador: 'epubcfi(/6/4)',
            texto: const Value('El miedo mata la mente.'),
            color: const Value(0xFFFFEB3B),
          ),
        );
    await dbA
        .into(dbA.sesionesLectura)
        .insert(
          SesionesLecturaCompanion.insert(
            libroId: id,
            inicio: DateTime(2026, 2, 1, 20),
            segundos: 1800,
            unidades: 40,
          ),
        );
    await dbA
        .into(dbA.metasLectura)
        .insert(
          MetasLecturaCompanion.insert(
            anio: const Value(2026),
            meta: 12,
            actualizadoMs: const Value(5),
          ),
        );
    await PreferenciasRepository(dbA)
        .guardar(ClavesPreferencias.modoTema, 'oscuro');
    await PreferenciasRepository(dbA)
        .guardar(ClavesPreferencias.onboardingCompletado, 'true');
    return id;
  }

  test('exportar e importar en otro dispositivo lo conserva todo', () async {
    final idA = await prepararA();
    final idB = await insertarLibro(dbB, 'Dune', hash: 'h1');

    final respaldo = porArchivo(await repoA.crearRespaldo());
    expect(respaldo.libros, hasLength(1));
    expect(await repoB.vistaPrevia(respaldo), (
      libros: 1,
      enDispositivo: 1,
      pendientes: 0,
      conAjustes: 1,
    ));

    final resumen = await repoB.importar(respaldo, conAjustes: true);
    expect(resumen, (actualizados: 1, pendientes: 0));

    final a = await leerLibro(dbA, idA);
    final b = await leerLibro(dbB, idB);
    expect(b.estado, EstadoLectura.terminado);
    expect(b.puntaje, 4.5);
    expect(b.favorito, true);
    expect(b.tituloPersonalizado, 'Dune (mi edición)');
    expect(b.ultimaLectura, DateTime(2026, 3, 1));
    // Las horas de cambio son las de A, no las de la importación.
    expect(jsonDecode(b.marcas), jsonDecode(a.marcas));
    expect(File(b.rutaPortadaPersonalizada!).readAsBytesSync(), [1, 2, 3, 4]);
    expect(b.rutaPortadaPersonalizada, startsWith('${carpeta.path}/b'));

    final categorias = await dbB.select(dbB.categorias).get();
    expect(
      [for (final c in categorias) (c.nombre, c.origen)],
      [('Ciencia ficción', OrigenCategoria.openlibrary)],
    );
    expect(await dbB.select(dbB.librosCategorias).get(), hasLength(1));
    expect(await dbB.select(dbB.librosColecciones).get(), hasLength(1));
    expect(
      (await dbB.select(dbB.progresoLectura).getSingle()).posicion,
      'epubcfi(/6/8)',
    );
    final periodosA = await dbA.select(dbA.periodosLectura).get();
    final periodosB = await dbB.select(dbB.periodosLectura).get();
    expect(
      {for (final p in periodosB) p.uuid},
      {for (final p in periodosA) p.uuid},
    );
    expect(
      (await dbB.select(dbB.anotaciones).getSingle()).texto,
      'El miedo mata la mente.',
    );
    expect((await dbB.select(dbB.sesionesLectura).getSingle()).segundos, 1800);
    expect((await dbB.select(dbB.metasLectura).getSingle()).meta, 12);
    // Ajustes: solo los que viajan.
    final prefsB = PreferenciasRepository(dbB);
    expect(await prefsB.leer(ClavesPreferencias.modoTema), 'oscuro');
    expect(await prefsB.leer(ClavesPreferencias.onboardingCompletado), isNull);
    // Importar no deja marcas de borrado.
    expect(await dbB.select(dbB.borrados).get(), isEmpty);

    // Importar otra vez no cambia nada.
    expect(await repoB.importar(respaldo, conAjustes: false), (
      actualizados: 0,
      pendientes: 0,
    ));
  });

  test('un cambio más reciente en el dispositivo no se pisa', () async {
    final idA = await prepararA();
    // El estado de A se cambió hace mucho; su puntaje, no tiene marca en B.
    await (dbA.update(dbA.libros)..where((l) => l.id.equals(idA))).write(
      const LibrosCompanion(marcas: Value('{"estado":1000,"puntaje":1000}')),
    );
    final idB = await insertarLibro(dbB, 'Dune', hash: 'h1');
    await (dbB.update(dbB.libros)..where((l) => l.id.equals(idB))).write(
      const LibrosCompanion(estado: Value(EstadoLectura.leyendo)),
    );

    await repoB.importar(
      porArchivo(await repoA.crearRespaldo()),
      conAjustes: false,
    );
    final b = await leerLibro(dbB, idB);
    expect(b.estado, EstadoLectura.leyendo);
    expect(b.puntaje, 4.5);
  });

  test(
    'un borrado viaja y no resucita al reimportar una copia vieja',
    () async {
      await prepararA();
      final idB = await insertarLibro(dbB, 'Dune', hash: 'h1');
      final copiaVieja = porArchivo(await repoA.crearRespaldo());
      await repoB.importar(copiaVieja, conAjustes: false);

      // En B se borra un período y la meta.
      final borrado = (await dbB.select(dbB.periodosLectura).get()).first;
      await (dbB.delete(
        dbB.periodosLectura,
      )..where((p) => p.id.equals(borrado.id))).go();
      await (dbB.delete(dbB.metasLectura)).go();

      await repoB.importar(copiaVieja, conAjustes: false);
      expect([
        for (final p in await (dbB.select(
          dbB.periodosLectura,
        )..where((p) => p.libroId.equals(idB))).get())
          p.uuid,
      ], isNot(contains(borrado.uuid)));
      expect(await dbB.select(dbB.metasLectura).get(), isEmpty);

      // Y llega a A.
      await repoA.importar(
        porArchivo(await repoB.crearRespaldo()),
        conAjustes: false,
      );
      final uuidsA = [
        for (final p in await dbA.select(dbA.periodosLectura).get()) p.uuid,
      ];
      expect(uuidsA, hasLength(1));
      expect(uuidsA, isNot(contains(borrado.uuid)));
      expect(await dbA.select(dbA.metasLectura).get(), isEmpty);
    },
  );

  test(
    'los libros que no están quedan pendientes hasta que aparecen',
    () async {
      await prepararA();
      final respaldo = porArchivo(await repoA.crearRespaldo());
      expect(await repoB.importar(respaldo, conAjustes: false), (
        actualizados: 0,
        pendientes: 1,
      ));
      expect(await repoB.observarPendientes().first, 1);
      // Un respaldo de B ya los incluye.
      expect((await repoB.crearRespaldo()).libros, hasLength(1));
      // Sin el libro, aplicar no hace nada.
      expect(await repoB.aplicarPendientes(), (actualizados: 0, pendientes: 1));

      final idB = await insertarLibro(dbB, 'Dune', hash: 'h1');
      expect(await repoB.aplicarPendientes(), (actualizados: 1, pendientes: 0));
      expect((await leerLibro(dbB, idB)).estado, EstadoLectura.terminado);
      expect(await dbB.select(dbB.periodosLectura).get(), hasLength(2));
      expect(await repoB.observarPendientes().first, 0);
    },
  );

  test('con duplicados, el historial va a un solo archivo', () async {
    await prepararA();
    final quitado = await insertarLibro(dbB, 'Dune', hash: 'h1', quitado: true);
    final visible = await insertarLibro(dbB, 'Dune', hash: 'h1');

    await repoB.importar(
      porArchivo(await repoA.crearRespaldo()),
      conAjustes: false,
    );
    final periodos = await dbB.select(dbB.periodosLectura).get();
    expect(periodos, hasLength(2));
    expect(periodos.every((p) => p.libroId == visible), isTrue);
    expect((await leerLibro(dbB, quitado)).estado, isNull);
  });

  test('sin marcar "ajustes", las preferencias no cambian', () async {
    await prepararA();
    await PreferenciasRepository(dbB)
        .guardar(ClavesPreferencias.modoTema, 'claro');
    await repoB.importar(
      porArchivo(await repoA.crearRespaldo()),
      conAjustes: false,
    );
    expect(
      await PreferenciasRepository(dbB).leer(ClavesPreferencias.modoTema),
      'claro',
    );
  });
}
