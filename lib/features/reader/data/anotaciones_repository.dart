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

  Future<Anotacion> leer(int id) {
    return (_db.select(
      _db.anotaciones,
    )..where((a) => a.id.equals(id))).getSingle();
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

final anotacionesProvider = StreamProvider.family<List<Anotacion>, int>(
  (ref, libroId) => ref.watch(anotacionesRepositoryProvider).observar(libroId),
);
