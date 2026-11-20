import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import 'reglas_seguimiento.dart';

/// Qué hacer con el período abierto al dejar un libro que se estaba leyendo
/// (pasarlo a "Por leer" o quitarle el estado).
enum DecisionPeriodo {
  /// Se borra, como si no se hubiera empezado.
  descartar,

  /// Se cierra con fecha de hoy.
  cerrarHoy,
}

/// Qué tiene que hacer la interfaz después de un cambio de estado.
enum ResultadoCambioEstado {
  /// Nada más.
  hecho,

  /// El libro se acaba de terminar: ofrecer el diálogo de puntaje.
  pedirPuntaje,

  /// Hay un período abierto: no se ha cambiado nada; hay que preguntar
  /// qué hacer con él ([DecisionPeriodo]) y volver a llamar.
  requiereDecision,
}

/// Único punto por el que cambia el estado de lectura de un libro. Mantiene
/// los períodos de lectura coherentes con el estado:
///
/// - → Leyendo sin período abierto: abre uno (relectura si ya hay alguno
///   cerrado). También desde Terminado.
/// - → Terminado: cierra el período abierto, si hay. Desde "Por leer" o sin
///   estado no se crea ninguno: no se inventan fechas.
/// - → Por leer o sin estado con un período abierto: exige una
///   [DecisionPeriodo].
class ServicioEstadoLectura {
  ServicioEstadoLectura(this._db, {DateTime Function()? reloj})
    : _reloj = reloj ?? DateTime.now;

  final AppDatabase _db;

  /// Fecha actual; en las pruebas se fija.
  final DateTime Function() _reloj;

  Future<PeriodoLectura?> _periodoAbierto(int libroId) {
    return (_db.select(_db.periodosLectura)
          ..where((p) => p.libroId.equals(libroId) & p.fin.isNull()))
        .getSingleOrNull();
  }

  Future<void> _cerrar(PeriodoLectura periodo, DateTime cuando) {
    // Un inicio editado a mano podría quedar en el futuro.
    final fin = cuando.isBefore(periodo.inicio) ? periodo.inicio : cuando;
    return (_db.update(_db.periodosLectura)
          ..where((p) => p.id.equals(periodo.id)))
        .write(PeriodosLecturaCompanion(fin: Value(fin)));
  }

  Future<ResultadoCambioEstado> cambiarEstado(
    int libroId,
    EstadoLectura? nuevo, {
    DecisionPeriodo? decision,
  }) {
    return _db.transaction(() async {
      final libro = await (_db.select(
        _db.libros,
      )..where((l) => l.id.equals(libroId))).getSingle();
      final abierto = await _periodoAbierto(libroId);
      final ahora = _reloj();

      switch (nuevo) {
        case EstadoLectura.leyendo:
          if (abierto == null) {
            final cerrados = await (_db.select(
              _db.periodosLectura,
            )..where((p) => p.libroId.equals(libroId))).get();
            await _db
                .into(_db.periodosLectura)
                .insert(
                  PeriodosLecturaCompanion.insert(
                    libroId: libroId,
                    inicio: ahora,
                    esRelectura: Value(cerrados.isNotEmpty),
                  ),
                );
          }
        case EstadoLectura.terminado:
          if (abierto != null) await _cerrar(abierto, ahora);
        case EstadoLectura.porLeer || null:
          if (abierto != null) {
            switch (decision) {
              case null:
                return ResultadoCambioEstado.requiereDecision;
              case DecisionPeriodo.descartar:
                await (_db.delete(
                  _db.periodosLectura,
                )..where((p) => p.id.equals(abierto.id))).go();
              case DecisionPeriodo.cerrarHoy:
                await _cerrar(abierto, ahora);
            }
          }
      }

      if (libro.estado != nuevo) {
        await (_db.update(_db.libros)..where((l) => l.id.equals(libroId)))
            .write(LibrosCompanion(estado: Value(nuevo)));
      }
      final recienTerminado =
          nuevo == EstadoLectura.terminado &&
          libro.estado != EstadoLectura.terminado;
      return recienTerminado
          ? ResultadoCambioEstado.pedirPuntaje
          : ResultadoCambioEstado.hecho;
    });
  }

  /// Al abrir un libro: anota la fecha y, si [marcarLeyendo] (el ajuste
  /// "Marcar como leyendo al abrir") y el libro está por leer o sin estado,
  /// lo pasa a "Leyendo".
  Future<void> registrarApertura(int libroId, {required bool marcarLeyendo}) {
    return _db.transaction(() async {
      final libro = await (_db.select(
        _db.libros,
      )..where((l) => l.id.equals(libroId))).getSingle();
      await (_db.update(_db.libros)..where((l) => l.id.equals(libroId))).write(
        LibrosCompanion(ultimaLectura: Value(_reloj())),
      );
      if (pasaALeyendoAlAbrir(
        libro.estado,
        marcarLeyendoAlAbrir: marcarLeyendo,
      )) {
        await cambiarEstado(libroId, EstadoLectura.leyendo);
      }
    });
  }

  /// Guarda el puntaje (null lo quita). Lanza [ArgumentError] si no va de 1
  /// a 5 en pasos de 0,25.
  Future<void> guardarPuntaje(int libroId, double? puntaje) {
    if (puntaje != null && !puntajeValido(puntaje)) {
      throw ArgumentError.value(
        puntaje,
        'puntaje',
        'Debe ir de 1 a 5 en pasos de 0,25',
      );
    }
    return (_db.update(_db.libros)..where((l) => l.id.equals(libroId))).write(
      LibrosCompanion(puntaje: Value(puntaje)),
    );
  }

  /// Estado, puntaje y períodos actuales del libro, para poder deshacer un
  /// cambio de estado con [restaurar].
  Future<InstantaneaEstado> instantanea(int libroId) {
    return _db.transaction(() async {
      final libro = await (_db.select(
        _db.libros,
      )..where((l) => l.id.equals(libroId))).getSingle();
      final periodos = await (_db.select(
        _db.periodosLectura,
      )..where((p) => p.libroId.equals(libroId))).get();
      return (
        libroId: libroId,
        estado: libro.estado,
        puntaje: libro.puntaje,
        periodos: periodos,
      );
    });
  }

  /// Deja el libro exactamente como estaba en [instantanea]: estado,
  /// puntaje y períodos (con sus mismos ids).
  Future<void> restaurar(InstantaneaEstado instantanea) {
    final id = instantanea.libroId;
    return _db.transaction(() async {
      await (_db.update(_db.libros)..where((l) => l.id.equals(id))).write(
        LibrosCompanion(
          estado: Value(instantanea.estado),
          puntaje: Value(instantanea.puntaje),
        ),
      );
      await (_db.delete(
        _db.periodosLectura,
      )..where((p) => p.libroId.equals(id))).go();
      // Mismos ids y uuid, con la hora de ahora (ver
      // `PeriodosRepository.reponer`).
      final ahora = DateTime.now().millisecondsSinceEpoch;
      for (final periodo in instantanea.periodos) {
        await _db
            .into(_db.periodosLectura)
            .insert(periodo.copyWith(actualizadoMs: ahora));
      }
    });
  }
}

/// Lo necesario para deshacer un cambio de estado.
typedef InstantaneaEstado = ({
  int libroId,
  EstadoLectura? estado,
  double? puntaje,
  List<PeriodoLectura> periodos,
});

final servicioEstadoLecturaProvider = Provider<ServicioEstadoLectura>(
  (ref) => ServicioEstadoLectura(ref.watch(appDatabaseProvider)),
);
