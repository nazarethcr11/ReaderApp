// Disparadores de la v8 (disparadores.drift): marcas de cambio por campo,
// horas de cambio y marcas de borrado.
import 'dart:convert';

import 'package:book_reader/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

void main() {
  late AppDatabase db;
  late int libroId;

  setUp(() async {
    db = baseDePrueba();
    libroId = await insertarLibro(db, 'Libro', hash: 'h1');
  });

  tearDown(() => db.close());

  Future<Map<String, Object?>> marcas([int? id]) async {
    final libro = await (db.select(
      db.libros,
    )..where((l) => l.id.equals(id ?? libroId))).getSingle();
    return (jsonDecode(libro.marcas) as Map).cast<String, Object?>();
  }

  Future<void> actualizar(LibrosCompanion cambios) =>
      (db.update(db.libros)..where((l) => l.id.equals(libroId))).write(cambios);

  Future<List<(String, String)>> borrados() async => [
    for (final b in await db.select(db.borrados).get()) (b.tabla, b.clave),
  ];

  /// La hora que ponen los disparadores es la de ahora (con margen).
  Matcher esAhora() {
    final ahora = DateTime.now().millisecondsSinceEpoch;
    return allOf(
      isA<int>(),
      greaterThan(ahora - 60000),
      lessThan(ahora + 60000),
    );
  }

  group('libros.marcas', () {
    test('un libro nuevo no tiene marcas', () async {
      expect(await marcas(), isEmpty);
    });

    test('cada dato del usuario que cambia queda marcado', () async {
      await actualizar(
        const LibrosCompanion(
          estado: Value(EstadoLectura.leyendo),
          favorito: Value(true),
          tituloPersonalizado: Value('Mío'),
        ),
      );
      final m = await marcas();
      expect(
        m.keys,
        unorderedEquals(['estado', 'favorito', 'tituloPersonalizado']),
      );
      expect(m['estado'], esAhora());

      await actualizar(
        const LibrosCompanion(
          puntaje: Value(4),
          autorPersonalizado: Value('Yo'),
          rutaPortadaPersonalizada: Value('/p.jpg'),
          numeroPaginas: Value(300),
          isbn: Value('9780000000000'),
          ajustesPropios: Value('{}'),
          quitado: Value(true),
        ),
      );
      expect((await marcas()).keys, hasLength(10));
    });

    test('escribir el mismo valor no marca nada', () async {
      await actualizar(const LibrosCompanion(favorito: Value(false)));
      expect(await marcas(), isEmpty);
    });

    test('lo que escribe el escáner no se marca', () async {
      await actualizar(
        const LibrosCompanion(
          titulo: Value('Otro título del archivo'),
          tamano: Value(99),
          ultimaLectura: Value(null),
        ),
      );
      expect(await marcas(), isEmpty);
    });

    test('si la sentencia fija las marcas, se respetan (aplicar un '
        'respaldo)', () async {
      await actualizar(
        const LibrosCompanion(
          estado: Value(EstadoLectura.terminado),
          marcas: Value('{"estado":1000}'),
        ),
      );
      expect(await marcas(), {'estado': 1000});
    });

    test(
      'las categorías y colecciones de un libro se marcan como lista',
      () async {
        final categoria = await db
            .into(db.categorias)
            .insert(
              CategoriasCompanion.insert(nombre: 'Novela', clave: 'novela'),
            );
        await db
            .into(db.librosCategorias)
            .insert(
              LibrosCategoriasCompanion.insert(
                libroId: libroId,
                categoriaId: categoria,
              ),
            );
        expect((await marcas())['categorias'], esAhora());

        final coleccion = await db
            .into(db.colecciones)
            .insert(
              ColeccionesCompanion.insert(nombre: 'Playa', clave: 'playa'),
            );
        await db
            .into(db.librosColecciones)
            .insert(
              LibrosColeccionesCompanion.insert(
                libroId: libroId,
                coleccionId: coleccion,
              ),
            );
        await actualizar(const LibrosCompanion(marcas: Value('{}')));
        // Borrar la colección la saca del libro: también es un cambio.
        await (db.delete(
          db.colecciones,
        )..where((c) => c.id.equals(coleccion))).go();
        expect((await marcas()).keys, ['colecciones']);
        expect(await borrados(), [('colecciones', 'playa')]);
      },
    );
  });

  group('períodos y anotaciones', () {
    Future<PeriodoLectura> crearPeriodo() async {
      final id = await db
          .into(db.periodosLectura)
          .insert(
            PeriodosLecturaCompanion.insert(
              libroId: libroId,
              inicio: DateTime(2026, 1, 1),
            ),
          );
      return (db.select(
        db.periodosLectura,
      )..where((p) => p.id.equals(id))).getSingle();
    }

    test('al crear tienen uuid y hora de cambio', () async {
      final periodo = await crearPeriodo();
      expect(periodo.uuid, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(periodo.actualizadoMs, esAhora());
    });

    test('editar actualiza la hora salvo que la sentencia la fije', () async {
      final periodo = await crearPeriodo();
      await (db.update(db.periodosLectura)
            ..where((p) => p.id.equals(periodo.id)))
          .write(const PeriodosLecturaCompanion(actualizadoMs: Value(5)));
      await (db.update(db.periodosLectura)
            ..where((p) => p.id.equals(periodo.id)))
          .write(const PeriodosLecturaCompanion(nota: Value('Nota')));
      final editado = await (db.select(
        db.periodosLectura,
      )..where((p) => p.id.equals(periodo.id))).getSingle();
      expect(editado.actualizadoMs, esAhora());

      await (db.update(
        db.periodosLectura,
      )..where((p) => p.id.equals(periodo.id))).write(
        const PeriodosLecturaCompanion(
          nota: Value('Otra'),
          actualizadoMs: Value(7),
        ),
      );
      final fijado = await (db.select(
        db.periodosLectura,
      )..where((p) => p.id.equals(periodo.id))).getSingle();
      expect(fijado.actualizadoMs, 7);
    });

    test('borrar deja una marca y volver a insertarlo la quita', () async {
      final periodo = await crearPeriodo();
      await (db.delete(
        db.periodosLectura,
      )..where((p) => p.id.equals(periodo.id))).go();
      expect(await borrados(), [('periodos', periodo.uuid)]);
      await db.into(db.periodosLectura).insert(periodo);
      expect(await borrados(), isEmpty);

      final anotacion = await db
          .into(db.anotaciones)
          .insert(
            AnotacionesCompanion.insert(
              libroId: libroId,
              tipo: TipoAnotacion.marcador,
              localizador: '3',
            ),
          );
      final uuid = (await db.select(db.anotaciones).getSingle()).uuid;
      await (db.delete(
        db.anotaciones,
      )..where((a) => a.id.equals(anotacion))).go();
      expect(await borrados(), [('anotaciones', uuid)]);
    });

    test('borrar el libro no deja marcas de borrado de su historial', () async {
      await crearPeriodo();
      await db
          .into(db.anotaciones)
          .insert(
            AnotacionesCompanion.insert(
              libroId: libroId,
              tipo: TipoAnotacion.marcador,
              localizador: '3',
            ),
          );
      await (db.delete(db.libros)..where((l) => l.id.equals(libroId))).go();
      expect(await db.select(db.periodosLectura).get(), isEmpty);
      expect(await db.select(db.anotaciones).get(), isEmpty);
      expect(await borrados(), isEmpty);
    });
  });

  test('metas: quitar una deja marca y volver a fijarla la quita', () async {
    await db
        .into(db.metasLectura)
        .insert(
          MetasLecturaCompanion.insert(anio: const Value(2026), meta: 10),
        );
    await (db.delete(db.metasLectura)..where((m) => m.anio.equals(2026))).go();
    expect(await borrados(), [('metas', '2026')]);
    await db
        .into(db.metasLectura)
        .insert(
          MetasLecturaCompanion.insert(anio: const Value(2026), meta: 12),
        );
    expect(await borrados(), isEmpty);
  });
}
