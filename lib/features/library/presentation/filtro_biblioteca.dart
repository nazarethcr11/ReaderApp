import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/preferencias_repository.dart';
import '../../../core/formats/formato_libro.dart';
import '../data/biblioteca_repository.dart';
import '../domain/consulta_biblioteca.dart';

enum VistaBiblioteca { cuadricula, lista }

const autorDesconocido = 'Autor desconocido';

/// Estado de la pantalla Biblioteca. Los filtros y la búsqueda duran lo que
/// la sesión; el orden y la vista se guardan en las preferencias.
class FiltroBiblioteca {
  const FiltroBiblioteca({
    this.formatos = const {},
    this.fechas,
    this.busqueda = '',
    this.orden = OrdenBiblioteca.nombre,
    this.vista = VistaBiblioteca.cuadricula,
  });

  /// Vacío: todos los formatos.
  final Set<FormatoLibro> formatos;

  /// Null: sin límite de fechas.
  final FiltroFechas? fechas;

  final String busqueda;
  final OrdenBiblioteca orden;
  final VistaBiblioteca vista;

  /// Filtros de la hoja que están activos (tipo y fechas), para el badge.
  int get filtrosActivos =>
      (formatos.isEmpty ? 0 : 1) + (fechas == null ? 0 : 1);

  /// Lo que hay que pedir a la base de datos. La vista no influye.
  ConsultaBiblioteca consulta(DateTime hoy) => ConsultaBiblioteca(
    formatos: formatos,
    campoFecha: fechas?.campo ?? CampoFecha.anadido,
    rango: fechas?.rangoEn(hoy),
    busqueda: busqueda,
    orden: orden,
  );

  static const _sinCambio = Object();

  FiltroBiblioteca copiarCon({
    Set<FormatoLibro>? formatos,
    Object? fechas = _sinCambio,
    String? busqueda,
    OrdenBiblioteca? orden,
    VistaBiblioteca? vista,
  }) {
    return FiltroBiblioteca(
      formatos: formatos ?? this.formatos,
      fechas: identical(fechas, _sinCambio)
          ? this.fechas
          : fechas as FiltroFechas?,
      busqueda: busqueda ?? this.busqueda,
      orden: orden ?? this.orden,
      vista: vista ?? this.vista,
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

  /// Lo elegido en la hoja de filtros. [formatos] vacío: todos.
  void aplicarFiltros({
    required Set<FormatoLibro> formatos,
    required FiltroFechas? fechas,
  }) => state = state.copiarCon(formatos: formatos, fechas: fechas);

  void quitarFormatos() => state = state.copiarCon(formatos: const {});

  void quitarFechas() => state = state.copiarCon(fechas: null);

  void limpiarFiltros() =>
      state = state.copiarCon(formatos: const {}, fechas: null);

  void buscar(String texto) => state = state.copiarCon(busqueda: texto);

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

/// Formatos elegidos, para la línea de filtros activos: "EPUB, PDF".
String describirFormatos(Set<FormatoLibro> formatos) {
  final ordenados = formatos.toList()
    ..sort((a, b) => a.index.compareTo(b.index));
  const maximo = 3;
  final nombres = ordenados.take(maximo).map((f) => f.etiqueta).join(', ');
  final resto = ordenados.length - maximo;
  return resto > 0 ? '$nombres +$resto' : nombres;
}

/// Libros que muestra la Biblioteca: la consulta SQL del filtro actual.
/// Cambiar la vista no vuelve a consultar.
final librosBibliotecaProvider = StreamProvider<List<Libro>>((ref) {
  final consulta = ref.watch(
    filtroBibliotecaProvider.select((f) => f.consulta(DateTime.now())),
  );
  return ref.watch(bibliotecaRepositoryProvider).observarBiblioteca(consulta);
});
