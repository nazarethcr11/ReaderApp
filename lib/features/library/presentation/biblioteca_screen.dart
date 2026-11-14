import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/acceso_almacenamiento.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../data/biblioteca_repository.dart';
import '../data/en_linea/datos_en_linea.dart';
import '../data/servicio_escaneo.dart';
import '../domain/consulta_biblioteca.dart';
import 'filtro_biblioteca.dart';
import 'widgets/hoja_filtros.dart';
import 'widgets/vistas_libros.dart';

/// Pestaña Biblioteca: todos los libros disponibles, con búsqueda, filtros
/// (tipo y fechas, en una hoja aparte), orden y vista.
class BibliotecaScreen extends ConsumerStatefulWidget {
  const BibliotecaScreen({super.key});

  @override
  ConsumerState<BibliotecaScreen> createState() => _BibliotecaScreenState();
}

class _BibliotecaScreenState extends ConsumerState<BibliotecaScreen> {
  final _buscador = TextEditingController();
  bool _buscando = false;

  FiltroBibliotecaNotifier get _filtro =>
      ref.read(filtroBibliotecaProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(escaneoProvider.notifier).escanearAlEntrar();
      // Categorías en segundo plano (solo si está activado en Ajustes).
      ref.read(autocompletadoCategoriasProvider.notifier).ejecutar();
    });
  }

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  void _cerrarBusqueda() {
    setState(() => _buscando = false);
    _buscador.clear();
    _filtro.buscar('');
  }

  @override
  Widget build(BuildContext context) {
    final filtro = ref.watch(filtroBibliotecaProvider);
    final escaneo = ref.watch(escaneoProvider);
    final activos = filtro.filtrosActivos;

    // Al terminar un escaneo se muestra su resumen o su error.
    ref.listen(escaneoProvider, (antes, ahora) {
      final texto = ahora.error ?? ahora.resumen;
      if (antes?.enCurso == true && !ahora.enCurso && texto != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(texto)));
      }
      // Tras un escaneo puede haber libros nuevos sin categorías.
      if (antes?.enCurso == true && !ahora.enCurso && ahora.error == null) {
        ref.read(autocompletadoCategoriasProvider.notifier).ejecutar();
      }
    });
    // Si el permiso se concede con la biblioteca ya abierta, se escanea.
    ref.listen(
      accesoProvider.select((a) => a.value?.permisoConcedido ?? false),
      (antes, ahora) {
        if (ahora && antes == false) {
          ref.read(escaneoProvider.notifier).escanearAlEntrar();
        }
      },
    );

    return PopScope(
      // "Atrás" cierra primero la búsqueda.
      canPop: !_buscando,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _cerrarBusqueda();
      },
      child: Scaffold(
        appBar: AppBar(
          title: _buscando
              ? TextField(
                  controller: _buscador,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por título o autor',
                    border: InputBorder.none,
                  ),
                  onChanged: _filtro.buscar,
                )
              : const Text('Biblioteca'),
          actions: [
            IconButton(
              icon: Icon(_buscando ? Icons.close : Icons.search),
              tooltip: _buscando ? 'Cerrar búsqueda' : 'Buscar',
              onPressed: () => _buscando
                  ? _cerrarBusqueda()
                  : setState(() => _buscando = true),
            ),
            IconButton(
              icon: Badge(
                isLabelVisible: activos > 0,
                label: Text('$activos'),
                child: const Icon(Icons.tune),
              ),
              tooltip: switch (activos) {
                0 => 'Filtros',
                1 => 'Filtros (1 activo)',
                _ => 'Filtros ($activos activos)',
              },
              onPressed: () => mostrarHojaFiltros(context),
            ),
            IconButton(
              icon: Icon(
                filtro.vista == VistaBiblioteca.cuadricula
                    ? Icons.view_list
                    : Icons.grid_view,
              ),
              tooltip: filtro.vista == VistaBiblioteca.cuadricula
                  ? 'Ver en lista'
                  : 'Ver en cuadrícula',
              onPressed: _filtro.alternarVista,
            ),
            PopupMenuButton<OrdenBiblioteca>(
              icon: const Icon(Icons.sort),
              tooltip: 'Ordenar',
              initialValue: filtro.orden,
              onSelected: _filtro.ordenar,
              itemBuilder: (_) => [
                for (final orden in OrdenBiblioteca.values)
                  PopupMenuItem(value: orden, child: Text(orden.etiqueta)),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            if (escaneo.enCurso) _BarraEscaneo(mensaje: escaneo.mensaje),
            if (activos > 0)
              _FiltrosActivos(
                elementos: [
                  if (filtro.formatos.isNotEmpty)
                    (
                      texto: describirFormatos(filtro.formatos),
                      quitar: _filtro.quitarFormatos,
                    ),
                  if (filtro.fechas case final fechas?)
                    (
                      texto: describirFechas(fechas),
                      quitar: _filtro.quitarFechas,
                    ),
                ],
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(escaneoProvider.notifier).escanear(),
                child: _cuerpo(filtro, escaneo),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cuerpo(FiltroBiblioteca filtro, EstadoEscaneo escaneo) {
    final conteo = ref.watch(conteoFormatosProvider).value;
    final libros = ref.watch(librosBibliotecaProvider).value;
    final duplicados = ref.watch(duplicadosProvider).value ?? const {};
    final hayPermiso =
        ref.watch(accesoProvider).value?.permisoConcedido ?? false;

    if (conteo == null || libros == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final totalBiblioteca = conteo.values.fold(0, (suma, n) => suma + n);
    if (totalBiblioteca == 0) {
      if (!hayPermiso) {
        return _VacioDesplazable(
          child: EstadoVacio(
            icono: Icons.folder_off_outlined,
            titulo: 'Falta el permiso de archivos',
            mensaje:
                'El escáner necesita el permiso de acceso a los archivos '
                'para buscar tus libros. La lectura de las carpetas añadidas '
                'a mano llegará en una versión posterior.',
            accion: FilledButton(
              onPressed: () =>
                  ref.read(accesoProvider.notifier).solicitarPermiso(),
              child: const Text('Conceder permiso'),
            ),
          ),
        );
      }
      return _VacioDesplazable(
        child: EstadoVacio(
          icono: Icons.local_library_outlined,
          titulo: escaneo.enCurso
              ? 'Buscando libros…'
              : 'No se encontraron libros',
          mensaje: escaneo.enCurso
              ? 'Los libros irán apareciendo aquí.'
              : 'Copia libros al dispositivo y desliza hacia abajo '
                    'para volver a escanear.',
        ),
      );
    }

    if (libros.isEmpty) {
      return _VacioDesplazable(
        child: EstadoVacio(
          icono: Icons.search_off,
          titulo: 'Sin resultados',
          mensaje: 'Ningún libro coincide con los filtros o la búsqueda.',
          accion: filtro.filtrosActivos > 0
              ? TextButton(
                  onPressed: _filtro.limpiarFiltros,
                  child: const Text('Quitar filtros'),
                )
              : null,
        ),
      );
    }
    return ListaLibros(
      libros: libros,
      vista: filtro.vista,
      duplicados: duplicados,
    );
  }
}

/// Indicador de progreso del escaneo, bajo la barra superior.
class _BarraEscaneo extends StatelessWidget {
  const _BarraEscaneo({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
          child: Text(
            mensaje,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Línea discreta con los filtros activos ("EPUB, PDF · Ene–Mar 2026"),
/// cada uno con su X para quitarlo.
class _FiltrosActivos extends StatelessWidget {
  const _FiltrosActivos({required this.elementos});

  final List<({String texto, VoidCallback quitar})> elementos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = tema.colorScheme.onSurfaceVariant;
    final estilo = tema.textTheme.bodySmall?.copyWith(color: color);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16, right: 8),
        child: Row(
          children: [
            Icon(Icons.filter_alt_outlined, size: 16, color: color),
            const SizedBox(width: 6),
            for (final (i, elemento) in elementos.indexed) ...[
              if (i > 0) Text('·', style: estilo),
              Padding(
                padding: EdgeInsets.only(left: i > 0 ? 8 : 0),
                child: Text(elemento.texto, style: estilo),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                tooltip: 'Quitar «${elemento.texto}»',
                visualDensity: VisualDensity.compact,
                color: color,
                onPressed: elemento.quitar,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Permite "tirar para reescanear" también cuando no hay lista que arrastrar.
class _VacioDesplazable extends StatelessWidget {
  const _VacioDesplazable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(height: limites.maxHeight, child: child),
      ),
    );
  }
}
