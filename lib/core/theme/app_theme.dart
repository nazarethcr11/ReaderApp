import 'package:material_ui/material_ui.dart';

/// Temas Material 3 de la app.
abstract final class AppTheme {
  /// Marrón cálido, cercano al papel y la encuadernación.
  static const _semilla = Color(0xFF8D5524);

  static ThemeData claro() => _construir(Brightness.light);

  static ThemeData oscuro() => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brillo) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _semilla,
        brightness: brillo,
      ),
    );
  }
}
