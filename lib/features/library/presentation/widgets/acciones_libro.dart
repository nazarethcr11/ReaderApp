import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/utils/formato.dart';
import '../../../../core/widgets/dialogos_seguimiento.dart';
import '../../../seguimiento/domain/servicio_estado_lectura.dart';
import '../../data/biblioteca_repository.dart';
import '../../domain/colecciones_sistema.dart';
import '../filtro_biblioteca.dart';

/// Hoja inferior con las acciones de un libro (pulsación larga).
Future<void> mostrarAccionesLibro(
  BuildContext context,
  WidgetRef ref,
  Libro libro,
) async {
  final repositorio = ref.read(bibliotecaRepositoryProvider);
  final mensajes = ScaffoldMessenger.of(context);

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (hoja) {
      // Cierra la hoja y ejecuta la acción sobre la pantalla de origen.
      void alElegir(void Function() accion) {
        Navigator.of(hoja).pop();
        accion();
      }

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  libro.tituloVisible,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(libro.autorVisible ?? autorDesconocido),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(libro.favorito ? Icons.star : Icons.star_border),
                title: Text(
                  libro.favorito
                      ? 'Quitar de favoritos'
                      : 'Marcar como favorito',
                ),
                onTap: () => alElegir(
                  () => repositorio.cambiarFavorito(libro.id, !libro.favorito),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Marcar como…'),
                subtitle: Text(etiquetaEstado(libro.estado)),
                onTap: () => alElegir(() => _elegirEstado(context, ref, libro)),
              ),
              ListTile(
                leading: const Icon(Icons.collections_bookmark_outlined),
                title: const Text('Mover a colección'),
                onTap: () => alElegir(
                  () => showDialog<void>(
                    context: context,
                    builder: (_) => _DialogoColecciones(libro: libro),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Información del archivo'),
                onTap: () =>
                    alElegir(() => _mostrarInfo(context, repositorio, libro)),
              ),
              ListTile(
                leading: const Icon(Icons.visibility_off_outlined),
                title: const Text('Quitar de la biblioteca'),
                subtitle: const Text('El archivo se conserva'),
                onTap: () => alElegir(() async {
                  await repositorio.cambiarQuitado(libro.id, true);
                  mensajes
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('«${libro.tituloVisible}» quitado'),
                        action: SnackBarAction(
                          label: 'Deshacer',
                          onPressed: () =>
                              repositorio.cambiarQuitado(libro.id, false),
                        ),
                      ),
                    );
                }),
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever_outlined),
                title: const Text('Borrar del dispositivo'),
                textColor: Theme.of(hoja).colorScheme.error,
                iconColor: Theme.of(hoja).colorScheme.error,
                onTap: () => alElegir(
                  () => _borrarDelDispositivo(
                    context,
                    repositorio,
                    mensajes,
                    libro,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _elegirEstado(
  BuildContext context,
  WidgetRef ref,
  Libro libro,
) async {
  final servicio = ref.read(servicioEstadoLecturaProvider);
  // `null` es "Sin estado"; el registro distingue "nada elegido".
  final elegido = await showDialog<({EstadoLectura? estado})>(
    context: context,
    builder: (dialogo) => SimpleDialog(
      title: const Text('Marcar como…'),
      children: [
        for (final estado in <EstadoLectura?>[...EstadoLectura.values, null])
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogo).pop((estado: estado)),
            child: Row(
              children: [
                Icon(
                  estado == libro.estado
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                const SizedBox(width: 16),
                Text(etiquetaEstado(estado)),
              ],
            ),
          ),
      ],
    ),
  );
  if (elegido == null) return;
  final nuevo = elegido.estado;

  var resultado = await servicio.cambiarEstado(libro.id, nuevo);
  if (resultado == ResultadoCambioEstado.requiereDecision) {
    if (!context.mounted) return;
    final cerrar = await preguntarCerrarPeriodo(context, etiquetaEstado(nuevo));
    if (cerrar == null) return;
    resultado = await servicio.cambiarEstado(
      libro.id,
      nuevo,
      decision: cerrar ? DecisionPeriodo.cerrarHoy : DecisionPeriodo.descartar,
    );
  }
  if (resultado == ResultadoCambioEstado.pedirPuntaje && context.mounted) {
    final puntaje = await pedirPuntaje(
      context,
      titulo: libro.tituloVisible,
      inicial: libro.puntaje,
    );
    if (puntaje != null) await servicio.guardarPuntaje(libro.id, puntaje);
  }
}

Future<void> _mostrarInfo(
  BuildContext context,
  BibliotecaRepository repositorio,
  Libro libro,
) async {
  final copias = await repositorio.copiasDe(libro);
  if (!context.mounted) return;
  final modificado = DateTime.fromMillisecondsSinceEpoch(libro.modificadoMs);

  await showDialog<void>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('Información del archivo'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Dato('Título', libro.tituloVisible),
            _Dato('Autor', libro.autorVisible ?? autorDesconocido),
            _Dato('Formato', libro.formato.etiqueta),
            _Dato('Tamaño', formatearTamano(libro.tamano)),
            _Dato('Archivo', libro.nombreArchivo),
            _Dato('Carpeta', libro.carpeta),
            _Dato('Modificado', formatearFecha(modificado)),
            _Dato('Añadido', formatearFecha(libro.anadidoEn)),
            _Dato('Estado', etiquetaEstado(libro.estado)),
            if (libro.puntaje case final puntaje?)
              _Dato(
                'Puntaje',
                puntaje
                    .toStringAsFixed(2)
                    .replaceFirst(RegExp(r'\.?0+$'), '')
                    .replaceAll('.', ','),
              ),
            if (copias.isNotEmpty)
              _Dato(
                'Duplicados (${copias.length})',
                copias.map((c) => c.ruta).join('\n'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogo).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: tema.textTheme.labelMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          SelectableText(valor, style: tema.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

Future<void> _borrarDelDispositivo(
  BuildContext context,
  BibliotecaRepository repositorio,
  ScaffoldMessengerState mensajes,
  Libro libro,
) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('¿Borrar del dispositivo?'),
      content: Text(
        'Se borrará el archivo «${libro.nombreArchivo}» del almacenamiento. '
        'Esta acción no se puede deshacer.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogo).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogo).colorScheme.error,
            foregroundColor: Theme.of(dialogo).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogo).pop(true),
          child: const Text('Borrar'),
        ),
      ],
    ),
  );
  if (confirmado != true) return;

  try {
    await repositorio.borrarDelDispositivo(libro);
    mensajes.showSnackBar(
      SnackBar(content: Text('«${libro.nombreArchivo}» borrado')),
    );
  } on FileSystemException catch (e) {
    mensajes.showSnackBar(
      SnackBar(
        content: Text('No se pudo borrar el archivo: ${e.osError?.message}'),
      ),
    );
  }
}

/// Marca en qué colecciones está el libro y permite crear una nueva.
class _DialogoColecciones extends ConsumerStatefulWidget {
  const _DialogoColecciones({required this.libro});

  final Libro libro;

  @override
  ConsumerState<_DialogoColecciones> createState() =>
      _DialogoColeccionesState();
}

class _DialogoColeccionesState extends ConsumerState<_DialogoColecciones> {
  final _nombreNueva = TextEditingController();

  /// Colecciones que contienen el libro. Null mientras se carga.
  Set<int>? _marcadas;

  /// Por qué no se pudo crear la colección escrita.
  String? _error;

  BibliotecaRepository get _repositorio =>
      ref.read(bibliotecaRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _repositorio.coleccionesDeLibro(widget.libro.id).then((marcadas) {
      if (mounted) setState(() => _marcadas = marcadas);
    });
  }

  @override
  void dispose() {
    _nombreNueva.dispose();
    super.dispose();
  }

  Future<void> _alternar(int coleccionId, bool dentro) async {
    await _repositorio.ponerEnColeccion(widget.libro.id, coleccionId, dentro);
    if (!mounted) return;
    setState(() {
      dentro ? _marcadas?.add(coleccionId) : _marcadas?.remove(coleccionId);
    });
  }

  /// Si ya existe una con ese nombre (sin contar mayúsculas), la marca.
  Future<void> _crear() async {
    final nombre = _nombreNueva.text.trim();
    if (nombre.isEmpty) return;
    try {
      final coleccion = await _repositorio.crearColeccion(nombre);
      _nombreNueva.clear();
      setState(() => _error = null);
      await _alternar(coleccion.id, true);
    } on NombreColeccionReservado catch (error) {
      setState(() => _error = error.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colecciones = ref.watch(coleccionesProvider).value ?? const [];
    final marcadas = _marcadas;

    return AlertDialog(
      title: const Text('Mover a colección'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (marcadas == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )
            else if (colecciones.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Todavía no hay colecciones. Crea la primera:'),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in colecciones)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(c.coleccion.nombre),
                        value: marcadas.contains(c.coleccion.id),
                        onChanged: (valor) =>
                            _alternar(c.coleccion.id, valor ?? false),
                      ),
                  ],
                ),
              ),
            TextField(
              controller: _nombreNueva,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nueva colección',
                errorText: _error,
                errorMaxLines: 3,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Crear colección',
                  onPressed: _crear,
                ),
              ),
              onSubmitted: (_) => _crear(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Listo'),
        ),
      ],
    );
  }
}
