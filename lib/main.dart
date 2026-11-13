import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import 'app.dart';
import 'features/reader/data/engines/foliate/precalentar_webview.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Necesario para usar el motor de PDF (portadas) sin mostrar un visor.
  pdfrxFlutterInitialize();
  // En la versión final, si una pantalla falla al dibujarse se muestra un
  // aviso legible en lugar de un recuadro gris. En depuración se conserva el
  // error detallado de Flutter.
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Material(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Algo ha fallado al mostrar esta pantalla.\n'
            'Vuelve atrás e inténtalo de nuevo.',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
  }
  runApp(const ProviderScope(child: MiLectorApp()));
  // No se espera: va en segundo plano mientras se muestra la biblioteca.
  unawaited(precalentarWebView());
}
