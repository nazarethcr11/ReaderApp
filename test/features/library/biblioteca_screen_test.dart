import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/database_provider.dart';
import 'package:book_reader/core/database/preferencias_repository.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/core/storage/acceso_almacenamiento.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/data/servicio_escaneo.dart';
import 'package:book_reader/features/library/presentation/biblioteca_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/base_de_prueba.dart';

/// Preferencias en memoria: la pantalla no toca la base de datos.
class _PreferenciasFalsas implements PreferenciasRepository {
  final _valores = <String, String>{};

  @override
  Future<String?> leer(String clave) async => _valores[clave];

  @override
  Future<bool> leerBool(String clave) async => _valores[clave] == 'true';

  @override
  Future<void> guardar(String clave, String valor) async =>
      _valores[clave] = valor;

  @override
  Future<void> guardarBool(String clave, bool valor) =>
      guardar(clave, valor.toString());

  @override
  Future<void> borrar(String clave) async => _valores.remove(clave);
}

class _AccesoConcedido extends AccesoAlmacenamiento {
  @override
  Future<EstadoAcceso> build() async => const EstadoAcceso(
    permiso: EstadoPermiso.concedido,
    usaAccesoTotal: true,
    onboardingCompletado: true,
    soloCarpetas: false,
  );
}

/// El escáner real lanzaría un Isolate y código nativo.
class _EscaneoInactivo extends Escaneo {
  @override
  Future<void> escanearAlEntrar() async {}

  @override
  Future<void> escanear() async {}
}

/// Abre la Biblioteca sobre una base de datos en memoria (las consultas SQL
/// son las reales) preparada con [preparar].
Future<void> abrirBiblioteca(
  WidgetTester tester,
  Future<void> Function(AppDatabase db) preparar,
) async {
  final db = baseDePrueba();
  await preparar(db);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        accesoProvider.overrideWith(_AccesoConcedido.new),
        escaneoProvider.overrideWith(_EscaneoInactivo.new),
        preferenciasRepositoryProvider.overrideWithValue(_PreferenciasFalsas()),
      ],
      child: const MaterialApp(home: BibliotecaScreen()),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(db.close);
}

/// Desmonta la pantalla para que drift cierre sus consultas antes de que
/// el test compruebe que no quedan temporizadores pendientes.
Future<void> cerrar(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
}

Future<void> tresLibros(AppDatabase db) async {
  await insertarLibro(db, 'Don Quijote', autor: 'Cervantes');
  await insertarLibro(db, 'La Regenta', autor: 'Clarín');
  final manual = await insertarLibro(
    db,
    'Manual técnico',
    formato: FormatoLibro.pdf,
  );
  await BibliotecaRepository(db)
      .guardarProgreso(manual, posicion: '4', progreso: 0.4);
}

Future<void> abrirFiltros(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.tune));
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, Finder boton) async {
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra todos los libros, sin chips de sección ni de formato', (
    tester,
  ) async {
    await abrirBiblioteca(tester, tresLibros);

    expect(find.text('Don Quijote'), findsOneWidget);
    expect(find.text('La Regenta'), findsOneWidget);
    expect(find.text('Manual técnico'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(FilterChip), findsNothing);
    expect(find.byTooltip('Filtros'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('el filtro por tipo se aplica, se cuenta en el badge y se '
      'quita desde la línea de filtros', (tester) async {
    await abrirBiblioteca(tester, tresLibros);
    await abrirFiltros(tester);

    // Cada formato presente, con su número de libros.
    expect(find.widgetWithText(FilterChip, 'EPUB · 2'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'PDF · 1'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'MOBI · 0'), findsNothing);

    await tocar(tester, find.text('EPUB · 2'));
    await tocar(tester, find.text('Aplicar'));

    expect(find.text('Manual técnico'), findsOneWidget);
    expect(find.text('Don Quijote'), findsNothing);
    expect(find.byTooltip('Filtros (1 activo)'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tocar(tester, find.byTooltip('Quitar «PDF»'));
    expect(find.text('Don Quijote'), findsOneWidget);
    expect(find.byTooltip('Filtros'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('"Ninguno" desactiva Aplicar hasta elegir un tipo', (
    tester,
  ) async {
    await abrirBiblioteca(tester, tresLibros);
    await abrirFiltros(tester);

    await tocar(tester, find.text('Ninguno'));
    final aplicar = find.widgetWithText(FilledButton, 'Aplicar');
    expect(tester.widget<FilledButton>(aplicar).onPressed, isNull);
    expect(find.text('Elige al menos un tipo.'), findsOneWidget);

    await tocar(tester, find.text('PDF · 1'));
    expect(tester.widget<FilledButton>(aplicar).onPressed, isNotNull);
    await cerrar(tester);
  });

  testWidgets('un atajo de fechas filtra por fecha añadido y "Limpiar" lo '
      'quita', (tester) async {
    await abrirBiblioteca(tester, (db) async {
      await insertarLibro(db, 'Nuevo', anadido: DateTime.now());
      await insertarLibro(db, 'Viejo', anadido: DateTime(2020));
    });

    await abrirFiltros(tester);
    await tocar(tester, find.text('Últimos 7 días'));
    await tocar(tester, find.text('Aplicar'));

    expect(find.text('Nuevo'), findsOneWidget);
    expect(find.text('Viejo'), findsNothing);
    expect(find.text('Últimos 7 días'), findsOneWidget);

    await abrirFiltros(tester);
    await tocar(tester, find.text('Limpiar'));
    expect(find.text('Viejo'), findsOneWidget);
    expect(find.byTooltip('Filtros'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('la búsqueda no distingue acentos y se combina con los '
      'filtros', (tester) async {
    await abrirBiblioteca(tester, tresLibros);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'clarin');
    await tester.pumpAndSettle();
    expect(find.text('La Regenta'), findsOneWidget);
    expect(find.text('Don Quijote'), findsNothing);

    // Con un filtro que la excluye, no queda nada.
    await abrirFiltros(tester);
    await tocar(tester, find.text('EPUB · 2'));
    await tocar(tester, find.text('Aplicar'));
    expect(find.text('Sin resultados'), findsOneWidget);
    expect(find.text('Quitar filtros'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('sin libros explica cómo añadirlos', (tester) async {
    await abrirBiblioteca(tester, (_) async {});

    expect(find.text('No se encontraron libros'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('se puede cambiar entre cuadrícula y lista', (tester) async {
    await abrirBiblioteca(tester, tresLibros);
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.view_list));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
    // La lista muestra además el formato, el tamaño y el avance de cada libro.
    expect(find.textContaining('PDF · '), findsOneWidget);
    expect(find.textContaining('40 % leído'), findsOneWidget);
    await cerrar(tester);
  });
}
