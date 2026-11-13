import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/formato.dart';

/// Marcadores, subrayados y notas de los libros.
class AnotacionesRepository {
  AnotacionesRepository(this._db);

  final AppDatabase _db;

  /// Anotaciones de un libro, de la más antigua a la más reciente.
  Stream<List<Anotacion>> observar(int libroId) {
    final consulta = _db.select(_db.anotaciones)
      ..where((a) => a.libroId.equals(libroId))
      ..orderBy([(a) => OrderingTerm.asc(a.creadaEn)]);
    return consulta.watch();
  }

  Future<int> crear({
    required int libroId,
    required TipoAnotacion tipo,
    required String localizador,
    String? texto,
    String? nota,
    int? color,
  }) {
    return _db
        .into(_db.anotaciones)
        .insert(
          AnotacionesCompanion.insert(
            libroId: libroId,
            tipo: tipo,
            localizador: localizador,
            texto: Value(texto),
            nota: Value(nota),
            color: Value(color),
          ),
        );
  }

  /// Cambia la nota y el color. Una nota vacía la borra.
  Future<void> actualizar(
    int id, {
    required String? nota,
    required int? color,
  }) {
    final limpia = nota?.trim();
    return (_db.update(_db.anotaciones)..where((a) => a.id.equals(id))).write(
      AnotacionesCompanion(
        nota: Value(limpia == null || limpia.isEmpty ? null : limpia),
        color: Value(color),
      ),
    );
  }

  Future<void> eliminar(int id) {
    return (_db.delete(_db.anotaciones)..where((a) => a.id.equals(id))).go();
  }
}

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

  /// [hoy] se puede fijar en las pruebas.
  Future<ResumenEstadisticas> resumen({DateTime? hoy}) async {
    final filas = await _db.select(_db.sesionesLectura).join([
      innerJoin(
        _db.libros,
        _db.libros.id.equalsExp(_db.sesionesLectura.libroId),
      ),
    ]).get();

    final libros = <int, TiempoLibro>{};
    final dias = <DateTime, int>{};
    var segundos = 0;
    var unidades = 0;
    for (final fila in filas) {
      final sesion = fila.readTable(_db.sesionesLectura);
      final previo = libros[sesion.libroId];
      libros[sesion.libroId] = TiempoLibro(
        titulo: fila.readTable(_db.libros).titulo,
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

    final ahora = hoy ?? DateTime.now();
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

/// Texto con los marcadores, subrayados y notas de un libro, en Markdown o
/// en texto plano.
String exportarAnotaciones({
  required String titulo,
  required String? autor,
  required List<Anotacion> anotaciones,
  required bool markdown,
}) {
  final salida = StringBuffer();
  void seccion(String nombre) {
    salida
      ..writeln()
      ..writeln(markdown ? '## $nombre' : '${nombre.toUpperCase()}:')
      ..writeln();
  }

  salida.writeln(markdown ? '# $titulo' : titulo);
  if (autor != null) salida.writeln(markdown ? '*$autor*' : autor);

  final marcadores = anotaciones
      .where((a) => a.tipo == TipoAnotacion.marcador)
      .toList();
  final subrayados = anotaciones
      .where((a) => a.tipo == TipoAnotacion.subrayado)
      .toList();

  if (marcadores.isNotEmpty) {
    seccion('Marcadores');
    for (final m in marcadores) {
      salida.writeln(
        '- ${m.texto ?? 'Marcador'} (${formatearFecha(m.creadaEn)})',
      );
    }
  }
  if (subrayados.isNotEmpty) {
    seccion('Subrayados y notas');
    for (final s in subrayados) {
      final texto = (s.texto ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
      salida.writeln(markdown ? '> $texto' : '"$texto"');
      final nota = s.nota;
      if (nota != null) {
        salida
          ..writeln()
          ..writeln(markdown ? '**Nota:** $nota' : 'Nota: $nota');
      }
      salida.writeln();
    }
  }
  if (anotaciones.isEmpty) {
    salida
      ..writeln()
      ..writeln('Sin anotaciones.');
  }
  return salida.toString();
}

final anotacionesRepositoryProvider = Provider<AnotacionesRepository>(
  (ref) => AnotacionesRepository(ref.watch(appDatabaseProvider)),
);

final estadisticasRepositoryProvider = Provider<EstadisticasRepository>(
  (ref) => EstadisticasRepository(ref.watch(appDatabaseProvider)),
);

final anotacionesProvider = StreamProvider.family<List<Anotacion>, int>(
  (ref, libroId) => ref.watch(anotacionesRepositoryProvider).observar(libroId),
);
