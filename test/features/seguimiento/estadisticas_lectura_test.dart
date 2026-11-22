// Estadísticas de lectura: consultas SQL agregadas y cálculos puros.
import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/libro_visible.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/features/library/data/categorias_repository.dart';
import 'package:book_reader/features/seguimiento/data/estadisticas_lectura_repository.dart';
import 'package:book_reader/features/seguimiento/data/estadisticas_repository.dart';
import 'package:book_reader/features/seguimiento/domain/estadisticas_lectura.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

void main() {
  group('cálculos', () {
    test('puntaje redondeado a estrellas enteras', () {
      expect(intervaloPuntaje(1), 0);
      expect(intervaloPuntaje(1.25), 0);
      expect(intervaloPuntaje(1.5), 1);
      expect(intervaloPuntaje(3), 2);
      expect(intervaloPuntaje(4.25), 3);
      expect(intervaloPuntaje(4.5), 4);
      expect(intervaloPuntaje(5), 4);
    });

    test('rachas: la actual llega a hoy o a ayer', () {
      final hoy = DateTime(2026, 11, 13);
      final dias = [
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 2),
        DateTime(2026, 11, 3),
        DateTime(2026, 11, 3, 22), // mismo día
        DateTime(2026, 11, 11),
        DateTime(2026, 11, 12),
      ];
      expect(rachas(dias, hoy), (actual: 2, maxima: 3));
      expect(rachas(dias, DateTime(2026, 11, 20)).actual, 0);
      expect(rachas(const [], hoy), (actual: 0, maxima: 0));
    });

    test('rachas: atraviesan el cambio de mes', () {
      expect(
        rachas([
          DateTime(2026, 2, 27),
          DateTime(2026, 2, 28),
          DateTime(2026, 3, 1),
        ], DateTime(2026, 3, 1)),
        (actual: 3, maxima: 3),
      );
    });

    test('ritmo de la meta', () {
      final mitad = ritmoMeta(
        meta: 12,
        leidos: 8,
        anio: 2026,
        hoy: DateTime(2026, 7, 2, 12),
      );
      expect(mitad.esperados, closeTo(6, 0.1));
      expect(mitad.diferencia, closeTo(2, 0.1)); // adelantado
      // Faltan 4 en 6 meses (julio incluido).
      expect(mitad.porMes, closeTo(4 / 6, 0.001));

      final cumplida = ritmoMeta(
        meta: 5,
        leidos: 7,
        anio: 2026,
        hoy: DateTime(2026, 3, 1),
      );
      expect(cumplida.porMes, 0);

      final pasado = ritmoMeta(
        meta: 10,
        leidos: 4,
        anio: 2025,
        hoy: DateTime(2026, 3, 1),
      );
      expect(pasado.esperados, 10);
      expect(pasado.diferencia, -6);
    });

    test('días de una lectura: los dos extremos cuentan', () {
      final libro = Libro(
        id: 1,
        ruta: '/a',
        carpeta: '/',
        nombreArchivo: 'a',
        formato: FormatoLibro.epub,
        tamano: 1,
        modificadoMs: 0,
        titulo: 'A',
        portadaPendiente: false,
        anadidoEn: DateTime(2026),
        favorito: false,
        quitado: false,
        marcas: '{}',
      );
      expect(
        LibroLeido(
          libro: libro,
          inicio: DateTime(2026, 3, 1, 23),
          fin: DateTime(2026, 3, 2, 1),
        ).dias,
        2,
      );
    });
  });

  group('consultas', () {
    late AppDatabase db;
    late EstadisticasLecturaRepository repo;
    late int alfa, beta, gamma;

    Future<int> libro(
      String titulo, {
      String? autor,
      String? autorPropio,
      double? puntaje,
      int? paginas,
    }) async {
      final id = await insertarLibro(db, titulo, autor: autor);
      await (db.update(db.libros)..where((l) => l.id.equals(id))).write(
        LibrosCompanion(
          autorPersonalizado: Value(autorPropio),
          puntaje: Value(puntaje),
          numeroPaginas: Value(paginas),
        ),
      );
      return id;
    }

    Future<void> periodo(
      int libroId,
      DateTime inicio,
      DateTime? fin, {
      bool relectura = false,
    }) => db
        .into(db.periodosLectura)
        .insert(
          PeriodosLecturaCompanion.insert(
            libroId: libroId,
            inicio: inicio,
            fin: Value(fin),
            esRelectura: Value(relectura),
          ),
        );

    setUp(() async {
      db = baseDePrueba();
      repo = EstadisticasLecturaRepository(db);
      alfa = await libro('Alfa', autor: 'Ana', puntaje: 4.5, paginas: 300);
      beta = await libro('Beta', autor: 'ana', puntaje: 3, paginas: 500);
      gamma = await libro('Gamma', autor: 'Carlos', autorPropio: 'Carla');
      final delta = await libro('Delta');

      await periodo(alfa, DateTime(2026, 1, 10), DateTime(2026, 1, 20));
      await periodo(
        alfa,
        DateTime(2026, 3, 1),
        DateTime(2026, 3, 2),
        relectura: true,
      );
      await periodo(beta, DateTime(2025, 12, 1), DateTime(2026, 2, 5));
      await periodo(gamma, DateTime(2025, 6, 1), DateTime(2025, 6, 30));
      await periodo(delta, DateTime(2026, 4, 1), null); // en curso

      final categorias = CategoriasRepository(db);
      final fantasia = await categorias.obtenerOCrear('Fantasía');
      final juvenil = await categorias.obtenerOCrear('Juvenil');
      final historia = await categorias.obtenerOCrear('Historia');
      await categorias.asignar(alfa, fantasia, true);
      await categorias.asignar(alfa, juvenil, true);
      await categorias.asignar(beta, fantasia, true);
      await categorias.asignar(gamma, historia, true);
    });
    tearDown(() => db.close());

    const anio2026 = FiltroEstadisticas(anio: 2026);
    const sinRelecturas = FiltroEstadisticas(anio: 2026, relecturas: false);

    test('por mes: cuenta en el mes en que termina cada período', () async {
      expect(await repo.porMes(2026, relecturas: true).first, [
        1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, //
      ]);
      expect((await repo.porMes(2026, relecturas: false).first)[2], 0);
    });

    test('por año, sin contar las lecturas en curso', () async {
      expect(await repo.porAnio(relecturas: true).first, {2025: 1, 2026: 3});
    });

    test('libros leídos de un mes y de una categoría', () async {
      final enero = await repo.lecturas(anio2026, mes: 1).first;
      expect(enero.map((l) => l.libro.titulo), ['Alfa']);

      final fantasia = await db
          .select(db.categorias)
          .get()
          .then((c) => c.firstWhere((x) => x.nombre == 'Fantasía').id);
      final deFantasia = await repo
          .lecturas(anio2026, categoriaId: fantasia)
          .first;
      expect(deFantasia.map((l) => l.libro.titulo), ['Alfa', 'Beta', 'Alfa']);
    });

    test('puntajes: cada libro una vez aunque se relea', () async {
      final p = await repo.puntajes(anio2026).first;
      expect(p.promedio, 3.75);
      expect(p.histograma, [0, 0, 1, 0, 1]); // 3 y 4,5 (≈ 5)
      expect(p.mejores.map((l) => l.titulo), ['Alfa', 'Beta']);
    });

    test('terminados sin lectura con fecha: cuentan en puntajes y autores '
        'en el año en que se marcaron', () async {
      final sinFecha = await libro('Épsilon', autor: 'Ana', puntaje: 5);
      Future<void> marcar(EstadoLectura estado, int ms) =>
          (db.update(db.libros)..where((l) => l.id.equals(sinFecha))).write(
            LibrosCompanion(
              estado: Value(estado),
              marcas: Value('{"estado":$ms}'),
            ),
          );

      // Marcado en 2026.
      await marcar(
        EstadoLectura.terminado,
        DateTime(2026, 11, 20).millisecondsSinceEpoch,
      );
      var p = await repo.puntajes(anio2026).first;
      expect(p.histograma, [0, 0, 1, 0, 2]);
      expect(p.mejores.first.titulo, 'Épsilon');
      expect(
        (await repo.autores(anio2026).first).first,
        isA<AutorLeido>().having((a) => a.libros, 'libros', 3),
      );
      // Sin mes: no entra en los gráficos por mes ni en las lecturas.
      expect(await repo.porMes(2026, relecturas: true).first, [
        1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, //
      ]);
      expect((await repo.resumen(anio2026).first).lecturas, 3);

      // Otro año: no cuenta en 2026, sí en "Todo el tiempo".
      await marcar(
        EstadoLectura.terminado,
        DateTime(2025, 3, 1).millisecondsSinceEpoch,
      );
      p = await repo.puntajes(anio2026).first;
      expect(p.histograma, [0, 0, 1, 0, 1]);
      p = await repo.puntajes(const FiltroEstadisticas()).first;
      expect(p.histograma, [0, 0, 1, 0, 2]);

      // Fecha desconocida (datos de antes de la v8): solo "Todo el tiempo".
      await marcar(EstadoLectura.terminado, 0);
      expect((await repo.puntajes(anio2026).first).histograma.last, 1);
      expect(
        (await repo.puntajes(const FiltroEstadisticas()).first).histograma.last,
        2,
      );

      // Con una lectura con fecha ya no se cuenta aparte (sin duplicados).
      await marcar(
        EstadoLectura.terminado,
        DateTime(2026, 11, 20).millisecondsSinceEpoch,
      );
      await periodo(sinFecha, DateTime(2026, 6, 1), DateTime(2026, 6, 9));
      expect((await repo.puntajes(anio2026).first).histograma.last, 2);

      // Si no está terminado, no cuenta.
      await (db.delete(
        db.periodosLectura,
      )..where((p) => p.libroId.equals(sinFecha))).go();
      await marcar(
        EstadoLectura.leyendo,
        DateTime(2026, 11, 20).millisecondsSinceEpoch,
      );
      expect((await repo.puntajes(anio2026).first).histograma.last, 1);
    });

    test('categorías con su porcentaje sobre las lecturas', () async {
      final c = await repo.categorias(anio2026).first;
      expect(c.map((x) => (x.nombre, x.lecturas)), [
        ('Fantasía', 3),
        ('Juvenil', 2),
      ]);
      expect(c.first.porcentaje, 100);
      expect(c[1].porcentaje, closeTo(66.7, 0.1));
      expect(
        await repo.categorias(const FiltroEstadisticas(anio: 2024)).first,
        isEmpty,
      );
    });

    test('autores: agrupados sin mayúsculas y con el personalizado', () async {
      final todos = await repo.autores(const FiltroEstadisticas()).first;
      expect(todos.map((a) => (a.nombre, a.libros, a.promedio)), [
        ('Ana', 2, 3.75),
        ('Carla', 1, null),
      ]);
    });

    test('resumen: páginas, récords y relecturas', () async {
      final r = await repo.resumen(anio2026, hoy: DateTime(2026, 11, 13)).first;
      expect(r.lecturas, 3);
      expect(r.paginas, 1100); // Alfa dos veces + Beta
      expect(r.librosConPaginas, 3);
      expect(r.masLargo?.titulo, 'Beta');
      expect(r.masRapida?.libro.titulo, 'Alfa');
      expect(r.masRapida?.dias, 2);
      expect(r.masLenta?.libro.titulo, 'Beta');

      final sin = await repo
          .resumen(sinRelecturas, hoy: DateTime(2026, 11, 13))
          .first;
      expect(sin.lecturas, 2);
    });

    test('resumen y tiempo: sesiones, rachas y últimos días', () async {
      final sesiones = EstadisticasRepository(db);
      for (final (dia, segundos) in [
        (DateTime(2026, 11, 10, 20), 600),
        (DateTime(2026, 11, 11, 21), 1200),
        (DateTime(2026, 11, 12, 9), 300),
        (DateTime(2026, 5, 1, 9), 60),
        (DateTime(2025, 5, 1, 9), 999),
      ]) {
        await sesiones.guardarSesion(
          libroId: alfa,
          inicio: dia,
          segundos: segundos,
          unidades: 10,
        );
      }
      final hoy = DateTime(2026, 11, 13, 8);
      final r = await repo.resumen(anio2026, hoy: hoy).first;
      expect(r.segundos, 2160);
      expect((r.rachaActual, r.rachaMaxima), (3, 3));

      final t = await repo.tiempo(anio2026, hoy: hoy).first;
      expect(t.sesiones, 4);
      expect(t.unidadesPorSesion, 10);
      expect(t.ultimosDias, hasLength(14));
      expect(t.ultimosDias.last.dia, DateTime(2026, 11, 13));
      expect(t.ultimosDias[12].segundos, 300); // 12 de noviembre
      expect(t.porLibro.single.libro.tituloVisible, 'Alfa');

      final todo = await repo
          .tiempo(const FiltroEstadisticas(), hoy: hoy)
          .first;
      expect(todo.segundos, 3159);
    });

    test('se actualiza al terminar otra lectura', () async {
      final emisiones = repo
          .porMes(2026, relecturas: true)
          .map((m) => m[10])
          .distinct();
      final esperadas = expectLater(emisiones, emitsInOrder([0, 1]));
      await pumpEventQueue();
      await periodo(gamma, DateTime(2026, 11, 1), DateTime(2026, 11, 5));
      await esperadas;
    });
  });
}
