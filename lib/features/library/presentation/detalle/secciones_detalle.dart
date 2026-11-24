// Secciones de la ficha del libro (DetalleLibroScreen): historial de
// lectura, categorías, información del archivo y acciones.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/formats/formato_libro.dart';
import '../../../../core/router/rutas.dart';
import '../../../../core/storage/plataforma_android.dart';
import '../../../../core/utils/formato.dart';
import '../../../seguimiento/data/periodos_repository.dart';
import '../../../seguimiento/domain/reglas_seguimiento.dart';
import '../../data/biblioteca_repository.dart';
import '../../data/categorias_repository.dart';
import '../widgets/acciones_libro.dart';

/// Muestra [texto] con un botón "Deshacer" que ejecuta [deshacer].
void avisarConDeshacer(
  ScaffoldMessengerState mensajes,
  String texto,
  Future<void> Function() deshacer,
) {
  mensajes
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(texto),
        action: SnackBarAction(label: 'Deshacer', onPressed: deshacer),
        // Con acción, Material lo dejaría abierto hasta tocarlo; aquí se
        // cierra solo, como cualquier aviso.
        persist: false,
      ),
    );
}

void _avisar(ScaffoldMessengerState mensajes, String texto) {
  mensajes
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));
}

class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key, this.accion});

  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.titleSmall?.copyWith(
                color: tema.colorScheme.primary,
              ),
            ),
          ),
          ?accion,
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- Historial

/// Días naturales que abarca un período (los dos extremos cuentan).
int diasDePeriodo(DateTime inicio, DateTime fin) {
  final desde = DateTime.utc(inicio.year, inicio.month, inicio.day);
  final hasta = DateTime.utc(fin.year, fin.month, fin.day);
  return hasta.difference(desde).inDays + 1;
}

class SeccionHistorial extends ConsumerWidget {
  const SeccionHistorial({super.key, required this.libro});

  final Libro libro;

  Future<void> _guardar(
    BuildContext context,
    WidgetRef ref, {
    PeriodoLectura? periodo,
  }) async {
    final repositorio = ref.read(periodosRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    final otros = ref.read(periodosProvider(libro.id)).value ?? const [];
    final datos = await showDialog<_DatosPeriodo>(
      context: context,
      builder: (_) => _DialogoPeriodo(
        periodo: periodo,
        // Por defecto, relectura si ya hay alguna lectura registrada.
        relecturaPorDefecto: otros.isNotEmpty,
      ),
    );
    if (datos == null) return;
    try {
      final PeriodoGuardado guardado;
      final Future<void> Function() deshacer;
      if (periodo == null) {
        guardado = await repositorio.crear(
          libroId: libro.id,
          inicio: datos.inicio,
          fin: datos.fin,
          esRelectura: datos.esRelectura,
          nota: datos.nota,
        );
        deshacer = () => repositorio.eliminar(guardado.id);
      } else {
        guardado = await repositorio.editar(
          periodo.id,
          inicio: datos.inicio,
          fin: datos.fin,
          esRelectura: datos.esRelectura,
          nota: datos.nota,
        );
        deshacer = () => repositorio.reponer(periodo);
      }
      final texto = periodo == null ? 'Lectura añadida' : 'Lectura guardada';
      avisarConDeshacer(
        mensajes,
        guardado.solapados.isEmpty
            ? texto
            : '$texto. Ojo: se solapa con otra lectura.',
        deshacer,
      );
    } on PeriodoInvalido catch (error) {
      _avisar(mensajes, error.mensaje);
    }
  }

  Future<void> _borrar(
    BuildContext context,
    WidgetRef ref,
    PeriodoLectura periodo,
  ) async {
    final repositorio = ref.read(periodosRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    await repositorio.eliminar(periodo.id);
    avisarConDeshacer(
      mensajes,
      'Lectura borrada',
      () => repositorio.reponer(periodo),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final periodos = ref.watch(periodosProvider(libro.id)).value ?? const [];
    final veces = periodos.where((p) => p.fin != null).length;
    final hoy = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TituloSeccion('Historial de lectura'),
        Text(switch (veces) {
          0 => 'Aún no lo has terminado',
          1 => 'Leído 1 vez',
          _ => 'Leído $veces veces',
        }, style: tema.textTheme.bodyLarge),
        for (final periodo in periodos)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${formatearDia(periodo.inicio)} – '
              '${periodo.fin == null ? 'hoy' : formatearDia(periodo.fin!)}',
            ),
            subtitle: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(switch (diasDePeriodo(
                  periodo.inicio,
                  periodo.fin ?? hoy,
                )) {
                  1 => '1 día',
                  final dias => '$dias días',
                }),
                if (periodo.fin == null) const _Etiqueta('En curso'),
                if (periodo.esRelectura) const _Etiqueta('Relectura'),
                if (periodo.nota case final nota?) Text('· $nota'),
              ],
            ),
            trailing: PopupMenuButton<String>(
              tooltip: 'Opciones de la lectura',
              onSelected: (opcion) => opcion == 'editar'
                  ? _guardar(context, ref, periodo: periodo)
                  : _borrar(context, ref, periodo),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'editar', child: Text('Editar')),
                PopupMenuItem(value: 'borrar', child: Text('Borrar')),
              ],
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Añadir lectura'),
          onPressed: () => _guardar(context, ref),
        ),
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          texto,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: colores.onSecondaryContainer),
        ),
      ),
    );
  }
}

typedef _DatosPeriodo = ({
  DateTime inicio,
  DateTime? fin,
  bool esRelectura,
  String? nota,
});

class _DialogoPeriodo extends StatefulWidget {
  const _DialogoPeriodo({this.periodo, required this.relecturaPorDefecto});

  /// Null: lectura nueva.
  final PeriodoLectura? periodo;
  final bool relecturaPorDefecto;

  @override
  State<_DialogoPeriodo> createState() => _DialogoPeriodoState();
}

class _DialogoPeriodoState extends State<_DialogoPeriodo> {
  late DateTime _inicio;
  DateTime? _fin;
  late bool _relectura;
  late final _nota = TextEditingController(text: widget.periodo?.nota);

  @override
  void initState() {
    super.initState();
    final periodo = widget.periodo;
    final hoy = DateTime.now();
    _inicio = periodo?.inicio ?? DateTime(hoy.year, hoy.month, hoy.day);
    // Una lectura nueva suele ser pasada: ya terminada.
    _fin = periodo == null
        ? DateTime(hoy.year, hoy.month, hoy.day, 23, 59)
        : periodo.fin;
    _relectura = periodo?.esRelectura ?? widget.relecturaPorDefecto;
  }

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  static bool _mismoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<DateTime?> _elegirDia(DateTime actual, {DateTime? desde}) {
    final hoy = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: actual,
      firstDate: desde ?? DateTime(1950),
      lastDate: DateTime(hoy.year, hoy.month, hoy.day),
    );
  }

  Future<void> _elegirInicio() async {
    final dia = await _elegirDia(_inicio);
    if (dia == null) return;
    // Si no cambia el día se conserva la hora original.
    setState(() => _inicio = _mismoDia(dia, _inicio) ? _inicio : dia);
  }

  Future<void> _elegirFin() async {
    final actual = _fin ?? DateTime.now();
    final dia = await _elegirDia(
      actual.isBefore(_inicio) ? _inicio : actual,
      desde: DateTime(_inicio.year, _inicio.month, _inicio.day),
    );
    if (dia == null) return;
    setState(() {
      _fin = _fin != null && _mismoDia(dia, _fin!)
          ? _fin
          : DateTime(dia.year, dia.month, dia.day, 23, 59);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fin = _fin;
    final error = validarPeriodo(_inicio, fin);
    return AlertDialog(
      title: Text(widget.periodo == null ? 'Añadir lectura' : 'Editar lectura'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Inicio'),
              subtitle: Text(formatearDia(_inicio)),
              onTap: _elegirInicio,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Terminada'),
              value: fin != null,
              onChanged: (terminada) => setState(() {
                final hoy = DateTime.now();
                _fin = terminada
                    ? DateTime(hoy.year, hoy.month, hoy.day, 23, 59)
                    : null;
              }),
            ),
            if (fin != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_available),
                title: const Text('Fin'),
                subtitle: Text(formatearDia(fin)),
                onTap: _elegirFin,
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Relectura'),
              value: _relectura,
              onChanged: (valor) => setState(() => _relectura = valor ?? false),
            ),
            TextField(
              controller: _nota,
              decoration: const InputDecoration(labelText: 'Nota (opcional)'),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: error != null
              ? null
              : () => Navigator.of(context).pop((
                  inicio: _inicio,
                  fin: _fin,
                  esRelectura: _relectura,
                  nota: _nota.text,
                )),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ Categorías

class SeccionCategorias extends ConsumerWidget {
  const SeccionCategorias({super.key, required this.libro});

  final Libro libro;

  Future<void> _anadir(BuildContext context, WidgetRef ref) async {
    final repositorio = ref.read(categoriasRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    final asignadas = {
      for (final c
          in ref.read(categoriasDeLibroProvider(libro.id)).value ?? const [])
        c.id,
    };
    final todas = ref.read(categoriasProvider).value ?? const [];
    final nombre = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoCategoria(
        sugerencias: [
          for (final c in todas)
            if (!asignadas.contains(c.id)) c.nombre,
        ],
      ),
    );
    if (nombre == null || nombre.trim().isEmpty) return;
    final id = await repositorio.obtenerOCrear(nombre);
    if (asignadas.contains(id)) return;
    await repositorio.asignar(libro.id, id, true);
    avisarConDeshacer(
      mensajes,
      'Añadido a «${nombre.trim()}»',
      () => repositorio.asignar(libro.id, id, false),
    );
  }

  Future<void> _quitar(
    BuildContext context,
    WidgetRef ref,
    Categoria categoria,
  ) async {
    final repositorio = ref.read(categoriasRepositoryProvider);
    final mensajes = ScaffoldMessenger.of(context);
    await repositorio.asignar(libro.id, categoria.id, false);
    avisarConDeshacer(
      mensajes,
      'Quitado de «${categoria.nombre}»',
      () => repositorio.asignar(libro.id, categoria.id, true),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias =
        ref.watch(categoriasDeLibroProvider(libro.id)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TituloSeccion('Géneros y categorías'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final categoria in categorias)
              InputChip(
                label: Text(categoria.nombre),
                deleteButtonTooltipMessage: 'Quitar «${categoria.nombre}»',
                onDeleted: () => _quitar(context, ref, categoria),
              ),
            ActionChip(
              avatar: const Icon(Icons.add),
              label: const Text('Añadir'),
              onPressed: () => _anadir(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}

class _DialogoCategoria extends StatefulWidget {
  const _DialogoCategoria({required this.sugerencias});

  final List<String> sugerencias;

  @override
  State<_DialogoCategoria> createState() => _DialogoCategoriaState();
}

class _DialogoCategoriaState extends State<_DialogoCategoria> {
  String _texto = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Añadir categoría'),
      content: Autocomplete<String>(
        optionsBuilder: (valor) {
          final buscado = normalizarBusqueda(valor.text.trim());
          if (buscado.isEmpty) return widget.sugerencias;
          return widget.sugerencias.where(
            (s) => normalizarBusqueda(s).contains(buscado),
          );
        },
        onSelected: (elegida) => Navigator.of(context).pop(elegida),
        fieldViewBuilder: (context, controlador, foco, alEnviar) => TextField(
          controller: controlador,
          focusNode: foco,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nombre',
            hintText: 'Por ejemplo, Ciencia ficción',
          ),
          onChanged: (texto) => _texto = texto,
          onSubmitted: (texto) => Navigator.of(context).pop(texto),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_texto),
          child: const Text('Añadir'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------- Información archivo

final _copiasProvider = FutureProvider.autoDispose.family<List<Libro>, int>((
  ref,
  libroId,
) async {
  final repositorio = ref.watch(bibliotecaRepositoryProvider);
  final libro = await repositorio.obtenerLibro(libroId);
  return libro == null ? const [] : repositorio.copiasDe(libro);
});

class SeccionArchivo extends ConsumerWidget {
  const SeccionArchivo({super.key, required this.libro});

  final Libro libro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copias = ref.watch(_copiasProvider(libro.id)).value ?? const [];
    final modificado = DateTime.fromMillisecondsSinceEpoch(libro.modificadoMs);
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.info_outline),
        title: const Text('Información del archivo'),
        shape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Fila('Formato', libro.formato.etiqueta),
          _Fila('Tamaño', formatearTamano(libro.tamano)),
          _Fila('Archivo', libro.nombreArchivo),
          _Fila(
            'Carpeta',
            libro.carpeta,
            accion: IconButton(
              icon: const Icon(Icons.copy, size: 20),
              tooltip: 'Copiar la ruta',
              onPressed: () async {
                final mensajes = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: libro.carpeta));
                _avisar(mensajes, 'Ruta copiada');
              },
            ),
          ),
          _Fila('Añadido', formatearFecha(libro.anadidoEn)),
          _Fila('Modificado', formatearFecha(modificado)),
          _Fila('Páginas', libro.numeroPaginas?.toString() ?? '—'),
          if (copias.isNotEmpty)
            _Fila(
              copias.length == 1
                  ? 'Duplicado (1)'
                  : 'Duplicados (${copias.length})',
              copias.map((c) => c.ruta).join('\n'),
            ),
        ],
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila(this.etiqueta, this.valor, {this.accion});

  final String etiqueta;
  final String valor;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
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
          ),
          ?accion,
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Acciones

class SeccionAcciones extends ConsumerWidget {
  const SeccionAcciones({
    super.key,
    required this.libro,
    required this.desdeLector,
  });

  final Libro libro;
  final bool desdeLector;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = Theme.of(context).colorScheme.error;
    final repositorio = ref.read(bibliotecaRepositoryProvider);
    final disponible = libro.noDisponibleDesde == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloSeccion('Acciones'),
        FilledButton.icon(
          icon: const Icon(Icons.menu_book),
          label: Text(desdeLector ? 'Volver al libro' : 'Abrir'),
          onPressed: !disponible
              ? null
              : desdeLector
              ? () => context.pop()
              : () => context.push(Rutas.lector(libro.id)),
        ),
        if (!disponible)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'El archivo no se encontró en el último escaneo.',
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.share_outlined),
          title: const Text('Compartir archivo'),
          enabled: disponible,
          onTap: () async {
            final mensajes = ScaffoldMessenger.of(context);
            final ok = await ref
                .read(plataformaProvider)
                .compartirArchivo(libro.ruta);
            if (!ok) _avisar(mensajes, 'No se pudo compartir el archivo.');
          },
        ),
        if (libro.formato == FormatoLibro.epub)
          ListTile(
            leading: const Icon(Icons.translate),
            title: const Text('Traducir al español'),
            subtitle: const Text('Crea una copia traducida, «… (ES)»'),
            enabled: disponible,
            onTap: () => context.push(Rutas.traducir(libro.id)),
          ),
        ListTile(
          leading: const Icon(Icons.collections_bookmark_outlined),
          title: const Text('Mover a colección'),
          onTap: () => mostrarDialogoColecciones(context, libro),
        ),
        ListTile(
          leading: const Icon(Icons.visibility_off_outlined),
          title: const Text('Quitar de la biblioteca'),
          subtitle: const Text('El archivo se conserva'),
          onTap: () async {
            final mensajes = ScaffoldMessenger.of(context);
            await quitarDeBiblioteca(repositorio, mensajes, libro);
            if (context.mounted) context.pop();
          },
        ),
        ListTile(
          leading: Icon(Icons.delete_forever_outlined, color: error),
          title: Text(
            'Eliminar del dispositivo',
            style: TextStyle(color: error),
          ),
          onTap: () async {
            final mensajes = ScaffoldMessenger.of(context);
            final borrado = await borrarDelDispositivo(
              context,
              repositorio,
              mensajes,
              libro,
            );
            if (borrado && context.mounted) context.pop();
          },
        ),
      ],
    );
  }
}
