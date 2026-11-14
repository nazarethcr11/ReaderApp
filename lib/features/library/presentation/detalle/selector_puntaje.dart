import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/estrellas_puntaje.dart';
import '../../../seguimiento/domain/reglas_seguimiento.dart';

/// Puntaje que corresponde a tocar en [fraccion] (0 = borde izquierdo de la
/// primera estrella, 1 = borde derecho de la última): se redondea hacia
/// arriba al cuarto de estrella y nunca baja de 1.
double puntajeEnPosicion(double fraccion) {
  final estrellas = fraccion.clamp(0.0, 1.0) * puntajeMaximo;
  final pasos = (estrellas / pasoPuntaje).ceil();
  return (pasos * pasoPuntaje).clamp(puntajeMinimo, puntajeMaximo);
}

/// Cinco estrellas para elegir un puntaje de 1 a 5 en pasos de 0,25:
/// tocando o arrastrando. Mientras se arrastra se muestra el valor y al
/// soltar se llama a [alCambiar]. Con un lector de pantalla funciona como
/// un control deslizante (subir y bajar de 0,25 en 0,25).
class SelectorPuntaje extends StatefulWidget {
  const SelectorPuntaje({
    super.key,
    required this.valor,
    required this.alCambiar,
    this.habilitado = true,
    this.tamano = 40,
  });

  /// Null: sin puntaje.
  final double? valor;
  final ValueChanged<double> alCambiar;
  final bool habilitado;
  final double tamano;

  @override
  State<SelectorPuntaje> createState() => _SelectorPuntajeState();
}

class _SelectorPuntajeState extends State<SelectorPuntaje> {
  /// Valor mientras se arrastra (aún sin guardar).
  double? _arrastre;

  double get _ancho => widget.tamano * 5;

  double _enPunto(double x) => puntajeEnPosicion(x / _ancho);

  void _elegir(double valor) {
    setState(() => _arrastre = null);
    if (valor != widget.valor) widget.alCambiar(valor);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final mostrado = _arrastre ?? widget.valor;
    final color = widget.habilitado
        ? tema.colorScheme.primary
        : tema.colorScheme.onSurface.withValues(alpha: 0.38);
    final texto = mostrado == null ? '—' : textoPuntaje(mostrado);

    final estrellas = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          _Estrella(
            relleno: ((mostrado ?? 0) - (i - 1)).clamp(0.0, 1.0),
            tamano: widget.tamano,
            color: color,
          ),
      ],
    );

    final valor = mostrado ?? puntajeMinimo;
    return Semantics(
      slider: true,
      enabled: widget.habilitado,
      label: 'Puntaje',
      value: mostrado == null ? 'Sin puntaje' : '$texto de 5',
      increasedValue: textoPuntaje(
        (valor + pasoPuntaje).clamp(puntajeMinimo, puntajeMaximo),
      ),
      decreasedValue: textoPuntaje(
        (valor - pasoPuntaje).clamp(puntajeMinimo, puntajeMaximo),
      ),
      onIncrease: widget.habilitado
          ? () => _elegir(
              mostrado == null
                  ? puntajeMinimo
                  : (valor + pasoPuntaje).clamp(puntajeMinimo, puntajeMaximo),
            )
          : null,
      onDecrease: widget.habilitado && mostrado != null
          ? () => _elegir(
              (valor - pasoPuntaje).clamp(puntajeMinimo, puntajeMaximo),
            )
          : null,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: widget.habilitado
                ? (d) => _elegir(_enPunto(d.localPosition.dx))
                : null,
            onHorizontalDragUpdate: widget.habilitado
                ? (d) =>
                      setState(() => _arrastre = _enPunto(d.localPosition.dx))
                : null,
            onHorizontalDragEnd: widget.habilitado
                ? (_) {
                    if (_arrastre case final valor?) _elegir(valor);
                  }
                : null,
            child: estrellas,
          ),
          const SizedBox(width: 12),
          Text(
            texto,
            style: tema.textTheme.titleLarge?.copyWith(
              color: widget.habilitado ? null : color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Estrella rellena en la fracción [relleno] (0 a 1), de izquierda a
/// derecha.
class _Estrella extends StatelessWidget {
  const _Estrella({
    required this.relleno,
    required this.tamano,
    required this.color,
  });

  final double relleno;
  final double tamano;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamano,
      height: tamano,
      child: Stack(
        children: [
          Icon(Icons.star_border, size: tamano, color: color),
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: relleno,
              child: Icon(Icons.star, size: tamano, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
