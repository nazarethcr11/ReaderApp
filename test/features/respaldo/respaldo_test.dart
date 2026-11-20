// Reglas del archivo de copia de seguridad: lectura del JSON y combinación
// de dos copias (gana el cambio más reciente).
import 'dart:convert';

import 'package:book_reader/features/respaldo/domain/respaldo.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> camposVacios() => {
  for (final campo in CamposLibro.todos) campo: null,
  CamposLibro.favorito: false,
  CamposLibro.quitado: false,
  CamposLibro.categorias: <String>[],
  CamposLibro.colecciones: <String>[],
};

LibroRespaldo libro({
  Map<String, Object?> campos = const {},
  Map<String, int> marcas = const {},
  int? ultimaLecturaMs,
  ProgresoRespaldo? progreso,
  List<PeriodoRespaldo> periodos = const [],
  List<AnotacionRespaldo> anotaciones = const [],
  List<SesionRespaldo> sesiones = const [],
  String titulo = 'Libro',
}) => LibroRespaldo(
  hash: 'h1',
  ruta: '/libros/a.epub',
  nombreArchivo: 'a.epub',
  titulo: titulo,
  campos: {...camposVacios(), ...campos},
  marcas: marcas,
  ultimaLecturaMs: ultimaLecturaMs,
  progreso: progreso,
  periodos: periodos,
  anotaciones: anotaciones,
  sesiones: sesiones,
);

PeriodoRespaldo periodo(
  String uuid, {
  int inicio = 1000,
  int? fin = 2000,
  int actualizado = 10,
  String? nota,
}) => PeriodoRespaldo(
  uuid: uuid,
  inicioMs: inicio,
  finMs: fin,
  esRelectura: false,
  nota: nota,
  actualizadoMs: actualizado,
);

void main() {
  group('combinarLibro', () {
    test('de cada dato gana el cambio más reciente', () {
      final local = libro(
        campos: {
          CamposLibro.estado: 'leyendo',
          CamposLibro.puntaje: 3.0,
          CamposLibro.favorito: true,
        },
        marcas: {CamposLibro.estado: 500, CamposLibro.puntaje: 100},
      );
      final entrante = libro(
        campos: {
          CamposLibro.estado: 'terminado',
          CamposLibro.puntaje: 4.5,
          CamposLibro.categorias: ['Novela'],
        },
        marcas: {
          CamposLibro.estado: 400,
          CamposLibro.puntaje: 200,
          CamposLibro.categorias: 50,
        },
      );
      final r = combinarLibro(local, entrante, const {});
      expect(r.campos[CamposLibro.estado], 'leyendo');
      expect(r.campos[CamposLibro.puntaje], 4.5);
      // Sin marca en ninguno de los dos: se queda el local.
      expect(r.campos[CamposLibro.favorito], true);
      expect(r.campos[CamposLibro.categorias], ['Novela']);
      expect(r.marcas, {
        CamposLibro.estado: 500,
        CamposLibro.puntaje: 200,
        CamposLibro.categorias: 50,
      });
    });

    test('en empate se queda el dato local', () {
      final r = combinarLibro(
        libro(campos: {CamposLibro.isbn: 'A'}, marcas: {CamposLibro.isbn: 7}),
        libro(campos: {CamposLibro.isbn: 'B'}, marcas: {CamposLibro.isbn: 7}),
        const {},
      );
      expect(r.campos[CamposLibro.isbn], 'A');
    });

    test('última lectura: la más reciente; progreso: el actualizado '
        'después', () {
      final r = combinarLibro(
        libro(
          ultimaLecturaMs: 100,
          progreso: const ProgresoRespaldo(
            posicion: '5',
            progreso: 0.1,
            actualizadoMs: 100,
          ),
        ),
        libro(
          ultimaLecturaMs: 300,
          progreso: const ProgresoRespaldo(
            posicion: '50',
            progreso: 0.5,
            actualizadoMs: 300,
          ),
        ),
        const {},
      );
      expect(r.ultimaLecturaMs, 300);
      expect(r.progreso?.posicion, '50');
    });

    test('los períodos se unen por uuid y de cada uno queda la copia más '
        'reciente', () {
      final r = combinarLibro(
        libro(
          periodos: [
            periodo('a', nota: 'vieja', actualizado: 1),
            periodo('b'),
          ],
        ),
        libro(
          periodos: [
            periodo('a', nota: 'nueva', actualizado: 2),
            periodo('c'),
          ],
        ),
        const {},
      );
      expect(
        {for (final p in r.periodos) p.uuid: p.nota},
        {'a': 'nueva', 'b': null, 'c': null},
      );
    });

    test('un borrado gana a una copia anterior, pero no a una posterior '
        '(deshacer)', () {
      final borrados = {
        (TablasBorrado.periodos, 'a'): 50,
        (TablasBorrado.periodos, 'b'): 50,
        (TablasBorrado.anotaciones, 'n'): 50,
      };
      final r = combinarLibro(
        libro(periodos: [periodo('a', actualizado: 10)]),
        libro(
          periodos: [periodo('b', actualizado: 60)],
          anotaciones: const [
            AnotacionRespaldo(
              uuid: 'n',
              tipo: 'marcador',
              localizador: '3',
              texto: null,
              nota: null,
              color: null,
              creadaMs: 1,
              actualizadoMs: 50,
            ),
          ],
        ),
        borrados,
      );
      expect([for (final p in r.periodos) p.uuid], ['b']);
      expect(r.anotaciones, isEmpty);
    });

    test('solo queda un período en curso: el que empezó antes', () {
      final r = combinarLibro(
        libro(periodos: [periodo('local', inicio: 500, fin: null)]),
        libro(
          periodos: [
            periodo('otro', inicio: 300, fin: null),
            periodo('cerrado', inicio: 100, fin: 200),
          ],
        ),
        const {},
      );
      expect([
        for (final p in r.periodos) p.uuid,
      ], unorderedEquals(['otro', 'cerrado']));
    });

    test('de una sesión queda la copia con más segundos', () {
      const corta = SesionRespaldo(
        uuid: 's',
        inicioMs: 1,
        segundos: 60,
        unidades: 1,
      );
      const larga = SesionRespaldo(
        uuid: 's',
        inicioMs: 1,
        segundos: 600,
        unidades: 9,
      );
      expect(
        combinarLibro(
          libro(sesiones: [larga]),
          libro(sesiones: [corta]),
          const {},
        ).sesiones.single.segundos,
        600,
      );
      expect(
        combinarLibro(
          libro(sesiones: [corta]),
          libro(sesiones: [larga]),
          const {},
        ).sesiones.single.unidades,
        9,
      );
    });
  });

  test('colecciones: se unen por nombre sin mayúsculas y desaparece la '
      'borrada después de crearse', () {
    final r = combinarColecciones(
      const [
        ColeccionRespaldo(nombre: 'Playa', creadaMs: 10),
        ColeccionRespaldo(nombre: 'Vieja', creadaMs: 10),
      ],
      const [
        ColeccionRespaldo(nombre: 'PLAYA', creadaMs: 5),
        ColeccionRespaldo(nombre: 'Nueva', creadaMs: 90),
      ],
      {(TablasBorrado.colecciones, 'vieja'): 20},
      (n) => n.toLowerCase(),
    );
    expect([for (final c in r) c.nombre], ['Playa', 'Nueva']);
  });

  test('metas: gana la cambiada después y desaparece la quitada', () {
    final r = combinarMetas(
      const [
        MetaRespaldo(anio: 2025, meta: 10, actualizadoMs: 5),
        MetaRespaldo(anio: 2026, meta: 12, actualizadoMs: 5),
      ],
      const [MetaRespaldo(anio: 2026, meta: 20, actualizadoMs: 9)],
      {(TablasBorrado.metas, '2025'): 6},
    );
    expect([for (final m in r) (m.anio, m.meta)], [(2026, 20)]);
  });

  group('JSON', () {
    test('ida y vuelta sin perder nada', () {
      final original = Respaldo(
        creadoMs: 123,
        libros: [
          libro(
            campos: {
              CamposLibro.estado: 'terminado',
              CamposLibro.puntaje: 4.25,
              CamposLibro.portada: {'jpeg': 'AAEC', 'web': true},
              CamposLibro.colecciones: ['Playa'],
            },
            marcas: {CamposLibro.estado: 9},
            ultimaLecturaMs: 77,
            progreso: const ProgresoRespaldo(
              posicion: 'epubcfi(/6/2)',
              progreso: 0.5,
              actualizadoMs: 8,
            ),
            periodos: [periodo('p', nota: 'Nota')],
            sesiones: const [
              SesionRespaldo(uuid: 's', inicioMs: 1, segundos: 2, unidades: 3),
            ],
          ),
        ],
        colecciones: const [ColeccionRespaldo(nombre: 'Playa', creadaMs: 1)],
        categorias: const [
          CategoriaRespaldo(nombre: 'Novela', origen: 'openlibrary'),
        ],
        metas: const [MetaRespaldo(anio: 2026, meta: 5, actualizadoMs: 3)],
        borrados: {(TablasBorrado.periodos, 'x'): 4},
        ajustes: {'modo_tema': 'oscuro'},
      );
      final texto = jsonEncode(original.toJson());
      final leido = Respaldo.fromJson(jsonDecode(texto));
      // Volver a escribirlo da exactamente el mismo JSON.
      expect(jsonEncode(leido.toJson()), texto);
    });

    test('rechaza archivos que no son una copia de MiLector', () {
      expect(
        () => Respaldo.fromJson({'hola': 1}),
        throwsA(isA<RespaldoInvalido>()),
      );
      expect(
        () => Respaldo.fromJson(['MiLector']),
        throwsA(isA<RespaldoInvalido>()),
      );
    });

    test('rechaza copias de una versión más nueva', () {
      expect(
        () => Respaldo.fromJson({
          'app': 'MiLector',
          'formato': formatoRespaldo + 1,
        }),
        throwsA(
          isA<RespaldoInvalido>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('versión más nueva'),
          ),
        ),
      );
    });

    test('rechaza datos imposibles y limpia los de tipo incorrecto', () {
      Map<String, Object?> conLibro(Map<String, Object?> libro) => {
        'app': 'MiLector',
        'formato': 1,
        'libros': [libro],
      };
      expect(
        () => Respaldo.fromJson(conLibro({'titulo': 'Sin hash'})),
        throwsA(isA<RespaldoInvalido>()),
      );
      expect(
        () => Respaldo.fromJson(
          conLibro({
            'hash': 'h',
            'periodos': [
              {'uuid': 'p', 'inicioMs': 10, 'finMs': 5},
            ],
          }),
        ),
        throwsA(isA<RespaldoInvalido>()),
      );
      final limpio = Respaldo.fromJson(
        conLibro({
          'hash': 'h',
          'campos': {
            'puntaje': 9,
            'favorito': 'sí',
            'categorias': ['Novela', 3, ''],
            'numeroPaginas': -1,
          },
          'marcas': {'puntaje': 5, 'favorito': 'ayer'},
        }),
      ).libros.single;
      expect(limpio.campos[CamposLibro.puntaje], isNull);
      expect(limpio.campos[CamposLibro.favorito], false);
      expect(limpio.campos[CamposLibro.categorias], ['Novela']);
      expect(limpio.campos[CamposLibro.numeroPaginas], isNull);
      expect(limpio.marcas, {'puntaje': 5});
    });
  });
}
