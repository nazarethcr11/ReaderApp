import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'archivo_recibido.dart';

/// Puente con el código nativo de Android (ver `MainActivity.kt`).
class PlataformaAndroid {
  PlataformaAndroid() {
    _canal.setMethodCallHandler(_alRecibirLlamada);
  }

  static const _canal = MethodChannel('milector/plataforma');

  final _archivos = StreamController<ArchivoRecibido>.broadcast();

  /// Archivos que llegan por "Abrir con…" mientras la app está abierta.
  Stream<ArchivoRecibido> get archivosRecibidos => _archivos.stream;

  /// Nivel de API de Android del dispositivo (30 = Android 11).
  Future<int> sdkInt() async => (await _canal.invokeMethod<int>('sdkInt'))!;

  /// Archivo con el que se abrió la app, si lo hubo. Solo se entrega una vez.
  Future<ArchivoRecibido?> archivoInicial() async {
    final mapa = await _canal.invokeMapMethod<Object?, Object?>(
      'archivoInicial',
    );
    return mapa == null ? null : ArchivoRecibido.desdeMapa(mapa);
  }

  /// Abre el selector de carpetas del sistema. Devuelve null si se cancela.
  Future<CarpetaElegida?> elegirCarpeta() async {
    final mapa = await _canal.invokeMapMethod<Object?, Object?>(
      'elegirCarpeta',
    );
    if (mapa == null) return null;
    return CarpetaElegida(
      uri: mapa['uri']! as String,
      nombre: mapa['nombre']! as String,
    );
  }

  /// Devuelve al sistema el permiso persistente de una carpeta.
  Future<void> liberarCarpeta(String uri) =>
      _canal.invokeMethod<void>('liberarCarpeta', {'uri': uri});

  Future<void> _alRecibirLlamada(MethodCall llamada) async {
    if (llamada.method == 'archivoRecibido') {
      final mapa = llamada.arguments as Map<Object?, Object?>;
      _archivos.add(ArchivoRecibido.desdeMapa(mapa));
    }
  }

  void cerrar() {
    _canal.setMethodCallHandler(null);
    _archivos.close();
  }
}

final plataformaProvider = Provider<PlataformaAndroid>((ref) {
  final plataforma = PlataformaAndroid();
  ref.onDispose(plataforma.cerrar);
  return plataforma;
});

/// Archivo con el que se lanzó la app desde "Abrir con…" (null si no hubo).
final archivoInicialProvider = FutureProvider<ArchivoRecibido?>(
  (ref) => ref.watch(plataformaProvider).archivoInicial(),
);
