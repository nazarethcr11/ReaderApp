// Consultas SQL de la Biblioteca (filtros, búsqueda, orden, conteos).
import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/database/libro_visible.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/features/library/data/biblioteca_repository.dart';
import 'package:book_reader/features/library/domain/consulta_biblioteca.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/base_de_prueba.dart';

void main() {
  late AppDatabase db;
  late BibliotecaRepository repo;

  setUp(() {
    db = baseDePrueba();
    repo = BibliotecaRepository(db);
  });
  tearDown(() => db.close());

  Future<int> libro(
    String titulo, {
    String? autor,
    FormatoLibro formato = FormatoLibro.epub,
    DateTime? anadido,
    int modificadoMs = 0,
    DateTime? ultimaLectura,
    String? tituloPersonalizado,
    bool quitado = false,
    DateTime? noDisponible,
    String? hash,
    int tamano = 1024,
    String? archivo,
  }) => insertarLibro(
    db,
    titulo,
    autor: autor,
    formato: formato,
    anadido: anadido,
    modificadoMs: modificadoMs,
    ultimaLectura: ultimaLectura,
    tituloPersonalizado: tituloPersonalizado,
    quitado: quitado,
    noDisponible: noDisponible,
    hash: hash,
    tamano: tamano,
    archivo: archivo,
  );

  Future<List<String>> titulos([
    ConsultaBiblioteca consulta = const ConsultaBiblioteca(),
  ]) async {
    final libros = await repo.observarBiblioteca(consulta).first;
    return [for (final l in libros) l.tituloVisible];
  }

  final marzo = RangoDias(DateTime(2026, 3, 1), DateTime(2026, 3, 31));

  group('filtros', () {
    test('sin filtros: solo los visibles, por nombre sin importar acentos '
        'ni mayúsculas', () async {
      await libro('zorro');
      await libro('Ábaco');
      await libro('barco');
      await libro('Quitado', quitado: true);
      await libro('No disponible', noDisponible: DateTime(2026));

      expect(await titulos(), ['Ábaco', 'barco', 'zorro']);
    });

    test('por tipo de documento', () async {
      await libro('A');
      await libro('B', formato: FormatoLibro.pdf);
      await libro('C', formato: FormatoLibro.mobi);

      expect(
        await titulos(
          const ConsultaBiblioteca(
            formatos: {FormatoLibro.pdf, FormatoLibro.mobi},
          ),
        ),
        ['B', 'C'],
      );
    });

    test('fecha añadido: incluye los dos días extremos enteros', () async {
      await libro('antes', anadido: DateTime(2026, 2, 28, 23, 59));
      await libro('primero', anadido: DateTime(2026, 3, 1));
      await libro('ultimo', anadido: DateTime(2026, 3, 31, 23, 59, 59));
      await libro('despues', anadido: DateTime(2026, 4, 1));

      expect(await titulos(ConsultaBiblioteca(rango: marzo)), [
        'primero',
        'ultimo',
      ]);
    });

    test('fecha de modificación: usa la del archivo', () async {
      await libro(
        'viejo',
        anadido: DateTime(2026, 3, 10),
        modificadoMs: DateTime(2025, 6, 1).millisecondsSinceEpoch,
      );
      await libro(
        'nuevo',
        modificadoMs: DateTime(2026, 3, 15, 12).millisecondsSinceEpoch,
      );

      expect(
        await titulos(
          ConsultaBiblioteca(campoFecha: CampoFecha.modificado, rango: marzo),
        ),
        ['nuevo'],
      );
    });

    test('último abierto: deja fuera los nunca abiertos', () async {
      await libro('abierto', ultimaLectura: DateTime(2026, 3, 10));
      await libro('nunca', anadido: DateTime(2026, 3, 10));

      expect(
        await titulos(
          ConsultaBiblioteca(
            campoFecha: CampoFecha.ultimoAbierto,
            rango: marzo,
          ),
        ),
        ['abierto'],
      );
    });

    test('búsqueda: sin acentos, en título y autor visibles y en el nombre '
        'del archivo', () async {
      await libro('La Regenta', autor: 'Clarín');
      await libro('archivo raro', tituloPersonalizado: 'Don Quijote');
      await libro('Sin título', archivo: 'especial_2026.pdf');

      Future<List<String>> buscar(String texto) =>
          titulos(ConsultaBiblioteca(busqueda: texto));

      expect(await buscar('clarin'), ['La Regenta']);
      expect(await buscar('  QUIJOTE '), ['Don Quijote']);
      // El título del archivo queda oculto por el personalizado.
      expect(await buscar('raro'), isEmpty);
      expect(await buscar('especial'), ['Sin título']);
      // Los comodines de LIKE no son especiales.
      expect(await buscar('%'), isEmpty);
      expect(await buscar('_'), ['Sin título']);
    });

    test('un título personalizado en blanco no cuenta', () async {
      await libro('Real', tituloPersonalizado: '   ');

      expect(await titulos(), ['Real']);
      expect(await titulos(const ConsultaBiblioteca(busqueda: 'real')), [
        'Real',
      ]);
    });

    test('tipo, fechas y búsqueda se combinan (AND)', () async {
      await libro(
        'Ana',
        formato: FormatoLibro.pdf,
        anadido: DateTime(2026, 3, 5),
      );
      await libro('Ana bis', anadido: DateTime(2026, 3, 5));
      await libro(
        'Ana tres',
        formato: FormatoLibro.pdf,
        anadido: DateTime(2026, 1, 5),
      );
      await libro(
        'Otro',
        formato: FormatoLibro.pdf,
        anadido: DateTime(2026, 3, 5),
      );

      expect(
        await titulos(
          ConsultaBiblioteca(
            formatos: const {FormatoLibro.pdf},
            rango: marzo,
            busqueda: 'ana',
          ),
        ),
        ['Ana'],
      );
    });
  });

  group('orden', () {
    test('por autor, sin acentos y con los que no tienen al final', () async {
      await libro('B', autor: 'Zola');
      await libro('A');
      await libro('C', autor: 'álvarez');

      expect(
        await titulos(const ConsultaBiblioteca(orden: OrdenBiblioteca.autor)),
        ['C', 'B', 'A'],
      );
    });

    test('por fecha añadida, del más nuevo al más antiguo', () async {
      await libro('viejo', anadido: DateTime(2025));
      await libro('nuevo', anadido: DateTime(2026, 5));

      expect(
        await titulos(
          const ConsultaBiblioteca(orden: OrdenBiblioteca.fechaAnadida),
        ),
        ['nuevo', 'viejo'],
      );
    });

    test('por último leído, con los nunca abiertos al final', () async {
      await libro('nunca');
      await libro('antes', ultimaLectura: DateTime(2026, 1, 1));
      await libro('ayer', ultimaLectura: DateTime(2026, 11, 12));

      expect(
        await titulos(
          const ConsultaBiblioteca(orden: OrdenBiblioteca.ultimoLeido),
        ),
        ['ayer', 'antes', 'nunca'],
      );
    });

    test('por tamaño, del más grande al más pequeño', () async {
      await libro('pequeño', tamano: 10);
      await libro('grande', tamano: 1000);

      expect(
        await titulos(const ConsultaBiblioteca(orden: OrdenBiblioteca.tamano)),
        ['grande', 'pequeño'],
      );
    });
  });

  test('conteo por formato: solo libros visibles', () async {
    await libro('A');
    await libro('B');
    await libro('C', formato: FormatoLibro.pdf);
    await libro('D', formato: FormatoLibro.mobi, quitado: true);

    expect(await repo.observarConteoFormatos().first, {
      FormatoLibro.epub: 2,
      FormatoLibro.pdf: 1,
    });
  });

  test('duplicados: hashes repetidos entre libros visibles', () async {
    await libro('A', hash: 'h1');
    await libro('B', hash: 'h1');
    await libro('C', hash: 'h2');
    await libro('D', hash: 'h2', quitado: true);
    await libro('E', hash: 'h3');

    expect(await repo.observarHashesDuplicados().first, {'h1'});
  });

  test('la consulta se actualiza sola al cambiar los libros', () async {
    final emisiones = repo
        .observarBiblioteca(const ConsultaBiblioteca())
        .map((libros) => libros.length);
    final primeras = emisiones.take(2).toList();
    await Future<void>.delayed(Duration.zero);
    await libro('Nuevo');

    expect(await primeras, [0, 1]);
  });

  group('usa los índices', () {
    Future<String> plan(ConsultaBiblioteca consulta) async {
      final sql = repo.consultaBiblioteca(consulta).constructQuery();
      final filas = await db
          .customSelect(
            'EXPLAIN QUERY PLAN ${sql.sql}',
            variables: sql.introducedVariables,
          )
          .get();
      return filas.map((f) => f.data['detail']).join('\n');
    }

    test('el filtro por tipo usa libros_formato', () async {
      expect(
        await plan(const ConsultaBiblioteca(formatos: {FormatoLibro.pdf})),
        contains('libros_formato'),
      );
    });

    test('el filtro por fecha añadido usa libros_anadido_en', () async {
      expect(
        await plan(ConsultaBiblioteca(rango: marzo)),
        contains('libros_anadido_en'),
      );
    });

    test('el filtro por último abierto usa libros_ultima_lectura', () async {
      expect(
        await plan(
          ConsultaBiblioteca(
            campoFecha: CampoFecha.ultimoAbierto,
            rango: marzo,
          ),
        ),
        contains('libros_ultima_lectura'),
      );
    });
  });
}
