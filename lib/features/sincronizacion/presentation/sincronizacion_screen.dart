import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formato.dart';
import '../data/cuenta.dart';
import 'control_sincronizacion.dart';

/// Ajustes → Cuenta y sincronización: iniciar sesión con Google y
/// sincronizar los datos del usuario entre dispositivos.
class SincronizacionScreen extends ConsumerStatefulWidget {
  const SincronizacionScreen({super.key});

  @override
  ConsumerState<SincronizacionScreen> createState() =>
      _SincronizacionScreenState();
}

class _SincronizacionScreenState extends ConsumerState<SincronizacionScreen> {
  bool _iniciando = false;

  Future<void> _iniciarSesion() async {
    final mensajes = ScaffoldMessenger.of(context);
    setState(() => _iniciando = true);
    try {
      await ref.read(controlSincronizacionProvider.notifier).iniciarSesion();
    } on ErrorCuenta catch (e) {
      mensajes.showSnackBar(SnackBar(content: Text(e.mensaje)));
    } finally {
      if (mounted) setState(() => _iniciando = false);
    }
  }

  Future<void> _sincronizar() async {
    final mensajes = ScaffoldMessenger.of(context);
    final resumen = await ref
        .read(controlSincronizacionProvider.notifier)
        .sincronizar();
    if (resumen == null) return;
    final partes = [
      if (resumen.recibidos > 0)
        resumen.recibidos == 1
            ? '1 libro actualizado con datos de la nube'
            : '${resumen.recibidos} libros actualizados con datos de la nube',
      if (resumen.enviados > 0)
        resumen.enviados == 1
            ? '1 libro subido'
            : '${resumen.enviados} libros subidos',
    ];
    mensajes.showSnackBar(
      SnackBar(
        content: Text(
          partes.isEmpty
              ? 'Todo estaba al día.'
              : 'Sincronizado: ${partes.join('; ')}.',
        ),
      ),
    );
  }

  Future<void> _cerrarSesion() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Tus datos se quedan en este dispositivo y en la nube, pero dejarán '
          'de sincronizarse hasta que vuelvas a iniciar sesión.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmado ?? false) {
      await ref.read(controlSincronizacionProvider.notifier).cerrarSesion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuenta = ref.watch(cuentaProvider);
    final tema = Theme.of(context);
    final estiloNota = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Cuenta y sincronización')),
      body: switch (cuenta) {
        AsyncData(value: final usuario?) => _ConSesion(
          usuario: usuario,
          estiloNota: estiloNota,
          alSincronizar: _sincronizar,
          alCerrarSesion: _cerrarSesion,
        ),
        AsyncData() => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Inicia sesión con tu cuenta de Google para tener tus estados '
              'de lectura, progreso, puntajes, marcadores y notas, '
              'colecciones, categorías, metas y portadas propias en todos '
              'tus dispositivos.\n\n'
              'Los libros no se suben: cada dispositivo usa sus propios '
              'archivos, y los datos de un libro se aplican cuando el escaneo '
              'lo encuentra.',
              style: estiloNota,
            ),
            const SizedBox(height: 24),
            Center(
              child: FilledButton.icon(
                onPressed: _iniciando ? null : _iniciarSesion,
                icon: _iniciando
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.login),
                label: const Text('Iniciar sesión con Google'),
              ),
            ),
          ],
        ),
        AsyncError() => Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No se pudo conectar con el servicio de cuentas.',
            style: estiloNota,
            textAlign: TextAlign.center,
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _ConSesion extends ConsumerWidget {
  const _ConSesion({
    required this.usuario,
    required this.estiloNota,
    required this.alSincronizar,
    required this.alCerrarSesion,
  });

  final CuentaUsuario usuario;
  final TextStyle? estiloNota;
  final VoidCallback alSincronizar;
  final VoidCallback alCerrarSesion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(controlSincronizacionProvider);
    final nombre = usuario.nombre ?? usuario.correo ?? 'Cuenta de Google';
    final foto = usuario.fotoUrl;
    final ultima = estado.ultimaMs;

    final String detalle;
    if (estado.enCurso) {
      detalle = 'Sincronizando…';
    } else if (estado.error case final error?) {
      detalle = error;
    } else if (ultima != null) {
      detalle =
          'Última vez: '
          '${formatearFecha(DateTime.fromMillisecondsSinceEpoch(ultima))}';
    } else {
      detalle = 'Aún no se ha sincronizado';
    }

    return ListView(
      children: [
        if (estado.enCurso) const LinearProgressIndicator(),
        ListTile(
          leading: CircleAvatar(
            foregroundImage: foto == null ? null : NetworkImage(foto),
            child: Text(nombre.characters.first.toUpperCase()),
          ),
          title: Text(nombre),
          subtitle: usuario.correo == null || usuario.nombre == null
              ? null
              : Text(usuario.correo!),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.sync),
          title: const Text('Sincronizar ahora'),
          subtitle: Text(detalle),
          enabled: !estado.enCurso,
          onTap: alSincronizar,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Text(
            'También se sincroniza sola al salir de la app y al volver '
            'después de un rato. Los libros no se suben, solo tus datos.',
            style: estiloNota,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Cerrar sesión'),
          enabled: !estado.enCurso,
          onTap: alCerrarSesion,
        ),
      ],
    );
  }
}
