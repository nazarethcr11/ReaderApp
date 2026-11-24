import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/rutas.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../domain/traduccion.dart';
import 'control_traducciones.dart';

/// Traducciones lanzadas desde este dispositivo: en curso, guardadas en esta
/// sesión y fallidas sin descartar (Ajustes › Traducciones).
class TraduccionesScreen extends ConsumerStatefulWidget {
  const TraduccionesScreen({super.key});

  @override
  ConsumerState<TraduccionesScreen> createState() => _TraduccionesScreenState();
}

class _TraduccionesScreenState extends ConsumerState<TraduccionesScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(controlTraduccionesProvider.notifier).reanudar());
  }

  @override
  Widget build(BuildContext context) {
    final todas = ref.watch(controlTraduccionesProvider).values.toList()
      ..sort((a, b) => b.pendiente.creadaMs.compareTo(a.pendiente.creadaMs));

    return Scaffold(
      appBar: AppBar(title: const Text('Traducciones')),
      body: todas.isEmpty
          ? const EstadoVacio(
              icono: Icons.translate,
              titulo: 'Ninguna traducción en curso',
              mensaje:
                  'Para traducir un EPUB al español, mantenlo pulsado en la '
                  'Biblioteca y elige «Traducir al español».',
            )
          : ListView(
              children: [
                for (final seguimiento in todas)
                  ListTile(
                    leading: Icon(_icono(seguimiento)),
                    title: Text(
                      seguimiento.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(_estado(seguimiento)),
                    onTap: () => context.push(
                      Rutas.traduccion(seguimiento.pendiente.jobId),
                    ),
                  ),
              ],
            ),
    );
  }

  static IconData _icono(SeguimientoTraduccion s) {
    if (s.guardada) return Icons.check_circle_outline;
    if (s.fallida) return Icons.error_outline;
    if (s.problema != null) return Icons.cloud_off_outlined;
    return Icons.hourglass_top;
  }

  static String _estado(SeguimientoTraduccion s) {
    final trabajo = s.trabajo;
    if (s.guardada) {
      return trabajo != null && trabajo.sinRevision
          ? 'En tu biblioteca · sin revisión de Claude'
          : 'En tu biblioteca';
    }
    if (s.problema != null) return s.problema!;
    if (trabajo == null) return 'Conectando…';
    if (trabajo.etapa == EtapaTraduccion.fallido) {
      return trabajo.mensajeError ?? 'No se pudo traducir';
    }
    if (trabajo.etapa == EtapaTraduccion.listo) return 'Guardando…';
    return '${trabajo.etapa.etiqueta} · ${trabajo.progreso} %';
  }
}
