import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/libro_visible.dart';
import '../../../core/database/preferencias_repository.dart';
import '../../../core/formats/formato_libro.dart';
import '../../../core/utils/formato.dart';
import '../data/biblioteca_repository.dart';

enum SeccionBiblioteca {
  todos('Todos'),
  leyendo('Leyendo'),
  porLeer('Por leer'),
  terminados('Terminados'),
  favoritos('Favoritos'),
  porCarpeta('Por carpeta'),
  porAutor('Por autor');

  const SeccionBiblioteca(this.etiqueta);

  final String etiqueta;

  /// Muestra primero una lista de grupos (carpetas o autores).
  bool get agrupada => this == porCarpeta || this == porAutor;
}

enum OrdenBiblioteca {
  nombre('Nombre'),
  autor('Autor'),
  fechaAnadida('Fecha añadida'),
  ultimoLeido('Último leído'),
  tamano('Tamaño');

  const OrdenBiblioteca(this.etiqueta);

  final String etiqueta;
}

enum VistaBiblioteca { cuadricula, lista }

const autorDesconocido = 'Autor desconocido';

/// Qué libros se muestran en la biblioteca y cómo.
class FiltroBiblioteca {
  const FiltroBiblioteca({
    this.seccion = SeccionBiblioteca.todos,
    this.formatos = const {},
    this.busqueda = '',
    this.orden = OrdenBiblioteca.nombre,
    this.vista = VistaBiblioteca.cuadricula,
    this.grupo,
  });

  final SeccionBiblioteca seccion;

  /// Formatos elegidos con los chips. Vacío significa todos.
  final Set<FormatoLibro> formatos;

  final String busqueda;
  final OrdenBiblioteca orden;
  final VistaBiblioteca vista;

  /// Carpeta o autor abierto dentro de una sección agrupada.
  final String? grupo;

  static const _sinCambio = Object();

  FiltroBiblioteca copiarCon({
    SeccionBiblioteca? seccion,
    Set<FormatoLibro>? formatos,
    String? busqueda,
    OrdenBiblioteca? orden,
    VistaBiblioteca? vista,
    Object? grupo = _sinCambio,
  }) {
    return FiltroBiblioteca(
      seccion: seccion ?? this.seccion,
      formatos: formatos ?? this.formatos,
      busqueda: busqueda ?? this.busqueda,
      orden: orden ?? this.orden,
      vista: vista ?? this.vista,
      grupo: identical(grupo, _sinCambio) ? this.grupo : grupo as String?,
    );
  }
}

class FiltroBibliotecaNotifier extends Notifier<FiltroBiblioteca> {
  @override
  FiltroBiblioteca build() {
    _cargarPreferencias();
    return const FiltroBiblioteca();
  }

  /// La vista y el orden se recuerdan entre sesiones.
  Future<void> _cargarPreferencias() async {
    final preferencias = ref.read(preferenciasRepositoryProvider);
    final vista = await preferencias.leer(ClavesPreferencias.bibliotecaVista);
    final orden = await preferencias.leer(ClavesPreferencias.bibliotecaOrden);
    if (!ref.mounted) return;
    state = state.copiarCon(
      vista: VistaBiblioteca.values.asNameMap()[vista],
      orden: OrdenBiblioteca.values.asNameMap()[orden],
    );
  }

  void elegirSeccion(SeccionBiblioteca seccion) =>
      state = state.copiarCon(seccion: seccion, grupo: null);

  void alternarFormato(FormatoLibro formato) {
    final formatos = {...state.formatos};
    if (!formatos.remove(formato)) formatos.add(formato);
    state = state.copiarCon(formatos: formatos);
  }

  void buscar(String texto) => state = state.copiarCon(busqueda: texto);

  void abrirGrupo(String clave) => state = state.copiarCon(grupo: clave);

  void cerrarGrupo() => state = state.copiarCon(grupo: null);

  void ordenar(OrdenBiblioteca orden) {
    state = state.copiarCon(orden: orden);
    ref
        .read(preferenciasRepositoryProvider)
        .guardar(ClavesPreferencias.bibliotecaOrden, orden.name);
  }

  void alternarVista() {
    final vista = state.vista == VistaBiblioteca.cuadricula
        ? VistaBiblioteca.lista
        : VistaBiblioteca.cuadricula;
    state = state.copiarCon(vista: vista);
    ref
        .read(preferenciasRepositoryProvider)
        .guardar(ClavesPreferencias.bibliotecaVista, vista.name);
  }
}

final filtroBibliotecaProvider =
    NotifierProvider<FiltroBibliotecaNotifier, FiltroBiblioteca>(
      FiltroBibliotecaNotifier.new,
    );

/// Carpeta o autor con el número de libros que agrupa.
class GrupoLibros {
  const GrupoLibros({
    required this.clave,
    required this.titulo,
    required this.total,
    this.subtitulo,
  });

  final String clave;
  final String titulo;
  final String? subtitulo;
  final int total;
}

/// Resultado de aplicar un [FiltroBiblioteca] a todos los libros.
class ContenidoBiblioteca {
  const ContenidoBiblioteca({
    required this.libros,
    required this.grupos,
    required this.formatosDisponibles,
    required this.hashesDuplicados,
    required this.totalBiblioteca,
  });

  final List<Libro> libros;

  /// No nulo cuando hay que mostrar la lista de carpetas o autores.
  final List<GrupoLibros>? grupos;

  final List<FormatoLibro> formatosDisponibles;

  /// Hashes parciales que comparten dos o más archivos.
  final Set<String> hashesDuplicados;

  final int totalBiblioteca;
}

/// Hashes parciales repetidos entre [libros].
Set<String> hashesDuplicados(List<Libro> libros) {
  final veces = <String, int>{};
  for (final libro in libros) {
    final hash = libro.hashParcial;
    if (hash != null) veces[hash] = (veces[hash] ?? 0) + 1;
  }
  return {
    for (final entrada in veces.entries)
      if (entrada.value > 1) entrada.key,
  };
}

/// Filtra, agrupa y ordena. Función pura para poder probarla.
ContenidoBiblioteca calcularContenido(
  List<Libro> todos,
  FiltroBiblioteca filtro,
) {
  final busqueda = normalizarBusqueda(filtro.busqueda.trim());

  bool pasa(Libro libro) {
    final enSeccion = switch (filtro.seccion) {
      SeccionBiblioteca.leyendo => libro.estado == EstadoLectura.leyendo,
      SeccionBiblioteca.porLeer => libro.estado == EstadoLectura.porLeer,
      SeccionBiblioteca.terminados => libro.estado == EstadoLectura.terminado,
      SeccionBiblioteca.favoritos => libro.favorito,
      _ => true,
    };
    if (!enSeccion) return false;
    if (filtro.formatos.isNotEmpty &&
        !filtro.formatos.contains(libro.formato)) {
      return false;
    }
    if (busqueda.isEmpty) return true;
    return normalizarBusqueda(
      '${libro.tituloVisible} ${libro.autorVisible ?? ''} ${libro.nombreArchivo}',
    ).contains(busqueda);
  }

  var libros = todos.where(pasa).toList();
  List<GrupoLibros>? grupos;

  if (filtro.seccion.agrupada) {
    final porCarpeta = filtro.seccion == SeccionBiblioteca.porCarpeta;
    String clave(Libro l) =>
        porCarpeta ? l.carpeta : (l.autorVisible ?? autorDesconocido);

    if (filtro.grupo == null) {
      final totales = <String, int>{};
      for (final libro in libros) {
        totales[clave(libro)] = (totales[clave(libro)] ?? 0) + 1;
      }
      grupos = [
        for (final entrada in totales.entries)
          GrupoLibros(
            clave: entrada.key,
            titulo: porCarpeta
                ? entrada.key.substring(entrada.key.lastIndexOf('/') + 1)
                : entrada.key,
            subtitulo: porCarpeta ? entrada.key : null,
            total: entrada.value,
          ),
      ]..sort((a, b) => _comparar(a.titulo, b.titulo));
      libros = const [];
    } else {
      libros = libros.where((l) => clave(l) == filtro.grupo).toList();
    }
  }

  libros.sort(_comparador(filtro.orden));

  final formatos = {for (final libro in todos) libro.formato}.toList()
    ..sort((a, b) => a.index.compareTo(b.index));

  return ContenidoBiblioteca(
    libros: libros,
    grupos: grupos,
    formatosDisponibles: formatos,
    hashesDuplicados: hashesDuplicados(todos),
    totalBiblioteca: todos.length,
  );
}

int _comparar(String a, String b) =>
    normalizarBusqueda(a).compareTo(normalizarBusqueda(b));

Comparator<Libro> _comparador(OrdenBiblioteca orden) {
  int porTitulo(Libro a, Libro b) =>
      _comparar(a.tituloVisible, b.tituloVisible);
  return switch (orden) {
    OrdenBiblioteca.nombre => porTitulo,
    // Los libros sin autor van al final.
    OrdenBiblioteca.autor => (a, b) {
      final autorA = a.autorVisible, autorB = b.autorVisible;
      if (autorA == null || autorB == null) {
        if (autorA == autorB) return porTitulo(a, b);
        return autorA == null ? 1 : -1;
      }
      final porAutor = _comparar(autorA, autorB);
      return porAutor != 0 ? porAutor : porTitulo(a, b);
    },
    OrdenBiblioteca.fechaAnadida => (a, b) {
      final porFecha = b.anadidoEn.compareTo(a.anadidoEn);
      return porFecha != 0 ? porFecha : porTitulo(a, b);
    },
    // Los nunca abiertos van al final.
    OrdenBiblioteca.ultimoLeido => (a, b) {
      final fechaA = a.ultimaLectura, fechaB = b.ultimaLectura;
      if (fechaA == null || fechaB == null) {
        if (fechaA == fechaB) return porTitulo(a, b);
        return fechaA == null ? 1 : -1;
      }
      return fechaB.compareTo(fechaA);
    },
    OrdenBiblioteca.tamano => (a, b) => b.tamano.compareTo(a.tamano),
  };
}

final contenidoBibliotecaProvider = Provider<AsyncValue<ContenidoBiblioteca>>((
  ref,
) {
  final filtro = ref.watch(filtroBibliotecaProvider);
  return ref
      .watch(librosProvider)
      .whenData((todos) => calcularContenido(todos, filtro));
});
