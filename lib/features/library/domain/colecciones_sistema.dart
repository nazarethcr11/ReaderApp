// Colecciones del sistema: siempre existen, no se pueden borrar ni
// renombrar y su contenido sale del estado y del favorito de cada libro (no
// son listas manuales). Dart puro.
import '../../../core/utils/formato.dart';

enum ColeccionSistema {
  leyendo('Leyendo'),
  porLeer('Por leer'),
  terminados('Terminados'),
  favoritos('Favoritos');

  const ColeccionSistema(this.nombre);

  final String nombre;

  /// La del sistema que se llama [nombre] (sin distinguir mayúsculas), o
  /// null.
  static ColeccionSistema? conNombre(String nombre) {
    final clave = claveNombre(nombre);
    for (final coleccion in values) {
      if (claveNombre(coleccion.nombre) == clave) return coleccion;
    }
    return null;
  }
}

/// Se intentó crear una colección con el nombre de una del sistema.
class NombreColeccionReservado implements Exception {
  const NombreColeccionReservado(this.coleccion);

  final ColeccionSistema coleccion;

  String get mensaje =>
      '«${coleccion.nombre}» es una colección del sistema. Elige otro nombre.';

  @override
  String toString() => 'NombreColeccionReservado: ${coleccion.nombre}';
}
