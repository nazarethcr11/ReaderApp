// Colecciones del sistema (consultas por estado y favorito) y nombres
// únicos de las colecciones personalizadas.
import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/libro_visible.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/domain/colecciones_sistema.dart';
import 'package:book_reader/features/seguimiento/domain/servicio_estado_lectura.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

void main() {
  late AppDatabase db;
  late BibliotecaRepository repo;
  late ServicioEstadoLectura servicio;
  var ahora = DateTime(2026, 11, 1, 10);

  setUp(() {
    db = baseDePrueba();
    repo = BibliotecaRepository(db);
    servicio = ServicioEstadoLectura(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<int> libro(
    String titulo, {
    EstadoLectura? estado,
    bool favorito = false,
    bool quitado = false,
    DateTime? noDisponible,
    DateTime? ultimaLectura,
    DateTime? anadido,
  }) async {
    final id = await insertarLibro(
      db,
      titulo,
      quitado: quitado,
      noDisponible: noDisponible,
      ultimaLectura: ultimaLectura,
      anadido: anadido,
    );
    await (db.update(db.libros)..where((l) => l.id.equals(id))).write(
      LibrosCompanion(estado: Value(estado), favorito: Value(favorito)),
    );
    return id;
  }

  Future<List<String>> titulos(ColeccionSistema coleccion) async {
    final libros = await repo.observarColeccionSistema(coleccion).first;
    return [for (final l in libros) l.libro.tituloVisible];
  }

  group('colecciones del sistema', () {
    test(
      'cada una reúne los libros visibles de su estado o favorito',
      () async {
        await libro('A', estado: EstadoLectura.leyendo);
        await libro('B', estado: EstadoLectura.porLeer);
        await libro('C', estado: EstadoLectura.terminado, favorito: true);
        await libro('D');
        await libro('E', estado: EstadoLectura.leyendo, quitado: true);
        await libro('F', favorito: true, noDisponible: DateTime(2026));

        expect(await titulos(ColeccionSistema.leyendo), ['A']);
        expect(await titulos(ColeccionSistema.porLeer), ['B']);
        expect(await titulos(ColeccionSistema.terminados), ['C']);
        expect(await titulos(ColeccionSistema.favoritos), ['C']);
      },
    );

    test('lo abierto más recientemente primero; los nunca abiertos al '
        'final, del añadido más reciente al más antiguo', () async {
      await libro(
        'abierto hace tiempo',
        estado: EstadoLectura.leyendo,
        ultimaLectura: DateTime(2026, 1, 1),
      );
      await libro(
        'sin abrir antiguo',
        estado: EstadoLectura.leyendo,
        anadido: DateTime(2025),
      );
      await libro(
        'abierto ayer',
        estado: EstadoLectura.leyendo,
        ultimaLectura: DateTime(2026, 11, 10),
      );
      await libro(
        'sin abrir nuevo',
        estado: EstadoLectura.leyendo,
        anadido: DateTime(2026, 11),
      );

      expect(await titulos(ColeccionSistema.leyendo), [
        'abierto ayer',
        'abierto hace tiempo',
        'sin abrir nuevo',
        'sin abrir antiguo',
      ]);
    });

    test('Terminados trae la fecha de fin del último período', () async {
      final id = await libro('Releído');
      final sinPeriodo = await libro(
        'Terminado a mano',
        estado: EstadoLectura.terminado,
      );

      ahora = DateTime(2026, 3, 1, 9);
      await servicio.cambiarEstado(id, EstadoLectura.leyendo);
      ahora = DateTime(2026, 3, 20, 22);
      await servicio.cambiarEstado(id, EstadoLectura.terminado);
      // Relectura.
      ahora = DateTime(2026, 10, 1, 9);
      await servicio.cambiarEstado(id, EstadoLectura.leyendo);
      ahora = DateTime(2026, 10, 5, 23, 30);
      await servicio.cambiarEstado(id, EstadoLectura.terminado);

      final libros = await repo
          .observarColeccionSistema(ColeccionSistema.terminados)
          .first;
      final fines = {for (final l in libros) l.libro.id: l.terminadoEn};
      expect(fines[id], DateTime(2026, 10, 5, 23, 30));
      expect(fines.containsKey(sinPeriodo), isTrue);
      expect(fines[sinPeriodo], isNull);
    });

    test('se actualizan solas al cambiar el estado o el favorito', () async {
      final id = await libro('Libro', estado: EstadoLectura.porLeer);

      // drift vuelve a emitir con cualquier cambio en las tablas que lee;
      // aquí solo interesan los cambios de contenido.
      Stream<String> observar(ColeccionSistema coleccion) => repo
          .observarColeccionSistema(coleccion)
          .map(
            (libros) => [
              for (final l in libros)
                '${l.libro.id}@${l.terminadoEn?.toIso8601String()}',
            ].join(','),
          )
          .distinct();
      final fin = DateTime(2026, 11, 2, 18).toIso8601String();

      final esperas = [
        expectLater(
          observar(ColeccionSistema.leyendo),
          emitsInOrder(['', '$id@null', '']),
        ),
        expectLater(
          observar(ColeccionSistema.porLeer),
          emitsInOrder(['$id@null', '']),
        ),
        expectLater(
          observar(ColeccionSistema.terminados),
          emitsInOrder(['', '$id@$fin']),
        ),
        expectLater(
          observar(ColeccionSistema.favoritos),
          emitsInOrder(['', '$id@$fin']),
        ),
      ];
      await pumpEventQueue();

      ahora = DateTime(2026, 11, 1, 10);
      await servicio.cambiarEstado(id, EstadoLectura.leyendo);
      await pumpEventQueue();
      ahora = DateTime(2026, 11, 2, 18);
      await servicio.cambiarEstado(id, EstadoLectura.terminado);
      await pumpEventQueue();
      await repo.cambiarFavorito(id, true);

      await Future.wait(esperas);
    });
  });

  group('colecciones personalizadas', () {
    test('el nombre es único sin distinguir mayúsculas ni espacios', () async {
      final ciencia = await repo.crearColeccion('Ciencia');
      expect(ciencia.nueva, isTrue);

      final repetida = await repo.crearColeccion('  CIENCIA ');
      expect(repetida.nueva, isFalse);
      expect(repetida.id, ciencia.id);
      expect(repetida.nombre, 'Ciencia');

      expect((await repo.crearColeccion('Ética')).nueva, isTrue);
      expect((await repo.crearColeccion('ética')).nueva, isFalse);
      // Los acentos sí cuentan.
      expect((await repo.crearColeccion('Etica')).nueva, isTrue);
    });

    test('limpia los espacios sobrantes del nombre', () async {
      final coleccion = await repo.crearColeccion('  Mis   libros ');
      expect(coleccion.nombre, 'Mis libros');
    });

    test('no se puede usar el nombre de una colección del sistema', () {
      expect(
        repo.crearColeccion('favoritos'),
        throwsA(isA<NombreColeccionReservado>()),
      );
      expect(
        repo.crearColeccion(' POR  LEER '),
        throwsA(
          isA<NombreColeccionReservado>().having(
            (e) => e.coleccion,
            'coleccion',
            ColeccionSistema.porLeer,
          ),
        ),
      );
    });

    test('se listan sin distinguir mayúsculas', () async {
      await repo.crearColeccion('beta');
      await repo.crearColeccion('Alfa');
      await repo.crearColeccion('Gamma');

      final colecciones = await repo.observarColecciones().first;
      expect(
        [for (final c in colecciones) c.coleccion.nombre],
        ['Alfa', 'beta', 'Gamma'],
      );
    });
  });
}
