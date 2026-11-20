import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/database_provider.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/domain/recorte_portada.dart';
import 'package:book_reader/features/library/presentation/detalle/detalle_libro_screen.dart';
import 'package:book_reader/features/library/presentation/detalle/secciones_detalle.dart';
import 'package:book_reader/features/library/presentation/detalle/selector_puntaje.dart';
import 'package:book_reader/features/seguimiento/data/estadisticas_repository.dart';
import 'package:book_reader/features/seguimiento/data/periodos_repository.dart';
import 'package:book_reader/features/seguimiento/domain/servicio_estado_lectura.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../helpers/base_de_prueba.dart';

void main() {
  group('recorte de portada', () {
    test('ajustarRecorte redondea y mete el recorte en la imagen', () {
      expect(
        ajustarRecorte(
          x: -10.4,
          y: 20.6,
          ancho: 200.4,
          alto: 300.2,
          anchoImagen: 150,
          altoImagen: 400,
        ),
        (x: 0, y: 21, ancho: 150, alto: 300),
      );
      // Si se sale por la derecha o por abajo, se desplaza hacia dentro.
      expect(
        ajustarRecorte(
          x: 90,
          y: 390,
          ancho: 20,
          alto: 30,
          anchoImagen: 100,
          altoImagen: 400,
        ),
        (x: 80, y: 370, ancho: 20, alto: 30),
      );
    });

    test('recortarPortada recorta, reduce y devuelve JPEG', () {
      // Mitad izquierda roja y derecha azul.
      final original = img.Image(width: 400, height: 1200);
      for (final pixel in original) {
        pixel
          ..r = pixel.x < 200 ? 255 : 0
          ..g = 0
          ..b = pixel.x < 200 ? 0 : 255;
      }
      final png = img.encodePng(original);

      final jpeg = recortarPortada(png, (
        x: 200,
        y: 0,
        ancho: 200,
        alto: 300,
      ), altoMaximo: 150);
      final resultado = img.decodeJpg(jpeg)!;
      expect(resultado.height, 150);
      expect(resultado.width, 100);
      // Solo la parte azul.
      final centro = resultado.getPixel(50, 75);
      expect(centro.b, greaterThan(200));
      expect(centro.r, lessThan(60));
    });

    test('el recorte funciona en otro isolate', () async {
      final png = img.encodePng(img.Image(width: 60, height: 90));
      final jpeg = await recortarPortadaEnSegundoPlano(png, (
        x: 0,
        y: 0,
        ancho: 60,
        alto: 90,
      ));
      expect(img.decodeJpg(jpeg)!.width, 60);
    });

    test('recortarPortada rechaza lo que no es una imagen', () {
      expect(
        () => recortarPortada(Uint8List.fromList([1, 2, 3]), (
          x: 0,
          y: 0,
          ancho: 1,
          alto: 1,
        )),
        throwsFormatException,
      );
    });
  });

  test('puntajeEnPosicion va en cuartos de estrella, de 1 a 5', () {
    expect(puntajeEnPosicion(0), 1);
    expect(puntajeEnPosicion(0.1), 1); // media estrella → mínimo 1
    expect(puntajeEnPosicion(0.61), 3.25);
    expect(puntajeEnPosicion(0.85), 4.25);
    expect(puntajeEnPosicion(1), 5);
    expect(puntajeEnPosicion(1.4), 5);
  });

  test('diasDePeriodo cuenta los dos extremos', () {
    expect(diasDePeriodo(DateTime(2026, 3, 1, 22), DateTime(2026, 3, 1, 8)), 1);
    expect(diasDePeriodo(DateTime(2026, 3, 1), DateTime(2026, 3, 20)), 20);
  });

  group('datos de la ficha', () {
    late AppDatabase db;
    setUp(() => db = baseDePrueba());
    tearDown(() => db.close());

    test(
      'instantánea y restaurar deshacen un cambio de estado completo',
      () async {
        final id = await insertarLibro(db, 'Libro');
        var ahora = DateTime(2026, 5, 1);
        final servicio = ServicioEstadoLectura(db, reloj: () => ahora);
        await servicio.cambiarEstado(id, EstadoLectura.leyendo);

        final antes = await servicio.instantanea(id);
        ahora = DateTime(2026, 5, 9);
        await servicio.cambiarEstado(id, EstadoLectura.terminado);
        await servicio.guardarPuntaje(id, 4.5);
        await servicio.restaurar(antes);

        final libro = await BibliotecaRepository(db).obtenerLibro(id);
        expect(libro!.estado, EstadoLectura.leyendo);
        expect(libro.puntaje, isNull);
        final periodos = await db.select(db.periodosLectura).get();
        expect(periodos, hasLength(1));
        expect(periodos.single.id, antes.periodos.single.id);
        expect(periodos.single.fin, isNull);
      },
    );

    test('el tiempo total suma las sesiones del libro', () async {
      final id = await insertarLibro(db, 'Libro');
      final otro = await insertarLibro(db, 'Otro');
      final estadisticas = EstadisticasRepository(db);
      for (final (libro, segundos) in [(id, 3600), (id, 3900), (otro, 60)]) {
        await estadisticas.guardarSesion(
          libroId: libro,
          inicio: DateTime(2026, 5, 1),
          segundos: segundos,
          unidades: 1,
        );
      }
      expect(await estadisticas.observarSegundosDeLibro(id).first, 7500);
      expect(await estadisticas.observarSegundosDeLibro(999).first, 0);
    });

    test('un período borrado se repone con el mismo id', () async {
      final id = await insertarLibro(db, 'Libro');
      final periodos = PeriodosRepository(db);
      final guardado = await periodos.crear(
        libroId: id,
        inicio: DateTime(2026, 1, 1),
        fin: DateTime(2026, 1, 9),
      );
      final original = await (db.select(
        db.periodosLectura,
      )..where((p) => p.id.equals(guardado.id))).getSingle();
      await periodos.eliminar(guardado.id);
      expect(await db.select(db.borrados).get(), hasLength(1));
      await periodos.reponer(original);
      final repuesto = await db.select(db.periodosLectura).getSingle();
      // Mismo período (id y uuid incluidos); solo cambia la hora de cambio,
      // para que la reposición gane al borrado.
      expect(
        repuesto.copyWith(actualizadoMs: original.actualizadoMs),
        original,
      );
      expect(
        repuesto.actualizadoMs,
        greaterThanOrEqualTo(original.actualizadoMs),
      );
      expect(await db.select(db.borrados).get(), isEmpty);
    });
  });

  group('pantalla', () {
    late AppDatabase db;
    late int id;

    Future<void> abrir(WidgetTester tester) async {
      // Alta para que toda la ficha quepa sin desplazarse.
      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(home: DetalleLibroScreen(libroId: id)),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> cerrar(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await db.close();
    }

    Future<Libro> libro() async =>
        (await BibliotecaRepository(db).obtenerLibro(id))!;

    setUp(() async {
      db = baseDePrueba();
      id = await insertarLibro(db, 'El archivo', autor: 'Autora');
    });

    testWidgets('sin portada muestra el título y "Añadir portada"', (
      tester,
    ) async {
      await abrir(tester);
      expect(find.text('Añadir portada'), findsOneWidget);
      // En la portada provisional y en el bloque de título.
      expect(find.text('El archivo'), findsNWidgets(2));
      expect(find.text('Autora'), findsOneWidget);
      await cerrar(tester);
    });

    testWidgets('editar el título lo guarda como personalizado, se puede '
        'deshacer y restaurar', (tester) async {
      await abrir(tester);
      await tester.tap(find.byTooltip('Editar título y autor'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Mi título');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect((await libro()).tituloPersonalizado, 'Mi título');
      expect((await libro()).titulo, 'El archivo');
      expect(find.text('Mi título'), findsWidgets);
      expect(find.text('Restaurar original'), findsOneWidget);

      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect((await libro()).tituloPersonalizado, isNull);
      expect(find.text('Restaurar original'), findsNothing);
      await cerrar(tester);
    });

    testWidgets('el estado se cambia con el selector (con su período) y se '
        'puede deshacer', (tester) async {
      await abrir(tester);
      await tester.tap(find.text('Leyendo'));
      await tester.pumpAndSettle();

      expect((await libro()).estado, EstadoLectura.leyendo);
      expect(find.text('En curso'), findsOneWidget);

      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect((await libro()).estado, isNull);
      expect(await db.select(db.periodosLectura).get(), isEmpty);
      expect(find.text('En curso'), findsNothing);
      await cerrar(tester);
    });

    testWidgets('el puntaje solo se puede poner si se terminó alguna vez', (
      tester,
    ) async {
      await abrir(tester);
      expect(find.text('Podrás puntuarlo cuando lo termines.'), findsOneWidget);
      final estrellas = find.byType(SelectorPuntaje);
      await tester.tapAt(tester.getTopLeft(estrellas) + const Offset(150, 20));
      await tester.pumpAndSettle();
      expect((await libro()).puntaje, isNull);

      await (db.update(db.libros)..where((l) => l.id.equals(id))).write(
        const LibrosCompanion(estado: Value(EstadoLectura.terminado)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Podrás puntuarlo cuando lo termines.'), findsNothing);

      // 150 px de 200 (5 estrellas de 40): 3,75.
      await tester.tapAt(tester.getTopLeft(estrellas) + const Offset(150, 20));
      await tester.pumpAndSettle();
      expect((await libro()).puntaje, 3.75);
      expect(find.text('3,75'), findsOneWidget);

      await tester.tap(find.text('Borrar puntaje'));
      await tester.pumpAndSettle();
      expect((await libro()).puntaje, isNull);
      await cerrar(tester);
    });

    testWidgets('añadir una lectura pasada cuenta como leído', (tester) async {
      await abrir(tester);
      expect(find.text('Aún no lo has terminado'), findsOneWidget);

      await tester.tap(find.text('Añadir lectura'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Leído 1 vez'), findsOneWidget);
      expect(find.text('1 día'), findsOneWidget);
      expect(await db.select(db.periodosLectura).get(), hasLength(1));
      await cerrar(tester);
    });

    testWidgets('las categorías se añaden y se quitan', (tester) async {
      await abrir(tester);
      await tester.tap(find.widgetWithText(ActionChip, 'Añadir'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Ensayo');
      await tester.tap(find.widgetWithText(FilledButton, 'Añadir'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(InputChip, 'Ensayo'), findsOneWidget);
      await tester.tap(find.byTooltip('Quitar «Ensayo»'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(InputChip, 'Ensayo'), findsNothing);
      await cerrar(tester);
    });

    testWidgets('muestra el tiempo total y la información del archivo', (
      tester,
    ) async {
      await EstadisticasRepository(db).guardarSesion(
        libroId: id,
        inicio: DateTime(2026, 5, 1),
        segundos: 2 * 3600 + 5 * 60,
        unidades: 1,
      );
      await abrir(tester);
      expect(find.text('2 h 05 min'), findsOneWidget);

      await tester.tap(find.text('Información del archivo'));
      await tester.pumpAndSettle();
      expect(find.text('EPUB'), findsOneWidget);
      expect(find.byTooltip('Copiar la ruta'), findsOneWidget);
      await cerrar(tester);
    });
  });
}
