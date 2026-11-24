import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/rutas.dart';
import '../data/importador_traduccion.dart';
import '../domain/traduccion.dart';
import 'control_traducciones.dart';

/// Progreso de una traducción por etapas, en tiempo real. Al terminar ofrece
/// abrir el libro traducido; si falla, explica por qué.
class TraduccionScreen extends ConsumerStatefulWidget {
  const TraduccionScreen({required this.jobId, super.key});

  final String jobId;

  @override
  ConsumerState<TraduccionScreen> createState() => _TraduccionScreenState();
}

class _TraduccionScreenState extends ConsumerState<TraduccionScreen> {
  /// La búsqueda entre las pendientes guardadas ya terminó.
  bool _buscada = false;

  ControlTraducciones get _control =>
      ref.read(controlTraduccionesProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Si se llega sin que se esté siguiendo (tras reiniciar la app), se
    // retoma desde las pendientes guardadas.
    unawaited(
      _control.reanudar().whenComplete(() {
        if (mounted) setState(() => _buscada = true);
      }),
    );
  }

  Future<void> _cancelar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('¿Cancelar la traducción?'),
        content: const Text(
          'Se detendrá en el servidor. Lo ya traducido se aprovecha si vuelves '
          'a enviar el mismo libro.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Seguir traduciendo'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: const Text('Cancelar traducción'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    final problema = await _control.cancelar(widget.jobId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(problema ?? 'Cancelando…')));
  }

  Future<void> _descartar() async {
    await _control.descartar(widget.jobId);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final seguimiento = ref.watch(
      controlTraduccionesProvider.select((todas) => todas[widget.jobId]),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Traducción')),
      body: SafeArea(
        child: seguimiento == null
            ? Center(
                child: _buscada
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Esta traducción ya no está en curso: si terminó, '
                          'el libro está en tu biblioteca.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : const CircularProgressIndicator(),
              )
            : _Progreso(
                seguimiento: seguimiento,
                alCancelar: _cancelar,
                alDescartar: _descartar,
                alReintentar: () => unawaited(_control.reanudar()),
              ),
      ),
    );
  }
}

class _Progreso extends StatelessWidget {
  const _Progreso({
    required this.seguimiento,
    required this.alCancelar,
    required this.alDescartar,
    required this.alReintentar,
  });

  final SeguimientoTraduccion seguimiento;
  final VoidCallback alCancelar;
  final VoidCallback alDescartar;
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) {
    final trabajo = seguimiento.trabajo;
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final problema = seguimiento.problema;
    final libroId = seguimiento.libroNuevoId;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '«${seguimiento.titulo}» al español',
          style: tema.textTheme.titleLarge,
        ),
        if (trabajo != null)
          Text(
            'Con ${nombreMotor(trabajo.motor)}'
            '${trabajo.revision ? ' y revisión de Claude' : ''}',
          ),
        const SizedBox(height: 16),
        if (problema != null) ...[
          _Recuadro(
            icono: Icons.cloud_off_outlined,
            color: colores.errorContainer,
            colorTexto: colores.onErrorContainer,
            texto: problema,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              onPressed: alReintentar,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (trabajo == null && problema == null)
          const Center(child: CircularProgressIndicator())
        else if (trabajo != null) ...[
          for (final etapa in trabajo.recorrido) _FilaEtapa(etapa, trabajo),
          const SizedBox(height: 16),
          if (trabajo.etapa == EtapaTraduccion.fallido) ...[
            _Recuadro(
              icono: Icons.error_outline,
              color: colores.errorContainer,
              colorTexto: colores.onErrorContainer,
              texto: trabajo.mensajeError ?? 'No se pudo traducir el libro.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: alDescartar,
              child: const Text('Entendido'),
            ),
          ] else if (trabajo.etapa == EtapaTraduccion.listo) ...[
            if (trabajo.sinRevision)
              _Recuadro(
                icono: Icons.warning_amber_rounded,
                color: colores.tertiaryContainer,
                colorTexto: colores.onTertiaryContainer,
                texto:
                    'Se entregó sin la revisión de Claude: la cuenta del '
                    'traductor no tenía saldo. Es la traducción de Google tal '
                    'cual.',
              ),
            for (final aviso in trabajo.otrosAvisos)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _Recuadro(
                  icono: Icons.info_outline,
                  color: colores.secondaryContainer,
                  colorTexto: colores.onSecondaryContainer,
                  texto: aviso,
                ),
              ),
            const SizedBox(height: 16),
            if (libroId == null)
              const Row(
                children: [
                  SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Descargando y guardando en tu biblioteca…'),
                  ),
                ],
              )
            else ...[
              Text(
                'Guardado como «${ImportadorTraduccion.tituloTraducido(seguimiento.titulo)}» '
                'en ${ImportadorTraduccion.carpeta}.',
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.menu_book),
                label: const Text('Abrir el libro traducido'),
                onPressed: () => context.pushReplacement(Rutas.lector(libroId)),
              ),
              TextButton(
                onPressed: () => context.pushReplacement(Rutas.libro(libroId)),
                child: const Text('Ver la ficha'),
              ),
            ],
          ] else ...[
            Text(
              'Puedes salir o cerrar la app: la traducción sigue en el servidor '
              'y el libro se guardará cuando vuelvas.',
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Seguir en segundo plano'),
            ),
            TextButton(
              onPressed: trabajo.cancelacionPedida ? null : alCancelar,
              child: Text(
                trabajo.cancelacionPedida
                    ? 'Cancelando…'
                    : 'Cancelar traducción',
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Una etapa del recorrido: hecha, en curso (con su paso y su barra) o
/// pendiente.
class _FilaEtapa extends StatelessWidget {
  const _FilaEtapa(this.etapa, this.trabajo);

  final EtapaTraduccion etapa;
  final TrabajoTraduccion trabajo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final actual = trabajo.etapa;
    final fallida = actual == EtapaTraduccion.fallido;
    final hecha =
        actual == EtapaTraduccion.listo ||
        (!fallida && etapa.index < actual.index);
    final enCurso = !fallida && etapa == actual && !actual.terminal;

    final Widget icono;
    if (hecha) {
      icono = Icon(Icons.check_circle, color: colores.primary);
    } else if (enCurso) {
      icono = const SizedBox.square(
        dimension: 24,
        child: Padding(
          padding: EdgeInsets.all(2),
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    } else {
      icono = Icon(Icons.radio_button_unchecked, color: colores.outline);
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: icono,
      title: Text(
        etapa.etiqueta,
        style: TextStyle(
          fontWeight: enCurso ? FontWeight.w600 : null,
          color: hecha || enCurso ? null : colores.outline,
        ),
      ),
      subtitle: enCurso
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (trabajo.paso.isNotEmpty) Text(trabajo.paso),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: trabajo.progreso / 100),
                const SizedBox(height: 2),
                Text('${trabajo.progreso} %'),
              ],
            )
          : null,
    );
  }
}

class _Recuadro extends StatelessWidget {
  const _Recuadro({
    required this.icono,
    required this.color,
    required this.colorTexto,
    required this.texto,
  });

  final IconData icono;
  final Color color;
  final Color colorTexto;
  final String texto;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: colorTexto),
          const SizedBox(width: 12),
          Expanded(
            child: Text(texto, style: TextStyle(color: colorTexto)),
          ),
        ],
      ),
    ),
  );
}
