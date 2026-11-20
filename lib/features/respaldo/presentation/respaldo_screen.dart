import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formato.dart';
import '../data/respaldo_repository.dart';
import '../data/servicio_respaldo.dart';
import '../domain/respaldo.dart';

/// Ajustes → Copia de seguridad: exportar los datos del usuario a un
/// archivo e importarlos (en este u otro dispositivo).
class RespaldoScreen extends ConsumerStatefulWidget {
  const RespaldoScreen({super.key});

  @override
  ConsumerState<RespaldoScreen> createState() => _RespaldoScreenState();
}

class _RespaldoScreenState extends ConsumerState<RespaldoScreen> {
  /// Texto de la operación en curso; null si no hay ninguna.
  String? _ocupado;

  Future<void> _exportar() async {
    final mensajes = ScaffoldMessenger.of(context);
    setState(() => _ocupado = 'Preparando la copia…');
    try {
      final libros = await ref.read(servicioRespaldoProvider).exportar();
      if (libros != null) {
        mensajes.showSnackBar(
          SnackBar(
            content: Text(
              libros == 1
                  ? 'Copia guardada con los datos de 1 libro.'
                  : 'Copia guardada con los datos de $libros libros.',
            ),
          ),
        );
      }
    } on PlatformException {
      mensajes.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la copia.')),
      );
    } finally {
      if (mounted) setState(() => _ocupado = null);
    }
  }

  Future<void> _importar() async {
    final mensajes = ScaffoldMessenger.of(context);
    final servicio = ref.read(servicioRespaldoProvider);
    final repositorio = ref.read(respaldoRepositoryProvider);
    setState(() => _ocupado = 'Leyendo la copia…');
    try {
      final respaldo = await servicio.leerArchivo();
      if (respaldo == null || !mounted) return;
      final vista = await repositorio.vistaPrevia(respaldo);
      if (!mounted) return;
      final conAjustes = await showDialog<bool>(
        context: context,
        builder: (_) => _DialogoImportar(respaldo: respaldo, vista: vista),
      );
      if (conAjustes == null || !mounted) return;
      setState(() => _ocupado = 'Importando…');
      final resumen = await repositorio.importar(
        respaldo,
        conAjustes: conAjustes,
      );
      mensajes.showSnackBar(
        SnackBar(content: Text(_textoResumen(resumen, conAjustes))),
      );
    } on RespaldoInvalido catch (e) {
      mensajes.showSnackBar(SnackBar(content: Text(e.mensaje)));
    } on PlatformException {
      mensajes.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el archivo.')),
      );
    } finally {
      if (mounted) setState(() => _ocupado = null);
    }
  }

  static String _textoResumen(ResumenImportacion resumen, bool conAjustes) {
    final partes = [
      resumen.actualizados == 1
          ? '1 libro actualizado'
          : '${resumen.actualizados} libros actualizados',
      if (resumen.pendientes > 0)
        resumen.pendientes == 1
            ? '1 esperará a que aparezca su archivo'
            : '${resumen.pendientes} esperarán a que aparezca su archivo',
    ];
    final texto = 'Copia importada: ${partes.join('; ')}.';
    return conAjustes
        ? '$texto Algunos ajustes se aplicarán al volver a abrir la app.'
        : texto;
  }

  Future<void> _descartarPendientes(int cuantos) async {
    final repositorio = ref.read(respaldoRepositoryProvider);
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('¿Descartar los datos pendientes?'),
        content: Text(
          'Se olvidarán los datos de $cuantos '
          '${cuantos == 1 ? 'libro' : 'libros'} que no están en este '
          'dispositivo. No se puede deshacer, pero puedes volver a importar '
          'la copia.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (confirmado ?? false) await repositorio.descartarPendientes();
  }

  @override
  Widget build(BuildContext context) {
    final pendientes = ref.watch(pendientesRespaldoProvider).value ?? 0;
    final ocupado = _ocupado;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Copia de seguridad')),
      body: ListView(
        children: [
          if (ocupado != null) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Guarda en un archivo tus estados de lectura, progreso, '
              'puntajes, períodos, marcadores y notas, colecciones, '
              'categorías, metas y portadas propias. Los libros no se '
              'incluyen.\n\n'
              'Al importar se combinan con lo que ya hay: de cada dato se '
              'queda el cambio más reciente.',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.save_alt),
            title: const Text('Exportar copia'),
            subtitle: Text(ocupado ?? 'Elige dónde guardar el archivo'),
            enabled: ocupado == null,
            onTap: _exportar,
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Importar copia'),
            subtitle: const Text('Desde un archivo .json de MiLector'),
            enabled: ocupado == null,
            onTap: _importar,
          ),
          if (pendientes > 0)
            ListTile(
              leading: const Icon(Icons.hourglass_empty),
              title: Text(
                pendientes == 1
                    ? '1 libro espera a que aparezca su archivo'
                    : '$pendientes libros esperan a que aparezca su archivo',
              ),
              subtitle: const Text(
                'Sus datos se aplicarán cuando el escaneo lo encuentre. '
                'Toca para descartarlos.',
              ),
              enabled: ocupado == null,
              onTap: () => _descartarPendientes(pendientes),
            ),
        ],
      ),
    );
  }
}

/// Resumen de la copia antes de importarla. Devuelve si se restauran los
/// ajustes, o null si se cancela.
class _DialogoImportar extends StatefulWidget {
  const _DialogoImportar({required this.respaldo, required this.vista});

  final Respaldo respaldo;
  final VistaPreviaRespaldo vista;

  @override
  State<_DialogoImportar> createState() => _DialogoImportarState();
}

class _DialogoImportarState extends State<_DialogoImportar> {
  bool _conAjustes = false;

  @override
  Widget build(BuildContext context) {
    final vista = widget.vista;
    final fecha = formatearFecha(
      DateTime.fromMillisecondsSinceEpoch(widget.respaldo.creadoMs),
    );
    return AlertDialog(
      title: const Text('¿Importar la copia?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Copia del $fecha con datos de ${vista.libros} '
            '${vista.libros == 1 ? 'libro' : 'libros'}.',
          ),
          const SizedBox(height: 8),
          Text('En este dispositivo: ${vista.enDispositivo}.'),
          if (vista.pendientes > 0)
            Text(
              'No encontrados: ${vista.pendientes}. Sus datos se aplicarán '
              'cuando aparezca el archivo.',
            ),
          if (vista.conAjustes > 0)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _conAjustes,
              onChanged: (valor) => setState(() => _conAjustes = valor!),
              title: const Text('Restaurar también los ajustes'),
              subtitle: const Text('Tema, biblioteca, escaneo y lectura'),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_conAjustes),
          child: const Text('Importar'),
        ),
      ],
    );
  }
}
