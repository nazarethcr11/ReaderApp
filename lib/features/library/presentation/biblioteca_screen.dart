import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/acceso_almacenamiento.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../data/servicio_escaneo.dart';
import 'filtro_biblioteca.dart';
import 'widgets/vistas_libros.dart';

/// Pestaña Biblioteca: libros encontrados por el escáner, con secciones,
/// filtros por formato, búsqueda y ordenación.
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
      if (mounted) ref.read(escaneoProvider.notifier).escanearAlEntrar();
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
    final contenido = ref.watch(contenidoBibliotecaProvider).value;
    final escaneo = ref.watch(escaneoProvider);
    final hayPermiso =
        ref.watch(accesoProvider).value?.permisoConcedido ?? false;

    // Al terminar un escaneo se muestra su resumen o su error.
    ref.listen(escaneoProvider, (antes, ahora) {
      final texto = ahora.error ?? ahora.resumen;
      if (antes?.enCurso == true && !ahora.enCurso && texto != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(texto)));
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

    final formatos = contenido?.formatosDisponibles ?? const [];
    final enGrupo = filtro.grupo != null;

    return PopScope(
      // "Atrás" cierra primero el grupo abierto o la búsqueda.
      canPop: !_buscando && !enGrupo,
      onPopInvokedWithResult: (salio, _) {
        if (salio) return;
        enGrupo ? _filtro.cerrarGrupo() : _cerrarBusqueda();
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
            _FilaChips(
              children: [
                for (final seccion in SeccionBiblioteca.values)
                  ChoiceChip(
                    label: Text(seccion.etiqueta),
                    selected: filtro.seccion == seccion,
                    onSelected: (_) => _filtro.elegirSeccion(seccion),
                  ),
              ],
            ),
            if (formatos.length > 1)
              _FilaChips(
                children: [
                  for (final formato in formatos)
                    FilterChip(
                      label: Text(formato.etiqueta),
                      selected: filtro.formatos.contains(formato),
                      onSelected: (_) => _filtro.alternarFormato(formato),
                    ),
                ],
              ),
            if (enGrupo)
              ListTile(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: 'Volver a la lista',
                  onPressed: _filtro.cerrarGrupo,
                ),
                title: Text(
                  filtro.seccion == SeccionBiblioteca.porCarpeta
                      ? filtro.grupo!.substring(
                          filtro.grupo!.lastIndexOf('/') + 1,
                        )
                      : filtro.grupo!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(escaneoProvider.notifier).escanear(),
                child: _cuerpo(filtro, contenido, escaneo, hayPermiso),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cuerpo(
    FiltroBiblioteca filtro,
    ContenidoBiblioteca? contenido,
    EstadoEscaneo escaneo,
    bool hayPermiso,
  ) {
    if (contenido == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (contenido.totalBiblioteca == 0) {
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

    final grupos = contenido.grupos;
    if (grupos != null) {
      if (grupos.isEmpty) return const _SinResultados();
      final porCarpeta = filtro.seccion == SeccionBiblioteca.porCarpeta;
      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: grupos.length,
        itemBuilder: (context, i) {
          final grupo = grupos[i];
          final subtitulo = grupo.subtitulo;
          return ListTile(
            leading: Icon(
              porCarpeta ? Icons.folder_outlined : Icons.person_outline,
            ),
            title: Text(
              grupo.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: subtitulo == null
                ? null
                : Text(subtitulo, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Text('${grupo.total}'),
            onTap: () => _filtro.abrirGrupo(grupo.clave),
          );
        },
      );
    }

    if (contenido.libros.isEmpty) return const _SinResultados();
    return ListaLibros(
      libros: contenido.libros,
      vista: filtro.vista,
      duplicados: contenido.hashesDuplicados,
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

/// Fila de chips con desplazamiento horizontal.
class _FilaChips extends StatelessWidget {
  const _FilaChips({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => Center(child: children[i]),
      ),
    );
  }
}

class _SinResultados extends StatelessWidget {
  const _SinResultados();

  @override
  Widget build(BuildContext context) {
    return const _VacioDesplazable(
      child: EstadoVacio(
        icono: Icons.search_off,
        titulo: 'Sin resultados',
        mensaje:
            'Ningún libro coincide con la sección, los filtros o la '
            'búsqueda actuales.',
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
