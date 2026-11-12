import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Necesario para usar el motor de PDF (portadas) sin mostrar un visor.
  pdfrxFlutterInitialize();
  runApp(const ProviderScope(child: MiLectorApp()));
}
