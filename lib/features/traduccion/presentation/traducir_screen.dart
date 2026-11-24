import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/libro_visible.dart';
import '../../../core/router/rutas.dart';
import '../../../core/utils/formato.dart';
import '../../library/data/biblioteca_repository.dart';
import '../data/nube_traduccion.dart';
import '../data/servicio_traduccion.dart';
import '../domain/traduccion.dart';
import 'control_traducciones.dart';

/// Envía un libro a traducir: comprueba la sesión, sube el EPUB, muestra la
/// estimación (tamaño, motor y costo) y, si se confirma, lanza la traducción
/// y abre su progreso.
class TraducirScreen extends ConsumerStatefulWidget {
  const TraducirScreen({required this.libroId, super.key});

  final int libroId;

  @override
  ConsumerState<TraducirScreen> createState() => _TraducirScreenState();
}

enum _Fase {
  preparando,
  sinSesion,
  subiendo,
  estimando,
  lista,
  enviando,
  error,
}

class _TraducirScreenState extends ConsumerState<TraducirScreen> {
  _Fase _fase = _Fase.preparando;
  Libro? _libro;
  double _progresoSubida = 0;
  String? _rutaStorage;
  Estimacion? _estimacion;
  String? _error;
  bool _revisar = true;

  /// Ya se lanzó: la subida pertenece a la traducción y no se borra.
  bool _lanzada = false;

  ServicioTraduccion get _servicio => ref.read(servicioTraduccionProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_empezar());
  }

  @override
  void dispose() {
    // Salir sin traducir: el EPUB subido ya no sirve.
    final ruta = _rutaStorage;
    if (ruta != null && !_lanzada) unawaited(_servicio.descartarSubida(ruta));
    super.dispose();
  }

  void _cambiar(_Fase fase, {String? error}) {
    if (!mounted) return;
    setState(() {
      _fase = fase;
      _error = error;
    });
  }

  Future<void> _empezar() async {
    _cambiar(_Fase.preparando);
    try {
      final libro =
          _libro ??
          await ref
              .read(bibliotecaRepositoryProvider)
              .obtenerLibro(widget.libroId);
      if (libro == null) {
        _cambiar(_Fase.error, error: 'Este libro ya no está en la biblioteca.');
        return;
      }
      _libro = libro;
      if (await ref.read(nubeTraduccionProvider).uid() == null) {
        _cambiar(_Fase.sinSesion);
        return;
      }
      if (_rutaStorage == null) {
        _cambiar(_Fase.subiendo);
        _rutaStorage = await _servicio.subir(
          libro,
          alProgresar: (fraccion) {
            if (mounted) setState(() => _progresoSubida = fraccion);
          },
        );
      }
      await _estimar();
    } on ErrorTraduccion catch (e) {
      _cambiar(_Fase.error, error: e.mensaje);
    } on Object catch (e) {
      debugPrint('Traducir: $e');
      _cambiar(_Fase.error, error: 'No se pudo preparar la traducción.');
    }
  }

  Future<void> _estimar() async {
    _cambiar(_Fase.estimando);
    try {
      _estimacion = await _servicio.estimar(_rutaStorage!, revisar: _revisar);
      _cambiar(_Fase.lista);
    } on ErrorTraduccion catch (e) {
      _cambiar(_Fase.error, error: e.mensaje);
    }
  }

  Future<void> _traducir() async {
    _cambiar(_Fase.enviando);
    try {
      final pendiente = await _servicio.iniciar(
        _libro!,
        _rutaStorage!,
        revisar: _revisar,
      );
      _lanzada = true;
      ref.read(controlTraduccionesProvider.notifier).seguir(pendiente);
      if (mounted) context.pushReplacement(Rutas.traduccion(pendiente.jobId));
    } on ErrorTraduccion catch (e) {
      _cambiar(_Fase.error, error: e.mensaje);
    }
  }

  Future<void> _iniciarSesion() async {
    await context.push(Rutas.sincronizacion);
    if (mounted) await _empezar();
  }

  @override
  Widget build(BuildContext context) {
    final libro = _libro;
    return Scaffold(
      appBar: AppBar(title: const Text('Traducir al español')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (libro != null) ...[
              Text(
                libro.tituloVisible,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (libro.autorVisible != null) Text(libro.autorVisible!),
              const SizedBox(height: 4),
              Text(
                'Se guardará como «${libro.tituloVisible} (ES)»; el original '
                'no cambia.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
            ],
            ..._contenido(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _contenido(BuildContext context) => switch (_fase) {
    _Fase.preparando => const [_Espera('Preparando…')],
    _Fase.sinSesion => [
      const _Aviso(
        icono: Icons.account_circle_outlined,
        texto:
            'La traducción se hace en un servidor y necesita tu cuenta de '
            'Google: inicia sesión en «Cuenta y sincronización».',
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        icon: const Icon(Icons.login),
        label: const Text('Iniciar sesión'),
        onPressed: _iniciarSesion,
      ),
    ],
    _Fase.subiendo => [
      Text('Subiendo el libro… ${(_progresoSubida * 100).round()} %'),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: _progresoSubida),
    ],
    _Fase.estimando => const [_Espera('Calculando el costo…')],
    _Fase.enviando => const [_Espera('Enviando a traducir…')],
    _Fase.error => [
      _Aviso(icono: Icons.error_outline, texto: _error ?? '', error: true),
      const SizedBox(height: 16),
      FilledButton.icon(
        icon: const Icon(Icons.refresh),
        label: const Text('Reintentar'),
        onPressed: _empezar,
      ),
    ],
    _Fase.lista => _estimacionLista(context),
  };

  List<Widget> _estimacionLista(BuildContext context) {
    final estimacion = _estimacion!;
    final libro = _libro!;
    return [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.description_outlined),
        title: const Text('Tamaño'),
        subtitle: Text(
          '${formatearTamano(libro.tamano)} · '
          '${conMiles(estimacion.caracteres)} caracteres',
        ),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.translate),
        title: const Text('Motor'),
        subtitle: Text(
          estimacion.motor == 'google'
              ? '${nombreMotor(estimacion.motor)} (quedan '
                    '${conMiles(estimacion.tramoRestante)} caracteres gratis '
                    'este mes)'
              : '${nombreMotor(estimacion.motor)}: el tramo gratis de Google '
                    'de este mes no alcanza para este libro',
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(Icons.spellcheck),
        title: const Text('Revisar con Claude'),
        subtitle: const Text('Mejor calidad; cuesta unos centavos'),
        value: _revisar,
        // Con Claude como motor no hay revisión aparte.
        onChanged: estimacion.motor == 'haiku'
            ? null
            : (valor) {
                setState(() => _revisar = valor);
                unawaited(_estimar());
              },
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.payments_outlined),
        title: const Text('Costo estimado'),
        subtitle: Text(
          textoCosto(estimacion.costoUsd),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Tarda unos minutos. Puedes cerrar la app: la traducción sigue en el '
        'servidor y el libro se guardará cuando vuelvas a abrirla.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        icon: const Icon(Icons.translate),
        label: const Text('Traducir'),
        onPressed: _traducir,
      ),
      TextButton(onPressed: () => context.pop(), child: const Text('Cancelar')),
    ];
  }
}

class _Espera extends StatelessWidget {
  const _Espera(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      const SizedBox(width: 16),
      Expanded(child: Text(texto)),
    ],
  );
}

/// Recuadro con un icono y un mensaje (de error o informativo).
class _Aviso extends StatelessWidget {
  const _Aviso({required this.icono, required this.texto, this.error = false});

  final IconData icono;
  final String texto;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      color: error ? colores.errorContainer : colores.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icono,
              color: error
                  ? colores.onErrorContainer
                  : colores.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                texto,
                style: TextStyle(
                  color: error
                      ? colores.onErrorContainer
                      : colores.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
