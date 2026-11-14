import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/database_provider.dart';
import 'package:book_reader/core/widgets/estrellas_puntaje.dart';
import 'package:book_reader/features/library/presentation/coleccion_screen.dart';
import 'package:book_reader/features/library/presentation/colecciones_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/base_de_prueba.dart';

/// Abre Colecciones (con sus subrutas) sobre una base en memoria preparada
/// con [preparar].
Future<AppDatabase> abrirColecciones(
  WidgetTester tester,
  Future<void> Function(AppDatabase db) preparar,
) async {
  final db = baseDePrueba();
  addTearDown(db.close);
  await preparar(db);
  final router = GoRouter(
    initialLocation: '/colecciones',
    routes: [
      GoRoute(
        path: '/colecciones',
        builder: (_, _) => const ColeccionesScreen(),
        routes: [
          GoRoute(
            path: 'sistema/:tipo',
            builder: (_, estado) => ColeccionScreen.sistemaPorNombre(
              estado.pathParameters['tipo']!,
            ),
          ),
          GoRoute(
            path: ':id',
            builder: (_, estado) => ColeccionScreen(
              coleccionId: int.parse(estado.pathParameters['id']!),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

/// Desmonta todo para que drift cierre sus consultas.
Future<void> cerrar(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
}

Future<int> libroCon(
  AppDatabase db,
  String titulo, {
  EstadoLectura? estado,
  bool favorito = false,
  double? puntaje,
}) async {
  final id = await insertarLibro(db, titulo);
  await (db.update(db.libros)..where((l) => l.id.equals(id))).write(
    LibrosCompanion(
      estado: Value(estado),
      favorito: Value(favorito),
      puntaje: Value(puntaje),
    ),
  );
  return id;
}

void main() {
  testWidgets('las cuatro del sistema van arriba, en orden, con su contador '
      'y sin botón de borrar', (tester) async {
    await abrirColecciones(tester, (db) async {
      await libroCon(db, 'Uno', estado: EstadoLectura.leyendo);
      await libroCon(db, 'Dos', estado: EstadoLectura.leyendo, favorito: true);
      await libroCon(db, 'Tres', estado: EstadoLectura.terminado);
      await db
          .into(db.colecciones)
          .insert(
            ColeccionesCompanion.insert(nombre: 'Novela', clave: 'novela'),
          );
    });

    final nombres = [
      'Leyendo',
      'Por leer',
      'Terminados',
      'Favoritos',
      'Novela',
    ];
    final alturas = [
      for (final nombre in nombres) tester.getTopLeft(find.text(nombre)).dy,
    ];
    expect(alturas, orderedEquals([...alturas]..sort()));

    expect(find.text('2 libros'), findsOneWidget); // Leyendo
    expect(find.text('1 libro'), findsNWidgets(2)); // Terminados y Favoritos
    expect(find.text('0 libros'), findsNWidgets(2)); // Por leer y Novela
    // Solo la colección propia se puede borrar.
    expect(find.byTooltip('Eliminar colección'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('Terminados muestra el puntaje en estrellas y la fecha de fin', (
    tester,
  ) async {
    await abrirColecciones(tester, (db) async {
      final id = await libroCon(
        db,
        'Acabado',
        estado: EstadoLectura.terminado,
        puntaje: 4.5,
      );
      await db
          .into(db.periodosLectura)
          .insert(
            PeriodosLecturaCompanion.insert(
              libroId: id,
              inicio: DateTime(2026, 10, 1),
              fin: Value(DateTime(2026, 10, 20, 21)),
            ),
          );
      await libroCon(db, 'Sin nota', estado: EstadoLectura.terminado);
    });

    await tester.tap(find.text('Terminados'));
    await tester.pumpAndSettle();

    expect(find.text('Acabado'), findsOneWidget);
    expect(find.byType(EstrellasPuntaje), findsOneWidget);
    expect(find.text('Terminado el 20/10/2026'), findsOneWidget);
    expect(find.text('Sin puntaje'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('el aviso de la migración se muestra hasta pulsar '
      '"Entendido"', (tester) async {
    final db = await abrirColecciones(tester, (db) async {
      await db
          .into(db.preferencias)
          .insert(
            PreferenciasCompanion.insert(
              clave: claveAvisoColecciones,
              valor: 'Se han renombrado: «ciencia» → «ciencia (2)».',
            ),
          );
    });

    expect(find.textContaining('«ciencia (2)»'), findsOneWidget);
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();

    expect(find.textContaining('«ciencia (2)»'), findsNothing);
    final quedan = await db.select(db.preferencias).get();
    expect(quedan, isEmpty);
    await cerrar(tester);
  });

  testWidgets('crear una colección que ya existe (con otras mayúsculas) o con '
      'el nombre de una del sistema avisa', (tester) async {
    await abrirColecciones(tester, (db) async {
      await db
          .into(db.colecciones)
          .insert(
            ColeccionesCompanion.insert(nombre: 'Novela', clave: 'novela'),
          );
    });

    Future<void> crear(String nombre) async {
      await tester.tap(find.text('Nueva colección'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), nombre);
      await tester.tap(find.text('Crear'));
      await tester.pumpAndSettle();
    }

    await crear('NOVELA');
    expect(find.text('Ya existe la colección «Novela».'), findsOneWidget);
    expect(find.text('NOVELA'), findsNothing);

    await crear('favoritos');
    expect(find.textContaining('es una colección del sistema'), findsOneWidget);
    await cerrar(tester);
  });
}
