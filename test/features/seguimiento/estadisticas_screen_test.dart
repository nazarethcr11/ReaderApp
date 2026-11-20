import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/database_provider.dart';
import 'package:book_reader/features/library/data/categorias_repository.dart';
import 'package:book_reader/features/seguimiento/data/metas_repository.dart';
import 'package:book_reader/features/seguimiento/presentation/estadisticas_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/base_de_prueba.dart';

void main() {
  late AppDatabase db;

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: EstadisticasScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> cerrar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await db.close();
  }

  setUp(() => db = baseDePrueba());

  testWidgets('sin lecturas ni sesiones muestra un estado vacío amable', (
    tester,
  ) async {
    await abrir(tester);
    expect(find.text('Tus estadísticas empezarán pronto'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('la meta se fija desde su diálogo sin romper nada', (
    tester,
  ) async {
    final anio = DateTime.now().year;
    final id = await insertarLibro(db, 'Leído');
    await db
        .into(db.periodosLectura)
        .insert(
          PeriodosLecturaCompanion.insert(
            libroId: id,
            inicio: DateTime(anio, 1, 2),
            fin: Value(DateTime(anio, 1, 9)),
          ),
        );
    await abrir(tester);

    await tester.tap(find.text('Fijar meta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '10');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('1 de 10 libros'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('con un libro terminado este año muestra las tarjetas', (
    tester,
  ) async {
    final anio = DateTime.now().year;
    final id = await insertarLibro(db, 'Leído', autor: 'Autora');
    await (db.update(db.libros)..where((l) => l.id.equals(id))).write(
      const LibrosCompanion(puntaje: Value(4.5), numeroPaginas: Value(320)),
    );
    await db
        .into(db.periodosLectura)
        .insert(
          PeriodosLecturaCompanion.insert(
            libroId: id,
            inicio: DateTime(anio, 1, 2),
            fin: Value(DateTime(anio, 1, 9)),
          ),
        );
    final categorias = CategoriasRepository(db);
    await categorias.asignar(
      id,
      await categorias.obtenerOCrear('Ensayo'),
      true,
    );
    await MetasRepository(db).guardar(anio, 12);

    await abrir(tester);

    // En el selector y en el gráfico por año.
    expect(find.widgetWithText(ChoiceChip, '$anio'), findsOneWidget);
    expect(find.text('1 de 12 libros'), findsOneWidget);
    expect(find.text('Libros leídos por mes'), findsOneWidget);
    expect(find.text('Puntajes'), findsOneWidget);
    expect(find.text('4,5'), findsWidgets);
    expect(find.text('Ensayo'), findsOneWidget);
    expect(find.text('Autora'), findsOneWidget);
    expect(find.text('320'), findsOneWidget); // páginas leídas

    // "Todo el tiempo" quita lo que depende de un año.
    await tester.tap(find.text('Todo el tiempo'));
    await tester.pumpAndSettle();
    expect(find.text('Libros leídos por mes'), findsNothing);
    expect(find.textContaining('de 12 libros'), findsNothing);
    expect(find.text('Resumen'), findsOneWidget);
    await cerrar(tester);
  });
}
