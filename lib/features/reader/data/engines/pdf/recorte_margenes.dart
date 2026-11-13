import 'dart:typed_data';
import 'dart:ui';

/// Busca la zona con contenido de una página renderizada en pequeño.
///
/// [bgra] son los píxeles (4 bytes por píxel) de una imagen de
/// [ancho]×[alto]. Devuelve el rectángulo con contenido como fracciones de la
/// página (de 0 a 1), con una pequeña [holgura] alrededor.
///
/// Devuelve null si la página está en blanco o si el contenido llega tan
/// cerca de los bordes que no hay márgenes que recortar.
Rect? detectarContenido(
  Uint8List bgra,
  int ancho,
  int alto, {
  int umbralBlanco = 232,
  double holgura = 0.015,
}) {
  if (ancho <= 0 || alto <= 0 || bgra.length < ancho * alto * 4) return null;

  var minX = ancho, maxX = -1, minY = alto, maxY = -1;
  for (var y = 0; y < alto; y++) {
    final fila = y * ancho * 4;
    for (var x = 0; x < ancho; x++) {
      final i = fila + x * 4;
      // Un píxel cuenta como contenido si algún canal de color se aleja del
      // blanco. El cuarto byte (alfa) no se mira.
      if (bgra[i] < umbralBlanco ||
          bgra[i + 1] < umbralBlanco ||
          bgra[i + 2] < umbralBlanco) {
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
  }
  if (maxX < 0) return null; // Página en blanco.

  final contenido = Rect.fromLTRB(
    (minX / ancho - holgura).clamp(0.0, 1.0),
    (minY / alto - holgura).clamp(0.0, 1.0),
    ((maxX + 1) / ancho + holgura).clamp(0.0, 1.0),
    ((maxY + 1) / alto + holgura).clamp(0.0, 1.0),
  );
  // Si apenas hay margen, recortar no aporta nada.
  if (contenido.width > 0.97 && contenido.height > 0.97) return null;
  return contenido;
}
