import 'package:book_reader/core/database/app_database.dart';
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/features/seguimiento/data/estadisticas_lectura_repository.dart';
import 'package:book_reader/features/seguimiento/data/estadisticas_repository.dart';
import 'package:book_reader/features/seguimiento/domain/estadisticas_lectura.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late EstadisticasRepository repo;
  late int libroId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = EstadisticasRepository(db);
    libroId = await db
        .into(db.libros)
        .insert(
          LibrosCompanion.insert(
            ruta: '/libros/a.epub',
            carpeta: '/libros',
            nombreArchivo: 'a.epub',
            formato: FormatoLibro.epub,
            tamano: 100,
            modificadoMs: 1,
            titulo: 'Libro A',
          ),
        );
  });

  tearDown(() => db.close());

  test('la sesión en curso se crea una vez y después se actualiza', () async {
    final inicio = DateTime(2026, 11, 13, 9);

    final id = await repo.guardarSesion(
      libroId: libroId,
      inicio: inicio,
      segundos: 60,
      unidades: 2,
    );
    // Guardados periódicos y al pasar a segundo plano: misma fila.
    expect(
      await repo.guardarSesion(
        id: id,
        libroId: libroId,
        inicio: inicio,
        segundos: 120,
        unidades: 5,
      ),
      id,
    );

    final sesiones = await db.select(db.sesionesLectura).get();
    expect(sesiones, hasLength(1));
    expect(sesiones.single.segundos, 120);
    expect(sesiones.single.unidades, 5);
    expect(sesiones.single.inicio, inicio);

    final tiempo = await EstadisticasLecturaRepository(db)
        .tiempo(const FiltroEstadisticas(), hoy: DateTime(2026, 11, 13))
        .first;
    expect(tiempo.sesiones, 1);
    expect(tiempo.segundos, 120);
  });
}
