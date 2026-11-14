// Reglas del seguimiento de lectura: cambios de estado y períodos, puntaje,
// metas y categorías. Con SQLite en memoria y un reloj fijo.
import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/features/library/data/categorias_repository.dart';
import 'package:book_reader/features/seguimiento/data/metas_repository.dart';
import 'package:book_reader/features/seguimiento/data/periodos_repository.dart';
import 'package:book_reader/features/seguimiento/domain/reglas_seguimiento.dart';
import 'package:book_reader/features/seguimiento/domain/servicio_estado_lectura.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late ServicioEstadoLectura servicio;
  late DateTime ahora;
  late int libroId;

  final dia1 = DateTime(2026, 11, 1, 10);
  final dia5 = DateTime(2026, 11, 5, 22);
  final dia9 = DateTime(2026, 11, 9, 8);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    ahora = dia1;
    servicio = ServicioEstadoLectura(db, reloj: () => ahora);
    libroId = await db
        .into(db.libros)
        .insert(
          LibrosCompanion.insert(
            ruta: '/libros/a.epub',
            carpeta: '/libros',
            nombreArchivo: 'a.epub',
            formato: FormatoLibro.epub,
            tamano: 100,
            modificadoMs: 1,
            titulo: 'Libro A',
          ),
        );
  });

  tearDown(() => db.close());

  Future<Libro> libro() =>
      (db.select(db.libros)..where((l) => l.id.equals(libroId))).getSingle();

  Future<List<PeriodoLectura>> periodos() => (db.select(
    db.periodosLectura,
  )..orderBy([(p) => OrderingTerm.asc(p.inicio)])).get();

  Future<void> ponerEstado(EstadoLectura? estado) =>
      (db.update(db.libros)..where((l) => l.id.equals(libroId))).write(
        LibrosCompanion(estado: Value(estado)),
      );

  group('cambios de estado', () {
    test('un libro nuevo no tiene estado', () async {
      expect((await libro()).estado, isNull);
    });

    test('→ leyendo abre un período', () async {
      expect(
        await servicio.cambiarEstado(libroId, EstadoLectura.leyendo),
        ResultadoCambioEstado.hecho,
      );
      expect((await libro()).estado, EstadoLectura.leyendo);
      final lista = await periodos();
      expect(lista, hasLength(1));
      expect(lista.single.inicio, dia1);
      expect(lista.single.fin, isNull);
      expect(lista.single.esRelectura, isFalse);
    });

    test('→ leyendo con un período ya abierto no abre otro', () async {
      await servicio.cambiarEstado(libroId, EstadoLectura.leyendo);
      ahora = dia5;
      await servicio.cambiarEstado(libroId, EstadoLectura.leyendo);
      expect(await periodos(), hasLength(1));
    });

    test('→ terminado cierra el período y pide el puntaje', () async {
      await servicio.cambiarEstado(libroId, EstadoLectura.leyendo);
      ahora = dia5;
      expect(
        await servicio.cambiarEstado(libroId, EstadoLectura.terminado),
        ResultadoCambioEstado.pedirPuntaje,
      );
      expect((await libro()).estado, EstadoLectura.terminado);
      final periodo = (await periodos()).single;
      expect(periodo.inicio, dia1);
      expect(periodo.fin, dia5);
    });

    test('terminado → terminado no vuelve a pedir el puntaje', () async {
      await servicio.cambiarEstado(libroId, EstadoLectura.terminado);
      expect(
        await servicio.cambiarEstado(libroId, EstadoLectura.terminado),
        ResultadoCambioEstado.hecho,
      );
    });

    test('por leer → terminado no inventa un período', () async {
      await ponerEstado(EstadoLectura.porLeer);
      expect(
        await servicio.cambiarEstado(libroId, EstadoLectura.terminado),
        ResultadoCambioEstado.pedirPuntaje,
      );
      expect(await periodos(), isEmpty);
    });

    test('terminado → leyendo es una relectura', () async {
      await servicio.cambiarEstado(libroId, EstadoLectura.leyendo);
      ahora = dia5;
      await servicio.cambiarEstado(libroId, EstadoLectura.terminado);
      ahora = dia9;
      await servicio.cambiarEstado(libroId, EstadoLectura.leyendo);

      final lista = await periodos();
      expect(lista, hasLength(2));
      expect(lista.last.inicio, dia9);
      expect(lista.last.fin, isNull);
      expect(lista.last.esRelectura, isTrue);
      expect((await libro()).estado, EstadoLectura.leyendo);
    });

    for (final destino in [EstadoLectura.porLeer, null]) {
      final nombre = etiquetaEstado(destino);
      group('leyendo → $nombre con período abierto', () {
        setUp(() async {
          await servicio.cambiarEstado(libroId, EstadoLectura.leyendo);
          ahora = dia5;
        });

        test('sin decisión no cambia nada', () async {
          expect(
            await servicio.cambiarEstado(libroId, destino),
            ResultadoCambioEstado.requiereDecision,
          );
          expect((await libro()).estado, EstadoLectura.leyendo);
          expect((await periodos()).single.fin, isNull);
        });

        test('descartar borra el período', () async {
          expect(
            await servicio.cambiarEstado(
              libroId,
              destino,
              decision: DecisionPeriodo.descartar,
            ),
            ResultadoCambioEstado.hecho,
          );
          expect((await libro()).estado, destino);
          expect(await periodos(), isEmpty);
        });

        test('cerrar hoy lo cierra con la fecha de hoy', () async {
          await servicio.cambiarEstado(
            libroId,
            destino,
            decision: DecisionPeriodo.cerrarHoy,
          );
          expect((await libro()).estado, destino);
          expect((await periodos()).single.fin, dia5);
        });
      });
    }

    test('por leer → sin estado sin período no pide decisión', () async {
      await ponerEstado(EstadoLectura.porLeer);
      expect(
        await servicio.cambiarEstado(libroId, null),
        ResultadoCambioEstado.hecho,
      );
      expect((await libro()).estado, isNull);
    });

    test('cerrar un período con inicio futuro no deja fin < inicio', () async {
      await db
          .into(db.periodosLectura)
          .insert(
            PeriodosLecturaCompanion.insert(libroId: libroId, inicio: dia9),
          );
      ahora = dia5;
      await servicio.cambiarEstado(libroId, EstadoLectura.terminado);
      expect((await periodos()).single.fin, dia9);
    });
  });

  group('al abrir un libro', () {
    for (final inicial in [null, EstadoLectura.porLeer]) {
      test('${etiquetaEstado(inicial)} pasa a leyendo con el ajuste '
          'activado', () async {
        await ponerEstado(inicial);
        await servicio.registrarApertura(libroId, marcarLeyendo: true);
        final abierto = await libro();
        expect(abierto.estado, EstadoLectura.leyendo);
        expect(abierto.ultimaLectura, dia1);
        expect(await periodos(), hasLength(1));
      });

      test('${etiquetaEstado(inicial)} no cambia con el ajuste '
          'desactivado', () async {
        await ponerEstado(inicial);
        await servicio.registrarApertura(libroId, marcarLeyendo: false);
        final abierto = await libro();
        expect(abierto.estado, inicial);
        expect(abierto.ultimaLectura, dia1);
        expect(await periodos(), isEmpty);
      });
    }

    test('un terminado sigue terminado', () async {
      await ponerEstado(EstadoLectura.terminado);
      await servicio.registrarApertura(libroId, marcarLeyendo: true);
      expect((await libro()).estado, EstadoLectura.terminado);
      expect(await periodos(), isEmpty);
    });
  });

  group('pregunta "¿Terminaste el libro?"', () {
    bool pregunta({
      bool? anterior = false,
      bool esFinal = true,
      bool yaPreguntado = false,
      EstadoLectura? estado = EstadoLectura.leyendo,
    }) => hayQuePreguntarSiTermino(
      anteriorEraFinal: anterior,
      esFinal: esFinal,
      yaPreguntado: yaPreguntado,
      estado: estado,
    );

    test('al llegar a la última página', () {
      expect(pregunta(), isTrue);
      expect(pregunta(estado: null), isTrue);
      expect(pregunta(estado: EstadoLectura.porLeer), isTrue);
    });

    test('no si ya está terminado', () {
      expect(pregunta(estado: EstadoLectura.terminado), isFalse);
    });

    test('una sola vez por sesión', () {
      expect(pregunta(yaPreguntado: true), isFalse);
    });

    test('no al abrir el libro ya en la última página ni fuera de ella', () {
      expect(pregunta(anterior: null), isFalse);
      expect(pregunta(anterior: true), isFalse);
      expect(pregunta(esFinal: false), isFalse);
    });
  });

  group('puntaje', () {
    test('de 1 a 5 en pasos de 0,25', () {
      for (final valido in [1.0, 1.25, 2.5, 3.75, 5.0]) {
        expect(puntajeValido(valido), isTrue, reason: '$valido');
      }
      for (final invalido in [0.9, 5.1, 3.1, 0.0, double.nan]) {
        expect(puntajeValido(invalido), isFalse, reason: '$invalido');
      }
    });

    test('se guarda, se quita y rechaza los inválidos', () async {
      await servicio.guardarPuntaje(libroId, 3.75);
      expect((await libro()).puntaje, 3.75);

      expect(() => servicio.guardarPuntaje(libroId, 3.1), throwsArgumentError);
      expect(() => servicio.guardarPuntaje(libroId, 5.1), throwsArgumentError);
      expect((await libro()).puntaje, 3.75);

      await servicio.guardarPuntaje(libroId, null);
      expect((await libro()).puntaje, isNull);
    });

    test('la base de datos también rechaza fuera de 1–5', () async {
      expect(
        () => (db.update(db.libros)..where((l) => l.id.equals(libroId))).write(
          const LibrosCompanion(puntaje: Value(0.5)),
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('períodos manuales', () {
    late PeriodosRepository repo;
    setUp(() => repo = PeriodosRepository(db));

    test('fin anterior al inicio se rechaza', () async {
      expect(
        () => repo.crear(libroId: libroId, inicio: dia5, fin: dia1),
        throwsA(isA<PeriodoInvalido>()),
      );
      expect(await periodos(), isEmpty);
    });

    test('un solape se guarda pero se avisa', () async {
      final primero = await repo.crear(
        libroId: libroId,
        inicio: dia1,
        fin: dia5,
      );
      expect(primero.solapados, isEmpty);

      final segundo = await repo.crear(
        libroId: libroId,
        inicio: DateTime(2026, 11, 3),
        fin: dia9,
        esRelectura: true,
        nota: '  Segunda vuelta ',
      );
      expect(segundo.solapados.map((p) => p.id), [primero.id]);
      expect(await periodos(), hasLength(2));
      expect((await periodos()).last.nota, 'Segunda vuelta');
    });

    test('empezar justo cuando acaba otro no es solape', () async {
      await repo.crear(libroId: libroId, inicio: dia1, fin: dia5);
      final siguiente = await repo.crear(
        libroId: libroId,
        inicio: dia5,
        fin: dia9,
      );
      expect(siguiente.solapados, isEmpty);
    });

    test('solo puede haber un período abierto', () async {
      await repo.crear(libroId: libroId, inicio: dia1);
      expect(
        () => repo.crear(libroId: libroId, inicio: dia9),
        throwsA(isA<PeriodoInvalido>()),
      );
      // Y SQLite lo garantiza aunque se salte el repositorio.
      expect(
        () => db
            .into(db.periodosLectura)
            .insert(
              PeriodosLecturaCompanion.insert(libroId: libroId, inicio: dia9),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('editar valida, no se compara consigo mismo y borrar', () async {
      final creado = await repo.crear(
        libroId: libroId,
        inicio: dia1,
        fin: dia5,
      );
      final editado = await repo.editar(
        creado.id,
        inicio: dia1,
        fin: dia9,
        esRelectura: false,
        nota: null,
      );
      expect(editado.solapados, isEmpty);
      expect((await periodos()).single.fin, dia9);

      expect(
        () => repo.editar(
          creado.id,
          inicio: dia9,
          fin: dia1,
          esRelectura: false,
          nota: null,
        ),
        throwsA(isA<PeriodoInvalido>()),
      );

      await repo.eliminar(creado.id);
      expect(await periodos(), isEmpty);
    });

    test('se observan del más reciente al más antiguo', () async {
      await repo.crear(libroId: libroId, inicio: dia1, fin: dia5);
      await repo.crear(libroId: libroId, inicio: dia9);
      final lista = await repo.observar(libroId).first;
      expect(lista.map((p) => p.inicio), [dia9, dia1]);
    });

    test('se borran con el libro', () async {
      await repo.crear(libroId: libroId, inicio: dia1, fin: dia5);
      await (db.delete(db.libros)..where((l) => l.id.equals(libroId))).go();
      expect(await periodos(), isEmpty);
    });
  });

  group('reglas de solape', () {
    ({DateTime inicio, DateTime? fin}) p(DateTime inicio, [DateTime? fin]) =>
        (inicio: inicio, fin: fin);

    test('abiertos llegan hasta el infinito', () {
      expect(seSolapan(p(dia1), p(dia9, DateTime(2026, 12))), isTrue);
      expect(seSolapan(p(dia9), p(dia1, dia5)), isFalse);
      expect(seSolapan(p(dia1), p(dia5)), isTrue);
    });

    test('validarPeriodo', () {
      expect(validarPeriodo(dia1, null), isNull);
      expect(validarPeriodo(dia1, dia1), isNull);
      expect(validarPeriodo(dia5, dia1), isNotNull);
    });
  });

  group('metas anuales', () {
    late MetasRepository repo;
    setUp(() => repo = MetasRepository(db));

    test('se guardan, cambian y se quitan', () async {
      expect(await repo.observar(2026).first, isNull);
      await repo.guardar(2026, 12);
      await repo.guardar(2026, 20);
      expect(await repo.observar(2026).first, 20);
      await repo.guardar(2026, null);
      expect(await repo.observar(2026).first, isNull);
    });

    test('tienen que ser positivas', () {
      expect(() => repo.guardar(2026, 0), throwsArgumentError);
    });
  });

  group('categorías', () {
    late CategoriasRepository repo;
    setUp(() => repo = CategoriasRepository(db));

    test('mayúsculas y espacios no crean duplicados, también con '
        'acentos y ñ', () async {
      final etica = await repo.obtenerOCrear('Ética');
      expect(await repo.obtenerOCrear('  ÉTICA '), etica);
      expect(await repo.obtenerOCrear('ética'), etica);
      final espana = await repo.obtenerOCrear('Historia de España');
      expect(await repo.obtenerOCrear('historia  de ESPAÑA'), espana);

      // Los acentos sí distinguen.
      expect(await repo.obtenerOCrear('Etica'), isNot(etica));

      final todas = await repo.observar().first;
      expect(
        todas.map((c) => c.nombre),
        unorderedEquals(['Etica', 'Ética', 'Historia de España']),
      );
      expect(todas.every((c) => c.origen == OrigenCategoria.manual), isTrue);
    });

    test('se asignan a libros y se borran en cascada', () async {
      final novela = await repo.obtenerOCrear(
        'Novela',
        origen: OrigenCategoria.openlibrary,
      );
      await repo.asignar(libroId, novela, true);
      await repo.asignar(libroId, novela, true);
      expect((await repo.observarDeLibro(libroId).first).single.id, novela);

      await repo.eliminar(novela);
      expect(await db.select(db.librosCategorias).get(), isEmpty);
    });

    test('un nombre vacío se rechaza', () {
      expect(() => repo.obtenerOCrear('   '), throwsArgumentError);
    });
  });
}
