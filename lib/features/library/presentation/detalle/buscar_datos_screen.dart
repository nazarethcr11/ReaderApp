import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/libro_visible.dart';
import '../../../../core/red/cliente_web.dart';
import '../../../../core/widgets/estado_vacio.dart';
import '../../data/en_linea/datos_en_linea.dart';
import '../../domain/candidatos.dart';

/// Busca el libro en Open Library y Google Books y deja elegir el resultado
/// correcto y qué aplicar (portada, categorías, páginas). Devuelve con
/// `Navigator.pop` un [ResultadoAplicar], o con [soloPortada] la ruta de la
/// portada descargada (`String`).
class BuscarDatosScreen extends ConsumerStatefulWidget {
  const BuscarDatosScreen({
    super.key,
    required this.libro,
    this.soloPortada = false,
  });

  final Libro libro;

  /// Solo se quiere una portada: elegir un resultado la descarga.
  final bool soloPortada;

  @override
  ConsumerState<BuscarDatosScreen> createState() => _BuscarDatosScreenState();
}

typedef _Busqueda = ({
  ConsultaLibro consulta,
  List<CandidatoLibro> candidatos,
  bool sinConexion,
});

class _BuscarDatosScreenState extends ConsumerState<BuscarDatosScreen> {
  late Future<_Busqueda> _busqueda = _buscar();
  bool _trabajando = false;

  Future<_Busqueda> _buscar() async {
    final servicio = ref.read(servicioDatosEnLineaProvider);
    final consulta = await servicio.consultaPara(widget.libro);
    try {
      return (
        consulta: consulta,
        candidatos: await servicio.buscar(consulta),
        sinConexion: false,
      );
    } on FalloRed {
      return (
        consulta: consulta,
        candidatos: const <CandidatoLibro>[],
        sinConexion: true,
      );
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _elegir(CandidatoLibro candidato) async {
    final servicio = ref.read(servicioDatosEnLineaProvider);
    if (widget.soloPortada) {
      setState(() => _trabajando = true);
      try {
        final ruta = await servicio.descargarPortada(widget.libro, candidato);
        if (mounted) Navigator.of(context).pop(ruta);
      } on Exception {
        _avisar('No se pudo descargar la portada. Prueba más tarde.');
      } finally {
        if (mounted) setState(() => _trabajando = false);
      }
      return;
    }

    final opciones = await showModalBottomSheet<OpcionesAplicar>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _HojaAplicar(libro: widget.libro, candidato: candidato),
    );
    if (opciones == null || opciones.vacia || !mounted) return;
    setState(() => _trabajando = true);
    try {
      final resultado = await servicio.aplicar(
        widget.libro,
        candidato,
        opciones,
      );
      if (mounted) Navigator.of(context).pop(resultado);
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gris = tema.textTheme.bodySmall?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.soloPortada ? 'Portada en línea' : 'Datos en línea'),
        bottom: _trabajando
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: FutureBuilder<_Busqueda>(
        future: _busqueda,
        builder: (context, estado) {
          final busqueda = estado.data;
          if (busqueda == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Buscando «${widget.libro.tituloVisible}»…'),
                ],
              ),
            );
          }
          if (busqueda.sinConexion) {
            return EstadoVacio(
              icono: Icons.cloud_off,
              titulo: 'Sin conexión',
              mensaje:
                  'No se pudo contactar con Open Library ni con Google '
                  'Books. Comprueba la conexión e inténtalo de nuevo.',
              accion: FilledButton.tonal(
                onPressed: () => setState(() => _busqueda = _buscar()),
                child: const Text('Reintentar'),
              ),
            );
          }
          final candidatos = widget.soloPortada
              ? [
                  for (final c in busqueda.candidatos)
                    if (c.urlPortada != null) c,
                ]
              : busqueda.candidatos;
          if (candidatos.isEmpty) {
            return EstadoVacio(
              icono: Icons.search_off,
              titulo: 'Sin resultados',
              mensaje: widget.soloPortada
                  ? 'No se encontró ninguna portada para este libro.'
                  : 'No se encontró este libro. Si el título o el autor no '
                        'son correctos, corrígelos y vuelve a buscar.',
            );
          }
          final isbn = busqueda.consulta.isbn;
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  isbn != null
                      ? 'Buscado por ISBN $isbn. Elige el que corresponde.'
                      : 'Buscado por título y autor. Elige el que '
                            'corresponde.',
                  style: gris,
                ),
              ),
              for (final candidato in candidatos)
                ListTile(
                  leading: _Miniatura(url: candidato.urlMiniatura, ancho: 40),
                  title: Text(
                    candidato.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    [
                      candidato.autor ?? 'Autor desconocido',
                      if (candidato.anio case final anio?) '$anio',
                      candidato.fuente.nombre,
                    ].join(' · '),
                  ),
                  enabled: !_trabajando,
                  onTap: () => _elegir(candidato),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Datos de Open Library, Google Books y Wikidata.',
                  style: gris,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Portada de un resultado (de internet) o un icono si no hay o no carga.
class _Miniatura extends StatelessWidget {
  const _Miniatura({required this.url, required this.ancho});

  final String? url;
  final double ancho;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final vacia = ColoredBox(
      color: colores.surfaceContainerHighest,
      child: Icon(Icons.menu_book_outlined, color: colores.onSurfaceVariant),
    );
    final url = this.url;
    return SizedBox(
      width: ancho,
      height: ancho * 1.5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: url == null
            ? vacia
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => vacia,
              ),
      ),
    );
  }
}

/// Qué aplicar del resultado elegido. Lo editado a mano no se puede pisar.
class _HojaAplicar extends ConsumerStatefulWidget {
  const _HojaAplicar({required this.libro, required this.candidato});

  final Libro libro;
  final CandidatoLibro candidato;

  @override
  ConsumerState<_HojaAplicar> createState() => _HojaAplicarState();
}

class _HojaAplicarState extends ConsumerState<_HojaAplicar> {
  late final bool _puedePortada;
  late bool _portada;
  late bool _paginas;
  late final Future<List<String>> _sugeridos;
  final _generos = <String>{};

  @override
  void initState() {
    super.initState();
    final libro = widget.libro, candidato = widget.candidato;
    _puedePortada =
        candidato.urlPortada != null &&
        ServicioDatosEnLinea.puedeCambiarPortada(libro);
    // Por defecto solo se rellena lo que falta.
    _portada = _puedePortada && libro.portadaVisible == null;
    _paginas = candidato.paginas != null && libro.numeroPaginas == null;
    _sugeridos = ref.read(servicioDatosEnLineaProvider).generosDe(candidato)
      ..then((generos) {
        if (mounted) setState(() => _generos.addAll(generos));
      });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final libro = widget.libro, candidato = widget.candidato;
    final String? notaPortada;
    if (candidato.urlPortada == null) {
      notaPortada = 'Este resultado no tiene portada';
    } else if (!_puedePortada) {
      notaPortada = 'Elegiste una portada a mano: no se sustituye';
    } else if (libro.portadaVisible != null) {
      notaPortada = 'Sustituye a la actual';
    } else {
      notaPortada = null;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Miniatura(url: candidato.urlMiniatura, ancho: 60),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(candidato.titulo, style: tema.textTheme.titleMedium),
                    Text(
                      [
                        candidato.autor ?? 'Autor desconocido',
                        if (candidato.anio case final anio?) '$anio',
                      ].join(' · '),
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('¿Qué quieres aplicar?', style: tema.textTheme.titleSmall),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Portada'),
            subtitle: notaPortada == null ? null : Text(notaPortada),
            value: _portada,
            onChanged: _puedePortada
                ? (valor) => setState(() => _portada = valor ?? false)
                : null,
          ),
          if (candidato.paginas case final paginas?)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Páginas: $paginas'),
              subtitle: libro.numeroPaginas == null
                  ? null
                  : Text('Ahora: ${libro.numeroPaginas}'),
              value: _paginas,
              onChanged: (valor) => setState(() => _paginas = valor ?? false),
            ),
          const SizedBox(height: 8),
          Text('Categorías', style: tema.textTheme.titleSmall),
          const SizedBox(height: 8),
          FutureBuilder<List<String>>(
            future: _sugeridos,
            builder: (context, estado) {
              final sugeridos = estado.data;
              if (sugeridos == null) return const LinearProgressIndicator();
              if (sugeridos.isEmpty) {
                return Text(
                  'No se reconoce ningún género en este resultado.',
                  style: tema.textTheme.bodySmall,
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final genero in sugeridos)
                    FilterChip(
                      label: Text(genero),
                      selected: _generos.contains(genero),
                      onSelected: (marcado) => setState(
                        () => marcado
                            ? _generos.add(genero)
                            : _generos.remove(genero),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            'Se añaden a las que ya tiene; no se quita ninguna.',
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () async {
                  final sugeridos = await _sugeridos;
                  if (!context.mounted) return;
                  Navigator.of(context).pop(
                    OpcionesAplicar(
                      portada: _portada,
                      paginas: _paginas,
                      categorias: [
                        for (final g in sugeridos)
                          if (_generos.contains(g)) g,
                      ],
                    ),
                  );
                },
                child: const Text('Aplicar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
