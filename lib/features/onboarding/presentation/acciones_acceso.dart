import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/acceso_almacenamiento.dart';
import '../../../core/storage/carpetas_repository.dart';

/// Alternativa al permiso: el usuario elige una carpeta con el selector del
/// sistema y, si lo hace, la app pasa a trabajar solo con carpetas añadidas.
Future<void> elegirCarpetaYContinuar(
  BuildContext context,
  WidgetRef ref,
) async {
  final mensajes = ScaffoldMessenger.of(context);
  final acceso = ref.read(accesoProvider.notifier);
  final carpetas = ref.read(carpetasRepositoryProvider);
  try {
    final anadida = await carpetas.elegirYAnadir();
    if (anadida) {
      await acceso.usarSoloCarpetas();
    } else {
      mensajes.showSnackBar(
        const SnackBar(content: Text('No se eligió ninguna carpeta.')),
      );
    }
  } on PlatformException catch (e) {
    mensajes.showSnackBar(
      SnackBar(content: Text(e.message ?? 'No se pudo añadir la carpeta.')),
    );
  }
}
