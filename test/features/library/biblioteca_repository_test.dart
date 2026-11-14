import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/libro_visible.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/data/escaner/modelos_escaneo.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

ArchivoEscaneado archivo(String nombre, {int tamano = 100}) {
  return ArchivoEscaneado(
    ruta: '/libros/$nombre',
    carpeta: '/libros',
    nombreArchivo: nombre,
    formato: FormatoLibro.epub,
    tamano: tamano,
    modificadoMs: 1,
    hashParcial: 'hash-$nombre',
    titulo: nombre,
    autor: null,
    rutaPortada: null,
    portadaPendiente: false,
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late BibliotecaRepository repo;

  setUp(() async {
    // Con las funciones SQL de la app (las listas ordenan con normalizar).
    db = baseDePrueba();
    repo = BibliotecaRepository(db);
    await repo.guardarEscaneados([archivo('a.epub'), archivo('b.epub')]);
  });

  tearDown(() => db.close());

  Future<Libro> libro(String nombre) => (db.select(
    db.libros,
  )..where((l) => l.nombreArchivo.equals(nombre))).getSingle();

  Future<List<String>> visibles() async => [
    for (final l in await repo.observarLibros().first) l.nombreArchivo,
  ];

  /// Progreso, un marcador, una sesión y una colección para [id].
  Future<int> darHistorial(int id) async {
    await repo.guardarProgreso(id, posicion: '12', progreso: 0.3);
    await db
        .into(db.anotaciones)
        .insert(
          AnotacionesCompanion.insert(
            libroId: id,
            tipo: TipoAnotacion.marcador,
            localizador: '12',
          ),
        );
    await db
        .into(db.sesionesLectura)
        .insert(
          SesionesLecturaCompanion.insert(
            libroId: id,
            inicio: DateTime(2026, 11, 1),
            segundos: 600,
            unidades: 5,
          ),
        );
    final coleccion = await repo.crearColeccion('Novela');
    await repo.ponerEnColeccion(id, coleccion.id, true);
    return coleccion.id;
  }

  Future<int> filas(TableInfo<Table, Object?> tabla) async =>
      (await db.select(tabla).get()).length;

  group('libros no disponibles', () {
    test('se ocultan conservando su historial y reaparecen', () async {
      final a = await libro('a.epub');
      final coleccion = await darHistorial(a.id);
      final primeraVez = DateTime(2026, 11, 1, 10);

      await repo.aplicarDisponibilidad(
        desaparecidos: [a.ruta],
        reaparecidos: const [],
        fecha: primeraVez,
      );

      expect(await visibles(), ['b.epub']);
      expect(await repo.observarLibrosDeColeccion(coleccion).first, isEmpty);
      expect((await repo.observarColecciones().first).single.total, 0);
      final noDisponibles = await repo.observarNoDisponibles().first;
      expect(noDisponibles.single.id, a.id);
      expect(noDisponibles.single.noDisponibleDesde, primeraVez);
      // El historial sigue ahí.
      expect(await repo.obtenerProgreso(a.id), isNotNull);
      expect(await filas(db.anotaciones), 1);
      expect(await filas(db.sesionesLectura), 1);

      // Marcarlo otra vez no cambia la fecha de la primera.
      await repo.aplicarDisponibilidad(
        desaparecidos: [a.ruta],
        reaparecidos: const [],
        fecha: DateTime(2026, 11, 5),
      );
      expect((await libro('a.epub')).noDisponibleDesde, primeraVez);

      await repo.aplicarDisponibilidad(
        desaparecidos: const [],
        reaparecidos: [a.ruta],
      );
      expect(await visibles(), containsAll(['a.epub', 'b.epub']));
      expect((await repo.observarColecciones().first).single.total, 1);
      expect((await repo.obtenerProgreso(a.id))?.posicion, '12');
    });

    test('un archivo que vuelve modificado se reactiva al guardarlo', () async {
      final a = await libro('a.epub');
      await repo.aplicarDisponibilidad(
        desaparecidos: [a.ruta],
        reaparecidos: const [],
      );

      await repo.guardarEscaneados([archivo('a.epub', tamano: 200)]);

      final vuelto = await libro('a.epub');
      expect(vuelto.id, a.id);
      expect(vuelto.noDisponibleDesde, isNull);
      expect(vuelto.tamano, 200);
    });

    test('"quitado" y "no disponible" son independientes', () async {
      final a = await libro('a.epub');
      await repo.cambiarQuitado(a.id, true);
      await repo.aplicarDisponibilidad(
        desaparecidos: [a.ruta],
        reaparecidos: const [],
      );
      await repo.aplicarDisponibilidad(
        desaparecidos: const [],
        reaparecidos: [a.ruta],
      );

      // Vuelve a estar disponible, pero sigue quitado por el usuario.
      expect((await libro('a.epub')).quitado, isTrue);
      expect(await visibles(), ['b.epub']);
    });

    test('purgar borra en cascada y solo los no disponibles', () async {
      final a = await libro('a.epub');
      final b = await libro('b.epub');
      await darHistorial(a.id);

      // Un libro disponible no se purga.
      await repo.purgarNoDisponible(b.id);
      expect(await filas(db.libros), 2);

      await repo.aplicarDisponibilidad(
        desaparecidos: [a.ruta],
        reaparecidos: const [],
      );
      await repo.purgarNoDisponible(a.id);

      expect(await visibles(), ['b.epub']);
      expect(await filas(db.progresoLectura), 0);
      expect(await filas(db.anotaciones), 0);
      expect(await filas(db.sesionesLectura), 0);
      expect(await filas(db.librosColecciones), 0);
    });

    test('purgar todos devuelve cuántos se borraron', () async {
      await repo.aplicarDisponibilidad(
        desaparecidos: ['/libros/a.epub', '/libros/b.epub'],
        reaparecidos: const [],
      );
      expect(await repo.purgarNoDisponibles(), 2);
      expect(await filas(db.libros), 0);
    });
  });

  group('progreso de lectura', () {
    test('se guarda aparte sin avisar a quien observa los libros', () async {
      final a = await libro('a.epub');
      var avisos = 0;
      final suscripcion = repo.observarLibros().listen((_) => avisos++);
      await pumpEventQueue();
      final iniciales = avisos;

      await repo.guardarProgreso(a.id, posicion: '7', progreso: 0.5);
      await pumpEventQueue();
      expect(avisos, iniciales);
      expect(await libro('a.epub'), a);
      expect((await repo.obtenerProgreso(a.id))?.posicion, '7');
      expect(await repo.observarProgresos().first, {a.id: 0.5});

      // Comprobación de la prueba: un cambio en `libros` sí avisa.
      await repo.cambiarFavorito(a.id, true);
      await pumpEventQueue();
      expect(avisos, greaterThan(iniciales));
      await suscripcion.cancel();
    });

    test(
      'llegar al final no cambia el estado (lo decide el usuario)',
      () async {
        final a = await libro('a.epub');
        await repo.guardarProgreso(a.id, posicion: '300', progreso: 1);
        expect((await libro('a.epub')).estado, isNull);
        expect((await repo.obtenerProgreso(a.id))?.progreso, 1);
      },
    );
  });

  group('datos personalizados', () {
    test('tienen prioridad, se limpian y el escáner no los pisa', () async {
      final a = await libro('a.epub');
      // Los libros nuevos llegan sin estado.
      expect(a.estado, isNull);
      expect(a.tituloVisible, 'a.epub');

      await repo.guardarPersonalizacion(
        a.id,
        titulo: const Value('  El título bueno '),
        autor: const Value('Autora'),
        isbn: const Value('   '),
        numeroPaginas: const Value(320),
      );
      await repo.guardarEscaneados([archivo('a.epub', tamano: 300)]);

      final cambiado = await libro('a.epub');
      expect(cambiado.tituloVisible, 'El título bueno');
      expect(cambiado.autorVisible, 'Autora');
      expect(cambiado.titulo, 'a.epub');
      expect(cambiado.isbn, isNull);
      expect(cambiado.numeroPaginas, 320);
      expect(cambiado.portadaVisible, isNull);

      // Vaciar el título vuelve al del archivo.
      await repo.guardarPersonalizacion(a.id, titulo: const Value(''));
      expect((await libro('a.epub')).tituloVisible, 'a.epub');
    });

    test('las portadas propias cuentan como en uso', () async {
      final a = await libro('a.epub');
      await repo.guardarPersonalizacion(
        a.id,
        rutaPortada: const Value('/datos/portadas/propia.jpg'),
      );
      expect(await repo.portadasEnUso(), {'/datos/portadas/propia.jpg'});
      expect(
        (await libro('a.epub')).portadaVisible,
        '/datos/portadas/propia.jpg',
      );
    });
  });
}
