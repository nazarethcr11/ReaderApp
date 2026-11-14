import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/plataforma_android.dart';

/// Portadas que elige el usuario, en `<datos>/portadas_propias/`. Cada una
/// con un nombre nuevo (id del libro y hora) para que la imagen no se quede
/// en la caché con la anterior y para poder deshacer el cambio. Las que ya
/// no usa ningún libro se borran al final de cada escaneo.
class PortadasPropias {
  PortadasPropias(this._directorioDatos);

  static const carpeta = 'portadas_propias';

  final Future<String> Function() _directorioDatos;

  /// Prefijo de las descargadas de internet: se pueden sustituir por otra
  /// de internet; las elegidas a mano, no.
  static const _prefijoInternet = 'web_';

  /// Si [ruta] es una portada descargada (no elegida a mano).
  static bool esDeInternet(String ruta) =>
      ruta.split(RegExp(r'[/\\]')).last.startsWith(_prefijoInternet);

  /// Guarda [jpeg] como portada del libro [libroId] y devuelve su ruta.
  Future<String> guardar(
    int libroId,
    Uint8List jpeg, {
    bool deInternet = false,
  }) async {
    final directorio = Directory('${await _directorioDatos()}/$carpeta');
    await directorio.create(recursive: true);
    final prefijo = deInternet ? _prefijoInternet : '';
    final archivo = File(
      '${directorio.path}/$prefijo${libroId}_'
      '${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await archivo.writeAsBytes(jpeg, flush: true);
    return archivo.path;
  }
}

final portadasPropiasProvider = Provider<PortadasPropias>(
  (ref) => PortadasPropias(
    () async => (await ref.read(plataformaProvider).infoAlmacenamiento())
        .directorioDatos,
  ),
);
