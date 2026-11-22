import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/estadisticas_lectura.dart';

/// Estadísticas de lectura calculadas con consultas SQL agregadas. Cada
/// método devuelve un stream que se recalcula cuando cambian las tablas
/// que lee, así la pantalla se actualiza en vivo.
///
/// Las fechas están en segundos Unix (así las guarda drift); el mes y el año
/// se calculan en hora local con `strftime(…, 'unixepoch', 'localtime')`.
class EstadisticasLecturaRepository {
  EstadisticasLecturaRepository(this._db);

  final AppDatabase _db;

  static const diasRecientes = 14;

  static const _lecturas =
      'FROM periodos_lectura p JOIN libros l ON l.id = p.libro_id';
  static const _tituloVisible =
      "COALESCE(NULLIF(TRIM(l.titulo_personalizado), ''), l.titulo)";
  static const _autorVisible =
      "COALESCE(NULLIF(TRIM(l.autor_personalizado), ''), l.autor)";

  /// Recalcula con cada cambio en las tablas de lectura.
  Stream<T> _observar<T>(Future<T> Function() calcular) async* {
    yield await calcular();
    final cambios = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.periodosLectura,
        _db.libros,
        _db.librosCategorias,
        _db.categorias,
        _db.sesionesLectura,
      ]),
    );
    await for (final _ in cambios) {
      yield await calcular();
    }
  }

  Future<List<QueryRow>> _filas(String sql, List<Variable> variables) =>
      _db.customSelect(sql, variables: variables).get();

  /// Condición de las lecturas que cumplen [filtro] (alias `p`).
  static String _donde(FiltroEstadisticas filtro, List<Variable> variables) {
    final partes = ['p.fin IS NOT NULL'];
    if (!filtro.relecturas) partes.add('p.es_relectura = 0');
    if (filtro.anio case final anio?) {
      partes.add(
        "CAST(strftime('%Y', p.fin, 'unixepoch', 'localtime') AS INTEGER) = ?",
      );
      variables.add(Variable.withInt(anio));
    }
    return partes.join(' AND ');
  }

  /// Condición de las sesiones del año del filtro (alias `s`).
  static String _dondeSesiones(
    FiltroEstadisticas filtro,
    List<Variable> variables,
  ) {
    final anio = filtro.anio;
    if (anio == null) return '1';
    variables.add(Variable.withInt(anio));
    return "CAST(strftime('%Y', s.inicio, 'unixepoch', 'localtime') AS "
        'INTEGER) = ?';
  }

  /// Libros leídos según [filtro], cada uno una vez, con las [columnas]
  /// dadas (alias `l`, la primera debe ser `l.id AS id`). Incluye los
  /// terminados sin ninguna lectura con fecha (marcados a mano desde "Por
  /// leer" o "Sin estado"): no tienen mes, así que en la vista de un año
  /// cuentan en el año en que se marcaron como terminados, y si eso no se
  /// sabe (marca 0, de antes de la v8), solo en "Todo el tiempo".
  static String _librosLeidos(
    FiltroEstadisticas filtro,
    List<Variable> variables,
    String columnas,
  ) {
    final conFecha =
        'SELECT DISTINCT $columnas $_lecturas WHERE ${_donde(filtro, variables)}';
    var sinFecha =
        "SELECT $columnas FROM libros l WHERE l.estado = 'terminado' "
        'AND NOT EXISTS (SELECT 1 FROM periodos_lectura p '
        'WHERE p.libro_id = l.id)';
    if (filtro.anio case final anio?) {
      const marca = r"json_extract(l.marcas, '$.estado')";
      sinFecha +=
          ' AND $marca > 0 AND '
          "CAST(strftime('%Y', $marca / 1000, 'unixepoch', 'localtime') "
          'AS INTEGER) = ?';
      variables.add(Variable.withInt(anio));
    }
    return '$conFecha UNION $sinFecha';
  }

  Libro _libro(QueryRow fila) => _db.libros.map(fila.data);

  LibroLeido _leido(QueryRow fila) => LibroLeido(
    libro: _libro(fila),
    inicio: fila.read<DateTime>('p_inicio'),
    fin: fila.readNullable<DateTime>('p_fin'),
  );

  /// Lecturas terminadas en cada mes de [anio] (12 valores).
  Stream<List<int>> porMes(int anio, {required bool relecturas}) {
    return _observar(() async {
      final variables = <Variable>[];
      final donde = _donde(
        FiltroEstadisticas(anio: anio, relecturas: relecturas),
        variables,
      );
      final filas = await _filas(
        "SELECT CAST(strftime('%m', p.fin, 'unixepoch', 'localtime') AS "
        'INTEGER) AS mes, COUNT(*) AS n $_lecturas WHERE $donde GROUP BY mes',
        variables,
      );
      final meses = List.filled(12, 0);
      for (final f in filas) {
        meses[f.read<int>('mes') - 1] = f.read<int>('n');
      }
      return meses;
    });
  }

  /// Lecturas terminadas por año, desde la primera.
  Stream<Map<int, int>> porAnio({required bool relecturas}) {
    return _observar(() async {
      final variables = <Variable>[];
      final donde = _donde(
        FiltroEstadisticas(relecturas: relecturas),
        variables,
      );
      final filas = await _filas(
        "SELECT CAST(strftime('%Y', p.fin, 'unixepoch', 'localtime') AS "
        'INTEGER) AS anio, COUNT(*) AS n $_lecturas WHERE $donde '
        'GROUP BY anio ORDER BY anio',
        variables,
      );
      return {for (final f in filas) f.read<int>('anio'): f.read<int>('n')};
    });
  }

  /// Lecturas que cumplen [filtro], de la más reciente a la más antigua;
  /// solo las de [mes] (1–12) o las de libros de [categoriaId] si se dan.
  Stream<List<LibroLeido>> lecturas(
    FiltroEstadisticas filtro, {
    int? mes,
    int? categoriaId,
  }) {
    return _observar(() async {
      final variables = <Variable>[];
      var donde = _donde(filtro, variables);
      if (mes != null) {
        donde +=
            " AND CAST(strftime('%m', p.fin, 'unixepoch', 'localtime') AS "
            'INTEGER) = ?';
        variables.add(Variable.withInt(mes));
      }
      if (categoriaId != null) {
        donde +=
            ' AND p.libro_id IN (SELECT libro_id FROM libros_categorias '
            'WHERE categoria_id = ?)';
        variables.add(Variable.withInt(categoriaId));
      }
      final filas = await _filas(
        'SELECT l.*, p.inicio AS p_inicio, p.fin AS p_fin $_lecturas '
        'WHERE $donde ORDER BY p.fin DESC',
        variables,
      );
      return [for (final f in filas) _leido(f)];
    });
  }

  /// Promedio, distribución y mejores puntajes de los libros leídos (cada
  /// libro una vez, aunque se haya releído; ver [_librosLeidos]).
  Stream<Puntajes> puntajes(FiltroEstadisticas filtro) {
    return _observar(() async {
      String distintos(List<Variable> v) =>
          'SELECT id, puntaje FROM '
          '(${_librosLeidos(filtro, v, 'l.id AS id, l.puntaje AS puntaje')}) '
          'WHERE puntaje IS NOT NULL';

      final vPromedio = <Variable>[];
      final promedio = await _filas(
        'SELECT AVG(puntaje) AS m FROM (${distintos(vPromedio)})',
        vPromedio,
      );
      final vHistograma = <Variable>[];
      final cubos = await _filas(
        // Igual que intervaloPuntaje: redondea a estrellas enteras.
        'SELECT MIN(CAST(puntaje + 0.5 AS INTEGER), 5) - 1 AS i, '
        'COUNT(*) AS n FROM (${distintos(vHistograma)}) GROUP BY i',
        vHistograma,
      );
      final vMejores = <Variable>[];
      final mejores = await _filas(
        'SELECT l.* FROM libros l WHERE l.id IN (SELECT id FROM '
        '(${distintos(vMejores)})) ORDER BY l.puntaje DESC, '
        'normalizar($_tituloVisible) LIMIT 5',
        vMejores,
      );

      final histograma = List.filled(5, 0);
      for (final c in cubos) {
        histograma[c.read<int>('i')] = c.read<int>('n');
      }
      return Puntajes(
        promedio: promedio.single.readNullable<double>('m'),
        histograma: histograma,
        mejores: [for (final f in mejores) _libro(f)],
      );
    });
  }

  /// Las 8 categorías con más lecturas y su porcentaje sobre el total.
  Stream<List<CategoriaLeida>> categorias(FiltroEstadisticas filtro) {
    return _observar(() async {
      final vTotal = <Variable>[];
      final total = (await _filas(
        'SELECT COUNT(*) AS n $_lecturas WHERE ${_donde(filtro, vTotal)}',
        vTotal,
      )).single.read<int>('n');
      if (total == 0) return const <CategoriaLeida>[];

      final variables = <Variable>[];
      final filas = await _filas(
        'SELECT c.id AS id, c.nombre AS nombre, COUNT(*) AS n $_lecturas '
        'JOIN libros_categorias lc ON lc.libro_id = p.libro_id '
        'JOIN categorias c ON c.id = lc.categoria_id '
        'WHERE ${_donde(filtro, variables)} '
        'GROUP BY c.id ORDER BY n DESC, c.clave LIMIT 8',
        variables,
      );
      return [
        for (final f in filas)
          CategoriaLeida(
            id: f.read<int>('id'),
            nombre: f.read<String>('nombre'),
            lecturas: f.read<int>('n'),
            porcentaje: f.read<int>('n') * 100 / total,
          ),
      ];
    });
  }

  /// Los 10 autores con más libros leídos (el autor personalizado si lo
  /// hay), sin distinguir mayúsculas ni acentos, con su puntaje medio.
  /// Cuenta también los terminados sin fecha ([_librosLeidos]).
  Stream<List<AutorLeido>> autores(FiltroEstadisticas filtro) {
    return _observar(() async {
      final variables = <Variable>[];
      final leidos = _librosLeidos(
        filtro,
        variables,
        'l.id AS id, $_autorVisible AS autor, l.puntaje AS puntaje',
      );
      final filas = await _filas(
        'SELECT MIN(autor) AS autor, COUNT(*) AS n, AVG(puntaje) AS m '
        'FROM ($leidos) '
        'WHERE autor IS NOT NULL GROUP BY normalizar(autor) '
        'ORDER BY n DESC, normalizar(MIN(autor)) LIMIT 10',
        variables,
      );
      return [
        for (final f in filas)
          AutorLeido(
            nombre: f.read<String>('autor'),
            libros: f.read<int>('n'),
            promedio: f.readNullable<double>('m'),
          ),
      ];
    });
  }

  /// Totales, rachas y récords. [hoy] se puede fijar en las pruebas.
  Stream<ResumenLecturas> resumen(FiltroEstadisticas filtro, {DateTime? hoy}) {
    return _observar(() async {
      final v1 = <Variable>[];
      final totales = (await _filas(
        'SELECT COUNT(*) AS n, COALESCE(SUM(l.numero_paginas), 0) AS pags, '
        'COUNT(l.numero_paginas) AS con_pags $_lecturas '
        'WHERE ${_donde(filtro, v1)}',
        v1,
      )).single;

      final v2 = <Variable>[];
      final largo = await _filas(
        'SELECT l.* $_lecturas WHERE ${_donde(filtro, v2)} '
        'AND l.numero_paginas IS NOT NULL '
        'ORDER BY l.numero_paginas DESC LIMIT 1',
        v2,
      );

      Future<LibroLeido?> extremo(String orden) async {
        final v = <Variable>[];
        final filas = await _filas(
          'SELECT l.*, p.inicio AS p_inicio, p.fin AS p_fin $_lecturas '
          'WHERE ${_donde(filtro, v)} ORDER BY (p.fin - p.inicio) $orden '
          'LIMIT 1',
          v,
        );
        return filas.isEmpty ? null : _leido(filas.single);
      }

      final v3 = <Variable>[];
      final segundos = (await _filas(
        'SELECT COALESCE(SUM(s.segundos), 0) AS seg FROM sesiones_lectura s '
        'WHERE ${_dondeSesiones(filtro, v3)}',
        v3,
      )).single.read<int>('seg');

      final v4 = <Variable>[];
      final dias = await _filas(
        "SELECT DISTINCT date(s.inicio, 'unixepoch', 'localtime') AS dia "
        'FROM sesiones_lectura s WHERE ${_dondeSesiones(filtro, v4)}',
        v4,
      );
      final racha = rachas([
        for (final d in dias) DateTime.parse(d.read<String>('dia')),
      ], hoy ?? DateTime.now());

      return ResumenLecturas(
        lecturas: totales.read<int>('n'),
        paginas: totales.read<int>('pags'),
        librosConPaginas: totales.read<int>('con_pags'),
        segundos: segundos,
        rachaActual: racha.actual,
        rachaMaxima: racha.maxima,
        masLargo: largo.isEmpty ? null : _libro(largo.single),
        masRapida: await extremo('ASC'),
        masLenta: await extremo('DESC'),
      );
    });
  }

  /// Tiempo de lectura: totales del filtro, los últimos [diasRecientes]
  /// días (sin filtro) y los 5 libros con más tiempo.
  Stream<TiempoLectura> tiempo(FiltroEstadisticas filtro, {DateTime? hoy}) {
    return _observar(() async {
      final v1 = <Variable>[];
      final totales = (await _filas(
        'SELECT COUNT(*) AS n, COALESCE(SUM(s.segundos), 0) AS seg, '
        'COALESCE(SUM(s.unidades), 0) AS uni FROM sesiones_lectura s '
        'WHERE ${_dondeSesiones(filtro, v1)}',
        v1,
      )).single;

      final ahora = hoy ?? DateTime.now();
      final primerDia = DateTime(
        ahora.year,
        ahora.month,
        ahora.day - (diasRecientes - 1),
      );
      final porDia = await _filas(
        "SELECT date(s.inicio, 'unixepoch', 'localtime') AS dia, "
        'SUM(s.segundos) AS seg FROM sesiones_lectura s WHERE s.inicio >= ? '
        'GROUP BY dia',
        [Variable.withDateTime(primerDia)],
      );
      final segundosDia = {
        for (final f in porDia) f.read<String>('dia'): f.read<int>('seg'),
      };
      String clave(DateTime d) =>
          '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';

      final v2 = <Variable>[];
      final porLibro = await _filas(
        'SELECT l.*, SUM(s.segundos) AS seg, COUNT(*) AS ses, '
        'SUM(s.unidades) AS uni FROM sesiones_lectura s '
        'JOIN libros l ON l.id = s.libro_id '
        'WHERE ${_dondeSesiones(filtro, v2)} '
        'GROUP BY s.libro_id ORDER BY seg DESC LIMIT 5',
        v2,
      );

      return TiempoLectura(
        segundos: totales.read<int>('seg'),
        sesiones: totales.read<int>('n'),
        unidades: totales.read<int>('uni'),
        ultimosDias: [
          for (var i = 0; i < diasRecientes; i++)
            () {
              final dia = DateTime(
                primerDia.year,
                primerDia.month,
                primerDia.day + i,
              );
              return (dia: dia, segundos: segundosDia[clave(dia)] ?? 0);
            }(),
        ],
        porLibro: [
          for (final f in porLibro)
            (
              libro: _libro(f),
              segundos: f.read<int>('seg'),
              sesiones: f.read<int>('ses'),
              unidades: f.read<int>('uni'),
            ),
        ],
      );
    });
  }
}

final estadisticasLecturaRepositoryProvider =
    Provider<EstadisticasLecturaRepository>(
      (ref) => EstadisticasLecturaRepository(ref.watch(appDatabaseProvider)),
    );

EstadisticasLecturaRepository _repo(Ref ref) =>
    ref.watch(estadisticasLecturaRepositoryProvider);

final lecturasPorMesProvider =
    StreamProvider.family<List<int>, ({int anio, bool relecturas})>(
      (ref, a) => _repo(ref).porMes(a.anio, relecturas: a.relecturas),
    );

final lecturasPorAnioProvider = StreamProvider.family<Map<int, int>, bool>(
  (ref, relecturas) => _repo(ref).porAnio(relecturas: relecturas),
);

final librosLeidosProvider = StreamProvider.autoDispose
    .family<
      List<LibroLeido>,
      ({FiltroEstadisticas filtro, int? mes, int? categoriaId})
    >(
      (ref, a) =>
          _repo(ref).lecturas(a.filtro, mes: a.mes, categoriaId: a.categoriaId),
    );

final puntajesProvider = StreamProvider.family<Puntajes, FiltroEstadisticas>(
  (ref, filtro) => _repo(ref).puntajes(filtro),
);

final categoriasLeidasProvider =
    StreamProvider.family<List<CategoriaLeida>, FiltroEstadisticas>(
      (ref, filtro) => _repo(ref).categorias(filtro),
    );

final autoresLeidosProvider =
    StreamProvider.family<List<AutorLeido>, FiltroEstadisticas>(
      (ref, filtro) => _repo(ref).autores(filtro),
    );

final resumenLecturasProvider =
    StreamProvider.family<ResumenLecturas, FiltroEstadisticas>(
      (ref, filtro) => _repo(ref).resumen(filtro),
    );

final tiempoLecturaProvider =
    StreamProvider.family<TiempoLectura, FiltroEstadisticas>(
      (ref, filtro) => _repo(ref).tiempo(filtro),
    );
