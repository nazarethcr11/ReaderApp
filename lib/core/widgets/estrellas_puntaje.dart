import 'package:material_ui/material_ui.dart';

/// Puntaje legible: "3", "3,25", "4,5".
String textoPuntaje(double puntaje) => puntaje
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'\.?0+$'), '')
    .replaceAll('.', ',');

/// Cinco estrellas para un puntaje de 1 a 5 (medias estrellas para las
/// fracciones). Para los lectores de pantalla se lee como "Puntaje: 3,25
/// de 5".
class EstrellasPuntaje extends StatelessWidget {
  const EstrellasPuntaje({
    super.key,
    required this.puntaje,
    this.tamano = 24,
    this.color,
  });

  final double puntaje;
  final double tamano;

  /// Por defecto, el color primario del tema.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.primary;
    return Semantics(
      label: 'Puntaje: ${textoPuntaje(puntaje)} de 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              puntaje >= i
                  ? Icons.star
                  : puntaje > i - 1
                  ? Icons.star_half
                  : Icons.star_border,
              size: tamano,
              color: color,
            ),
        ],
      ),
    );
  }
}
