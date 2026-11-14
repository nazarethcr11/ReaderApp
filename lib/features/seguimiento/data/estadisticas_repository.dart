import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/libro_visible.dart';

/// Tiempo de lectura acumulado de un libro.
class TiempoLibro {
  const TiempoLibro({
    required this.titulo,
    required this.segundos,
    required this.sesiones,
    required this.unidades,
  });

  final String titulo;
  final int segundos;
  final int sesiones;

  /// Páginas (o ubicaciones) avanzadas en total.
  final int unidades;
}

/// Tiempo de lectura de un día.
class TiempoDia {
  const TiempoDia(this.dia, this.segundos);

  /// Medianoche del día, en hora local.
  final DateTime dia;
  final int segundos;
}

class ResumenEstadisticas {
  const ResumenEstadisticas({
    required this.porLibro,
    required this.porDia,
    required this.segundosTotales,
    required this.sesiones,
    required this.unidadesPorSesion,
  });

  /// De más a menos tiempo leído.
  final List<TiempoLibro> porLibro;

  /// Últimos días, del más antiguo al de hoy, incluidos los días sin lectura.
  final List<TiempoDia> porDia;

  final int segundosTotales;
  final int sesiones;
  final double unidadesPorSesion;
}

/// Sesiones de lectura y estadísticas calculadas a partir de ellas.
class EstadisticasRepository {
  EstadisticasRepository(this._db);

  static const diasEnResumen = 14;

  final AppDatabase _db;

  /// Guarda la sesión en curso: la crea si [id] es null y si no actualiza su
  /// tiempo y avance. Devuelve el id de la sesión, para las siguientes
  /// llamadas.
  Future<int> guardarSesion({
    int? id,
    required int libroId,
    required DateTime inicio,
    required int segundos,
    required int unidades,
  }) async {
    if (id == null) {
      return _db
          .into(_db.sesionesLectura)
          .insert(
            SesionesLecturaCompanion.insert(
              libroId: libroId,
              inicio: inicio,
              segundos: segundos,
              unidades: unidades,
            ),
          );
    }
    await (_db.update(
      _db.sesionesLectura,
    )..where((s) => s.id.equals(id))).write(
      SesionesLecturaCompanion(
        segundos: Value(segundos),
        unidades: Value(unidades),
      ),
    );
    return id;
  }

  JoinedSelectStatement<HasResultSet, dynamic> _sesionesConLibro() {
    return _db.select(_db.sesionesLectura).join([
      innerJoin(
        _db.libros,
        _db.libros.id.equalsExp(_db.sesionesLectura.libroId),
      ),
    ]);
  }

  /// Segundos leídos en total de un libro (suma de sus sesiones).
  Stream<int> observarSegundosDeLibro(int libroId) {
    final total = _db.sesionesLectura.segundos.sum();
    final consulta = _db.selectOnly(_db.sesionesLectura)
      ..addColumns([total])
      ..where(_db.sesionesLectura.libroId.equals(libroId));
    return consulta.watchSingle().map((fila) => fila.read(total) ?? 0);
  }

  /// Resumen que se recalcula cada vez que cambian las sesiones o los
  /// libros. [hoy] se puede fijar en las pruebas.
  Stream<ResumenEstadisticas> observarResumen({DateTime? hoy}) {
    return _sesionesConLibro().watch().map(
      (filas) => _resumir(filas, hoy ?? DateTime.now()),
    );
  }

  /// [hoy] se puede fijar en las pruebas.
  Future<ResumenEstadisticas> resumen({DateTime? hoy}) async {
    return _resumir(await _sesionesConLibro().get(), hoy ?? DateTime.now());
  }

  ResumenEstadisticas _resumir(List<TypedResult> filas, DateTime ahora) {
    final libros = <int, TiempoLibro>{};
    final dias = <DateTime, int>{};
    var segundos = 0;
    var unidades = 0;
    for (final fila in filas) {
      final sesion = fila.readTable(_db.sesionesLectura);
      final previo = libros[sesion.libroId];
      libros[sesion.libroId] = TiempoLibro(
        titulo: fila.readTable(_db.libros).tituloVisible,
        segundos: (previo?.segundos ?? 0) + sesion.segundos,
        sesiones: (previo?.sesiones ?? 0) + 1,
        unidades: (previo?.unidades ?? 0) + sesion.unidades,
      );
      final local = sesion.inicio.toLocal();
      final dia = DateTime(local.year, local.month, local.day);
      dias[dia] = (dias[dia] ?? 0) + sesion.segundos;
      segundos += sesion.segundos;
      unidades += sesion.unidades;
    }

    final ultimoDia = DateTime(ahora.year, ahora.month, ahora.day);
    return ResumenEstadisticas(
      porLibro: libros.values.toList()
        ..sort((a, b) => b.segundos.compareTo(a.segundos)),
      porDia: [
        for (var i = diasEnResumen - 1; i >= 0; i--)
          () {
            final dia = DateTime(
              ultimoDia.year,
              ultimoDia.month,
              ultimoDia.day - i,
            );
            return TiempoDia(dia, dias[dia] ?? 0);
          }(),
      ],
      segundosTotales: segundos,
      sesiones: filas.length,
      unidadesPorSesion: filas.isEmpty ? 0 : unidades / filas.length,
    );
  }
}

final estadisticasRepositoryProvider = Provider<EstadisticasRepository>(
  (ref) => EstadisticasRepository(ref.watch(appDatabaseProvider)),
);

/// Tiempo total de lectura de un libro, en segundos.
final segundosDeLibroProvider = StreamProvider.family<int, int>(
  (ref, libroId) => ref
      .watch(estadisticasRepositoryProvider)
      .observarSegundosDeLibro(libroId),
);

/// Resumen de las estadísticas, al día.
final resumenEstadisticasProvider = StreamProvider<ResumenEstadisticas>(
  (ref) => ref.watch(estadisticasRepositoryProvider).observarResumen(),
);
