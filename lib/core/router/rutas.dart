/// Rutas de navegación de la app.
abstract final class Rutas {
  static const biblioteca = '/biblioteca';
  static const recientes = '/recientes';
  static const colecciones = '/colecciones';
  static const ajustes = '/ajustes';

  static const onboarding = '/bienvenida';
  static const permisoDenegado = '/permiso-denegado';

  /// Estadísticas de lectura (subruta de [ajustes]).
  static const estadisticas = '$ajustes/estadisticas';

  /// Libros cuyo archivo ya no se encuentra (subruta de [ajustes]).
  static const noDisponibles = '$ajustes/no-disponibles';

  /// Lector de un libro de la biblioteca.
  static const lectorPatron = '/reader/:id';
  static String lector(int libroId) => '/reader/$libroId';

  /// Libros de una colección (subruta de [colecciones]).
  static String coleccion(int coleccionId) => '$colecciones/$coleccionId';

  /// Colección del sistema por el nombre de su valor (`leyendo`,
  /// `porLeer`…). Va como texto porque `core` no importa de las features.
  static String coleccionSistema(String tipo) => '$colecciones/sistema/$tipo';

  /// Archivo recibido por "Abrir con…". Necesita un `ArchivoRecibido` en `extra`.
  static const archivoRecibido = '/archivo-recibido';
}
