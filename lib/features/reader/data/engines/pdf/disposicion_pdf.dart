import 'dart:math' as math;
import 'dart:ui';

/// Forma de presentar las páginas de un PDF.
enum ModoPdf {
  /// Una página por pantalla, con deslizamiento horizontal.
  pagina,

  /// Todas las páginas seguidas, con desplazamiento vertical.
  continuo,
}

/// Rectángulo de cada página y tamaño total del documento.
class DisposicionPdf {
  const DisposicionPdf({required this.paginas, required this.documento});

  final List<Rect> paginas;
  final Size documento;
}

/// Coloca las páginas usando como unidad el píxel lógico de la pantalla, de
/// modo que con zoom 1 el documento ya está ajustado:
///
/// - [ModoPdf.pagina]: cada página ocupa una "ranura" del tamaño de la vista
///   y se ajusta entera dentro de ella (zoom 1 = ajustar a la página).
/// - [ModoPdf.continuo]: cada página ocupa todo el ancho de la vista
///   (zoom 1 = ajustar al ancho).
DisposicionPdf calcularDisposicion({
  required List<Size> paginas,
  required Size vista,
  required ModoPdf modo,
  double separacion = 8,
}) {
  // Evita divisiones por cero con páginas de tamaño aún desconocido.
  double seguro(double valor) => valor > 0 ? valor : 1;

  if (vista.isEmpty) {
    // Aún no se conoce el tamaño de la vista: tamaño natural, en columna.
    final rects = <Rect>[];
    var y = 0.0;
    var ancho = 0.0;
    for (final p in paginas) {
      rects.add(Rect.fromLTWH(0, y, p.width, p.height));
      y += p.height + separacion;
      ancho = math.max(ancho, p.width);
    }
    return DisposicionPdf(
      paginas: rects,
      documento: Size(seguro(ancho), seguro(y - separacion)),
    );
  }

  if (modo == ModoPdf.pagina) {
    final rects = <Rect>[];
    for (var i = 0; i < paginas.length; i++) {
      final ancho = seguro(paginas[i].width);
      final alto = seguro(paginas[i].height);
      final escala = math.min(vista.width / ancho, vista.height / alto);
      final centro = Offset((i + 0.5) * vista.width, vista.height / 2);
      rects.add(
        Rect.fromCenter(
          center: centro,
          width: ancho * escala,
          height: alto * escala,
        ),
      );
    }
    return DisposicionPdf(
      paginas: rects,
      documento: Size(math.max(1, paginas.length) * vista.width, vista.height),
    );
  }

  final rects = <Rect>[];
  var y = 0.0;
  for (final p in paginas) {
    final alto = vista.width * seguro(p.height) / seguro(p.width);
    rects.add(Rect.fromLTWH(0, y, vista.width, alto));
    y += alto + separacion;
  }
  return DisposicionPdf(
    paginas: rects,
    documento: Size(vista.width, seguro(y - separacion)),
  );
}
