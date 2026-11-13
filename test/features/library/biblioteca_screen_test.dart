import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/preferencias_repository.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/core/storage/acceso_almacenamiento.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/data/servicio_escaneo.dart';
import 'package:book_reader/features/library/presentation/biblioteca_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

Libro libro(
  int id,
  String titulo, {
  String? autor,
  FormatoLibro formato = FormatoLibro.epub,
  bool favorito = false,
}) {
  return Libro(
    id: id,
    ruta: '/libros/$id.${formato.extension}',
    carpeta: '/libros',
    nombreArchivo: '$id.${formato.extension}',
    formato: formato,
    tamano: 1024 * id,
    modificadoMs: 0,
    titulo: titulo,
    autor: autor,
    portadaPendiente: false,
    anadidoEn: DateTime(2026, 1, id),
    estado: EstadoLectura.porLeer,
    favorito: favorito,
    quitado: false,
  );
}

Future<void> abrirBiblioteca(WidgetTester tester, List<Libro> libros) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        librosProvider.overrideWith((ref) => Stream.value(libros)),
        // El avance viene de progreso_lectura, aparte de los libros.
        progresosProvider.overrideWith((ref) => Stream.value({3: 0.4})),
        accesoProvider.overrideWith(_AccesoConcedido.new),
        escaneoProvider.overrideWith(_EscaneoInactivo.new),
        preferenciasRepositoryProvider.overrideWithValue(_PreferenciasFalsas()),
      ],
      child: const MaterialApp(home: BibliotecaScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final libros = [
    libro(1, 'Don Quijote', autor: 'Cervantes', favorito: true),
    libro(2, 'La Regenta', autor: 'Clarín'),
    libro(3, 'Manual técnico', formato: FormatoLibro.pdf),
  ];

  testWidgets('muestra los libros y un chip por formato presente', (
    tester,
  ) async {
    await abrirBiblioteca(tester, libros);

    expect(find.text('Don Quijote'), findsOneWidget);
    expect(find.text('La Regenta'), findsOneWidget);
    expect(find.text('Manual técnico'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'EPUB'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'PDF'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'MOBI'), findsNothing);
  });

  testWidgets('la sección Favoritos y el chip de formato filtran', (
    tester,
  ) async {
    await abrirBiblioteca(tester, libros);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('Don Quijote'), findsOneWidget);
    expect(find.text('La Regenta'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Todos'));
    await tester.tap(find.widgetWithText(FilterChip, 'PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Manual técnico'), findsOneWidget);
    expect(find.text('Don Quijote'), findsNothing);
  });

  testWidgets('la búsqueda encuentra por autor sin importar los acentos', (
    tester,
  ) async {
    await abrirBiblioteca(tester, libros);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'clarin');
    await tester.pumpAndSettle();

    expect(find.text('La Regenta'), findsOneWidget);
    expect(find.text('Don Quijote'), findsNothing);
  });

  testWidgets('sin libros explica cómo añadirlos', (tester) async {
    await abrirBiblioteca(tester, const []);

    expect(find.text('No se encontraron libros'), findsOneWidget);
  });

  testWidgets('se puede cambiar entre cuadrícula y lista', (tester) async {
    await abrirBiblioteca(tester, libros);
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.view_list));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
    // La lista muestra además el formato, el tamaño y el avance de cada libro.
    expect(find.textContaining('PDF · '), findsOneWidget);
    expect(find.textContaining('40 % leído'), findsOneWidget);
  });
}
