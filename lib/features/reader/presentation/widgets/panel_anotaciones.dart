import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/storage/plataforma_android.dart';
import '../../../../core/utils/formato.dart';
import '../../data/anotaciones_repository.dart';
import '../../domain/reader_engine.dart';

/// Colores ARGB disponibles para subrayar. El primero es el de por defecto.
const coloresSubrayado = [0xFFFFEB3B, 0xFFA5D6A7, 0xFF90CAF9, 0xFFF48FB1];

/// Panel lateral del lector con dos pestañas: el índice del libro y sus
/// marcadores, subrayados y notas.
class PanelLateral extends StatelessWidget {
  const PanelLateral({super.key, required this.motor, required this.libro});

  final ReaderEngine motor;
  final Libro libro;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Índice'),
                Tab(text: 'Notas'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _Indice(motor: motor),
                  _Anotaciones(motor: motor, libro: libro),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Indice extends StatefulWidget {
  const _Indice({required this.motor});

  final ReaderEngine motor;

  @override
  State<_Indice> createState() => _IndiceState();
}

class _IndiceState extends State<_Indice> {
  late final Future<List<EntradaIndice>> _indice = widget.motor.toc();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EntradaIndice>>(
      future: _indice,
      builder: (context, datos) {
        if (datos.hasError) {
          return const _Mensaje('No se pudo leer el índice.');
        }
        final entradas = datos.data;
        if (entradas == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (entradas.isEmpty) {
          return const _Mensaje('Este documento no tiene índice.');
        }
        return ListView.builder(
          itemCount: entradas.length,
          itemBuilder: (context, i) {
            final entrada = entradas[i];
            final destino = entrada.localizador;
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.only(
                left: 16.0 + 16 * entrada.nivel,
                right: 16,
              ),
              title: Text(
                entrada.titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              enabled: destino != null,
              onTap: destino == null
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      widget.motor.goTo(destino);
                    },
            );
          },
        );
      },
    );
  }
}

class _Anotaciones extends ConsumerWidget {
  const _Anotaciones({required this.motor, required this.libro});

  final ReaderEngine motor;
  final Libro libro;

  /// Guarda las anotaciones en `Documents/MiLector` del almacenamiento
  /// interno y avisa de dónde han quedado.
  Future<void> _exportar(
    BuildContext context,
    WidgetRef ref,
    List<Anotacion> anotaciones, {
    required bool markdown,
  }) async {
    final mensajes = ScaffoldMessenger.of(context);
    final texto = exportarAnotaciones(
      titulo: libro.tituloVisible,
      autor: libro.autorVisible,
      anotaciones: anotaciones,
      markdown: markdown,
    );
    try {
      final info = await ref.read(plataformaProvider).infoAlmacenamiento();
      final carpeta = Directory('${info.raices.first}/Documents/MiLector');
      await carpeta.create(recursive: true);
      // Sin caracteres que Android no admite en nombres de archivo.
      final nombre = libro.tituloVisible.replaceAll(
        RegExp(r'[\\/:*?"<>|]'),
        '_',
      );
      final archivo = File(
        '${carpeta.path}/$nombre - notas.${markdown ? 'md' : 'txt'}',
      );
      await archivo.writeAsString(texto);
      mensajes.showSnackBar(
        SnackBar(content: Text('Exportado a ${archivo.path}')),
      );
    } on FileSystemException catch (e) {
      mensajes.showSnackBar(
        SnackBar(
          content: Text('No se pudo exportar: ${e.osError?.message ?? e}'),
        ),
      );
    } on StateError {
      mensajes.showSnackBar(
        const SnackBar(content: Text('No hay almacenamiento disponible.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anotaciones = ref.watch(anotacionesProvider(libro.id)).value;
    if (anotaciones == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (anotaciones.isEmpty) {
      return const _Mensaje(
        'Aún no hay marcadores ni notas.\n\n'
        'Añade un marcador con el botón de la barra inferior, o mantén '
        'pulsada una palabra para subrayar.',
      );
    }
    final repositorio = ref.read(anotacionesRepositoryProvider);

    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: PopupMenuButton<bool>(
            tooltip: 'Exportar',
            onSelected: (markdown) =>
                _exportar(context, ref, anotaciones, markdown: markdown),
            itemBuilder: (_) => const [
              PopupMenuItem(value: true, child: Text('Exportar a Markdown')),
              PopupMenuItem(value: false, child: Text('Exportar a TXT')),
            ],
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.ios_share, size: 18),
                  SizedBox(width: 8),
                  Text('Exportar'),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: anotaciones.length,
            itemBuilder: (context, i) {
              final a = anotaciones[i];
              final esMarcador = a.tipo == TipoAnotacion.marcador;
              final nota = a.nota;
              return ListTile(
                leading: esMarcador
                    ? const Icon(Icons.bookmark_outline)
                    : Icon(
                        Icons.circle,
                        color: Color(a.color ?? coloresSubrayado.first),
                      ),
                title: Text(
                  a.texto ?? (esMarcador ? 'Marcador' : ''),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  nota == null
                      ? formatearFecha(a.creadaEn)
                      : '$nota\n${formatearFecha(a.creadaEn)}',
                ),
                isThreeLine: nota != null,
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar o eliminar',
                  onPressed: () => editarAnotacion(context, repositorio, a),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  motor.goTo(a.localizador);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(16), child: Text(texto));
  }
}

/// Diálogo para cambiar la nota y el color de una anotación, o eliminarla.
Future<void> editarAnotacion(
  BuildContext context,
  AnotacionesRepository repositorio,
  Anotacion anotacion,
) {
  return showDialog<void>(
    context: context,
    builder: (_) =>
        _DialogoAnotacion(repositorio: repositorio, anotacion: anotacion),
  );
}

class _DialogoAnotacion extends StatefulWidget {
  const _DialogoAnotacion({required this.repositorio, required this.anotacion});

  final AnotacionesRepository repositorio;
  final Anotacion anotacion;

  @override
  State<_DialogoAnotacion> createState() => _DialogoAnotacionState();
}

class _DialogoAnotacionState extends State<_DialogoAnotacion> {
  late final _nota = TextEditingController(text: widget.anotacion.nota);
  late int? _color = widget.anotacion.color;

  bool get _esSubrayado => widget.anotacion.tipo == TipoAnotacion.subrayado;

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final navegador = Navigator.of(context);
    await widget.repositorio.actualizar(
      widget.anotacion.id,
      nota: _nota.text,
      color: _color,
    );
    navegador.pop();
  }

  Future<void> _eliminar() async {
    final navegador = Navigator.of(context);
    await widget.repositorio.eliminar(widget.anotacion.id);
    navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = widget.anotacion.texto;
    return AlertDialog(
      title: Text(_esSubrayado ? 'Subrayado' : 'Marcador'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (texto != null)
              Text(
                texto,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colores.onSurfaceVariant),
              ),
            if (_esSubrayado)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    for (final color in coloresSubrayado)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => setState(() => _color = color),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Color(color),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    (_color ?? coloresSubrayado.first) == color
                                    ? colores.primary
                                    : colores.outlineVariant,
                                width:
                                    (_color ?? coloresSubrayado.first) == color
                                    ? 3
                                    : 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            TextField(
              controller: _nota,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nota',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _eliminar,
          child: Text('Eliminar', style: TextStyle(color: colores.error)),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
