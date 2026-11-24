import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/preferencias_repository.dart';

/// Una traducción lanzada desde este dispositivo que todavía no se ha
/// guardado en la biblioteca (o que falló y el usuario aún no ha visto).
class TraduccionPendiente {
  const TraduccionPendiente({
    required this.jobId,
    required this.libroId,
    required this.titulo,
    required this.rutaStorage,
    required this.creadaMs,
    this.archivo,
  });

  factory TraduccionPendiente.desdeJson(Map<String, Object?> json) =>
      TraduccionPendiente(
        jobId: json['jobId']! as String,
        libroId: (json['libroId']! as num).toInt(),
        titulo: json['titulo']! as String,
        rutaStorage: json['rutaStorage']! as String,
        creadaMs: (json['creadaMs']! as num).toInt(),
        archivo: json['archivo'] as String?,
      );

  final String jobId;

  /// Libro original.
  final int libroId;

  /// Título visible del original al lanzarla (el nuevo será "Título (ES)").
  final String titulo;

  /// El EPUB subido (`uploads/{uid}/…`), que se borra al terminar.
  final String rutaStorage;
  final int creadaMs;

  /// Dónde se guarda la traducción en el dispositivo, fijado antes de
  /// descargarla: así un reintento no crea un segundo archivo.
  final String? archivo;

  TraduccionPendiente conArchivo(String archivo) => TraduccionPendiente(
    jobId: jobId,
    libroId: libroId,
    titulo: titulo,
    rutaStorage: rutaStorage,
    creadaMs: creadaMs,
    archivo: archivo,
  );

  Map<String, Object?> aJson() => {
    'jobId': jobId,
    'libroId': libroId,
    'titulo': titulo,
    'rutaStorage': rutaStorage,
    'creadaMs': creadaMs,
    if (archivo != null) 'archivo': archivo,
  };
}

/// Las traducciones pendientes, guardadas en la preferencia
/// [ClavesPreferencias.traduccionesPendientes] para retomarlas tras cerrar
/// la app.
class TraduccionesPendientes {
  TraduccionesPendientes(this._preferencias);

  final PreferenciasRepository _preferencias;

  /// Las más antiguas primero. Un valor ilegible cuenta como lista vacía.
  Future<List<TraduccionPendiente>> leer() async {
    final texto = await _preferencias.leer(
      ClavesPreferencias.traduccionesPendientes,
    );
    if (texto == null || texto.isEmpty) return const [];
    try {
      return [
        for (final item in jsonDecode(texto) as List<Object?>)
          TraduccionPendiente.desdeJson(item! as Map<String, Object?>),
      ];
    } on Object {
      return const [];
    }
  }

  /// Añade [pendiente] o sustituye la del mismo trabajo.
  Future<void> guardar(TraduccionPendiente pendiente) async {
    final lista = [
      for (final p in await leer())
        if (p.jobId != pendiente.jobId) p,
      pendiente,
    ]..sort((a, b) => a.creadaMs.compareTo(b.creadaMs));
    await _escribir(lista);
  }

  Future<void> quitar(String jobId) async {
    await _escribir([
      for (final p in await leer())
        if (p.jobId != jobId) p,
    ]);
  }

  Future<void> _escribir(List<TraduccionPendiente> lista) => lista.isEmpty
      ? _preferencias.borrar(ClavesPreferencias.traduccionesPendientes)
      : _preferencias.guardar(
          ClavesPreferencias.traduccionesPendientes,
          jsonEncode([for (final p in lista) p.aJson()]),
        );
}

final traduccionesPendientesProvider = Provider<TraduccionesPendientes>(
  (ref) => TraduccionesPendientes(ref.watch(preferenciasRepositoryProvider)),
);
