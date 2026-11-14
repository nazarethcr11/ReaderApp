// Recorte de una portada elegida por el usuario. Dart puro (paquete
// `image`): se ejecuta fuera del hilo de la interfaz con `Isolate.run`.
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Rectángulo en píxeles de la imagen original.
typedef RectanguloPx = ({int x, int y, int ancho, int alto});

/// Proporción de las portadas: 2 de ancho por 3 de alto.
const proporcionPortada = 2 / 3;

/// Redondea un recorte calculado en coma flotante y lo mete dentro de la
/// imagen ([anchoImagen] × [altoImagen]), sin dejarlo vacío.
RectanguloPx ajustarRecorte({
  required double x,
  required double y,
  required double ancho,
  required double alto,
  required int anchoImagen,
  required int altoImagen,
}) {
  final a = ancho.round().clamp(1, anchoImagen);
  final h = alto.round().clamp(1, altoImagen);
  final izquierda = x.round().clamp(0, anchoImagen - a);
  final arriba = y.round().clamp(0, altoImagen - h);
  return (x: izquierda, y: arriba, ancho: a, alto: h);
}

/// [recortarPortada] en otro isolate, para no congelar la interfaz.
///
/// Es una función de nivel superior a propósito: el cierre que recibe
/// `Isolate.run` solo puede capturar datos enviables. Creado dentro de un
/// `State` arrastraría el widget entero y fallaría.
Future<Uint8List> recortarPortadaEnSegundoPlano(
  Uint8List original,
  RectanguloPx area,
) {
  return Isolate.run(() => recortarPortada(original, area));
}

/// Una portada descargada, reducida a [altoMaximo] px de alto y en JPEG.
/// Lanza [FormatException] si no es una imagen.
Uint8List reducirPortada(Uint8List original, {int altoMaximo = 900}) {
  final imagen = img.decodeImage(original);
  if (imagen == null) {
    throw const FormatException('No se reconoce el formato de la imagen.');
  }
  return recortarPortada(original, (
    x: 0,
    y: 0,
    ancho: imagen.width,
    alto: imagen.height,
  ), altoMaximo: altoMaximo);
}

/// [reducirPortada] en otro isolate (ver [recortarPortadaEnSegundoPlano]).
Future<Uint8List> reducirPortadaEnSegundoPlano(Uint8List original) {
  return Isolate.run(() => reducirPortada(original));
}

/// Recorta [original] (JPEG, PNG, WebP…) a [area], respetando su
/// orientación EXIF, y lo reduce a [altoMaximo] píxeles de alto como mucho.
/// Devuelve un JPEG. Lanza [FormatException] si no se puede decodificar.
Uint8List recortarPortada(
  Uint8List original,
  RectanguloPx area, {
  int altoMaximo = 900,
}) {
  final decodificada = img.decodeImage(original);
  if (decodificada == null) {
    throw const FormatException('No se reconoce el formato de la imagen.');
  }
  final derecha = img.bakeOrientation(decodificada);
  final ajustada = ajustarRecorte(
    x: area.x.toDouble(),
    y: area.y.toDouble(),
    ancho: area.ancho.toDouble(),
    alto: area.alto.toDouble(),
    anchoImagen: derecha.width,
    altoImagen: derecha.height,
  );
  var recorte = img.copyCrop(
    derecha,
    x: ajustada.x,
    y: ajustada.y,
    width: ajustada.ancho,
    height: ajustada.alto,
  );
  if (recorte.height > altoMaximo) {
    recorte = img.copyResize(
      recorte,
      height: altoMaximo,
      interpolation: img.Interpolation.average,
    );
  }
  return img.encodeJpg(recorte, quality: 88);
}
