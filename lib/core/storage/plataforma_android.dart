import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'archivo_recibido.dart';

/// Dónde están los archivos del usuario y dónde guarda la app los suyos.
class InfoAlmacenamiento {
  const InfoAlmacenamiento({
    required this.raices,
    required this.directorioDatos,
  });

  /// Rutas raíz a escanear: almacenamiento interno y tarjetas SD montadas.
  final List<String> raices;

  /// Carpeta privada de la app (para la caché de portadas).
  final String directorioDatos;
}

/// Puente con el código nativo de Android (ver `MainActivity.kt`).
class PlataformaAndroid {
  PlataformaAndroid() {
    _canal.setMethodCallHandler(_alRecibirLlamada);
  }

  static const _canal = MethodChannel('milector/plataforma');

  final _archivos = StreamController<ArchivoRecibido>.broadcast();
  final _volumen = StreamController<int>.broadcast();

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

  /// Raíces de almacenamiento (interno y tarjeta SD) y carpeta de datos.
  Future<InfoAlmacenamiento> infoAlmacenamiento() async {
    final mapa = await _canal.invokeMapMethod<Object?, Object?>(
      'infoAlmacenamiento',
    );
    return InfoAlmacenamiento(
      raices: (mapa!['raices']! as List<Object?>).cast<String>(),
      directorioDatos: mapa['directorioDatos']! as String,
    );
  }

  /// Devuelve al sistema el permiso persistente de una carpeta.
  Future<void> liberarCarpeta(String uri) =>
      _canal.invokeMethod<void>('liberarCarpeta', {'uri': uri});

  /// Pulsaciones de los botones de volumen mientras están capturados:
  /// 1 al bajar el volumen (página siguiente) y -1 al subirlo (anterior).
  Stream<int> get teclasVolumen => _volumen.stream;

  /// Con [activo], los botones de volumen dejan de cambiar el volumen y se
  /// entregan por [teclasVolumen]. Hay que desactivarlo al salir del lector.
  Future<void> capturarVolumen(bool activo) =>
      _canal.invokeMethod<void>('capturarVolumen', activo);

  /// Brillo de la ventana de la app, de 0 a 1. Null devuelve el control al
  /// sistema. No cambia el brillo del resto del teléfono.
  Future<void> fijarBrillo(double? brillo) =>
      _canal.invokeMethod<void>('fijarBrillo', brillo);

  /// Impide que la pantalla se apague mientras [activo] sea true.
  Future<void> mantenerPantalla(bool activo) =>
      _canal.invokeMethod<void>('mantenerPantalla', activo);

  /// Nivel de batería de 0 a 100, o null si no se puede saber.
  Future<int?> nivelBateria() => _canal.invokeMethod<int>('nivelBateria');

  /// Envía [texto] a otra app: `buscar` (búsqueda web), `traducir` o
  /// `compartir`. Devuelve false si ninguna app puede hacerlo.
  Future<bool> accionTexto(String tipo, String texto) async =>
      await _canal.invokeMethod<bool>('accionTexto', {
        'tipo': tipo,
        'texto': texto,
      }) ??
      false;

  /// Deja elegir un archivo `.ttf` u `.otf` y lo copia a la carpeta de
  /// fuentes de la app. Devuelve su nombre, o null si se cancela.
  /// Lanza [PlatformException] si el archivo no es una fuente.
  Future<String?> elegirFuente() => _canal.invokeMethod<String>('elegirFuente');

  /// Deja elegir con el selector del sistema dónde guardar el archivo
  /// [ruta] (con el nombre propuesto [nombre]) y lo copia ahí. Devuelve
  /// false si se canceló. Lanza [PlatformException] si la copia falla.
  Future<bool> guardarDocumento({
    required String ruta,
    required String nombre,
  }) async =>
      await _canal.invokeMethod<bool>('guardarDocumento', {
        'ruta': ruta,
        'nombre': nombre,
      }) ??
      false;

  /// Deja elegir un archivo con el selector del sistema y devuelve la ruta
  /// de una copia en la caché de la app, o null si se canceló. Lanza
  /// [PlatformException] si no se pudo leer.
  Future<String?> abrirDocumento() =>
      _canal.invokeMethod<String>('abrirDocumento');

  /// Si hay conexión a internet y si es por Wi-Fi (o cualquier red sin
  /// límite de datos).
  Future<({bool conectada, bool wifi})> estadoRed() async {
    final mapa = await _canal.invokeMapMethod<String, bool>('estadoRed');
    return (
      conectada: mapa?['conectada'] ?? false,
      wifi: mapa?['wifi'] ?? false,
    );
  }

  /// Abre el menú del sistema para enviar el archivo [ruta] a otra app.
  /// Devuelve false si no se pudo (archivo inexistente o ninguna app).
  Future<bool> compartirArchivo(String ruta) async =>
      await _canal.invokeMethod<bool>('compartirArchivo', {'ruta': ruta}) ??
      false;

  Future<void> _alRecibirLlamada(MethodCall llamada) async {
    switch (llamada.method) {
      case 'archivoRecibido':
        final mapa = llamada.arguments as Map<Object?, Object?>;
        _archivos.add(ArchivoRecibido.desdeMapa(mapa));
      case 'teclaVolumen':
        _volumen.add(llamada.arguments as int);
    }
  }

  void cerrar() {
    _canal.setMethodCallHandler(null);
    _archivos.close();
    _volumen.close();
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
