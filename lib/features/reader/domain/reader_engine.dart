import 'package:flutter/foundation.dart';

import 'ajustes_lectura.dart';

/// Punto del libro en el que está el lector.
///
/// [indice] y [total] son unidades propias de cada motor: páginas en un PDF,
/// y lo que cada formato decida más adelante (páginas calculadas, capítulos…).
@immutable
class PosicionLectura {
  const PosicionLectura({
    required this.localizador,
    required this.indice,
    required this.total,
    this.capitulo,
    this.fraccionCapitulo,
    this.minutosCapitulo,
  });

  /// Título del capítulo actual, si el formato lo conoce.
  final String? capitulo;

  /// Avance dentro del capítulo, de 0 a 1.
  final double? fraccionCapitulo;

  /// Minutos estimados para terminar el capítulo.
  final double? minutosCapitulo;

  /// Texto que el motor sabe volver a interpretar con [ReaderEngine.goTo].
  /// Es lo que se guarda en la base de datos.
  final String localizador;

  /// Unidad actual, empezando en 1.
  final int indice;

  final int total;

  /// Avance de 0 a 1.
  double get progreso =>
      total <= 0 ? 0 : (indice / total).clamp(0, 1).toDouble();

  /// Se llegó a la última unidad del libro.
  bool get esFinal => total > 0 && indice >= total;

  @override
  bool operator ==(Object other) =>
      other is PosicionLectura &&
      other.localizador == localizador &&
      other.indice == indice &&
      other.total == total &&
      other.fraccionCapitulo == fraccionCapitulo;

  @override
  int get hashCode => Object.hash(localizador, indice, total, fraccionCapitulo);
}

/// Entrada del índice del libro.
class EntradaIndice {
  const EntradaIndice({
    required this.titulo,
    required this.nivel,
    this.localizador,
  });

  final String titulo;

  /// Profundidad en el árbol del índice; 0 es el nivel superior.
  final int nivel;

  /// Destino para [ReaderEngine.goTo]. Null si la entrada no lleva a ningún
  /// sitio (solo agrupa a otras).
  final String? localizador;
}

/// Estado de la búsqueda de texto en curso.
class EstadoBusqueda {
  const EstadoBusqueda({
    this.consulta = '',
    this.total = 0,
    this.actual,
    this.buscando = false,
  });

  static const vacio = EstadoBusqueda();

  final String consulta;

  /// Coincidencias encontradas hasta ahora.
  final int total;

  /// Coincidencia resaltada como activa, empezando en 0.
  final int? actual;

  /// Todavía se están recorriendo páginas.
  final bool buscando;
}

/// Contrato común de todos los motores de lectura.
///
/// Cada formato aporta un motor que implementa esta interfaz y un widget que
/// dibuja el contenido. La barra del lector, el deslizador de progreso, el
/// índice y la búsqueda (`MarcoLector`) solo dependen de esta interfaz, así
/// que sirven para cualquier formato.
abstract class ReaderEngine {
  /// Prepara el libro en [ruta] y lo sitúa en [posicionInicial] (un
  /// localizador guardado antes). El futuro se completa cuando el documento
  /// está listo para navegar.
  Future<void> open(String ruta, {String? posicionInicial});

  /// Posición actual; null hasta que el documento está listo.
  ValueListenable<PosicionLectura?> get currentPosition;

  /// Avance total de 0 a 1.
  double get totalProgress;

  /// Va a un localizador: una posición guardada o una entrada del índice.
  Future<void> goTo(String localizador);

  /// Va a la unidad [indice] (de 1 a `total`), como hace el deslizador.
  Future<void> goToIndex(int indice);

  /// Pasa a la página siguiente (o avanza una pantalla en modo continuo).
  Future<void> nextPage();

  /// Vuelve a la página anterior.
  Future<void> previousPage();

  /// Aplica los ajustes de lectura. Cada motor usa los que tengan sentido en
  /// su formato e ignora el resto.
  Future<void> applySettings(AjustesLectura ajustes);

  /// Índice del libro, aplanado. Vacío si el libro no tiene.
  Future<List<EntradaIndice>> toc();

  ValueListenable<EstadoBusqueda> get searchState;

  /// Empieza a buscar [consulta] y va a la primera coincidencia.
  /// Una consulta vacía borra la búsqueda.
  void search(String consulta);

  Future<void> searchNext();

  Future<void> searchPrevious();

  void dispose();
}
