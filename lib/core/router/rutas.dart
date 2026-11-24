/// Rutas de navegación de la app.
abstract final class Rutas {
  static const biblioteca = '/biblioteca';
  static const estadisticas = '/estadisticas';
  static const colecciones = '/colecciones';
  static const ajustes = '/ajustes';

  static const onboarding = '/bienvenida';
  static const permisoDenegado = '/permiso-denegado';

  /// Libros cuyo archivo ya no se encuentra (subruta de [ajustes]).
  static const noDisponibles = '$ajustes/no-disponibles';

  /// Exportar e importar la copia de seguridad (subruta de [ajustes]).
  static const respaldo = '$ajustes/respaldo';

  /// Cuenta de Google y sincronización (subruta de [ajustes]).
  static const sincronizacion = '$ajustes/sincronizacion';

  /// Traducciones lanzadas desde el dispositivo (subruta de [ajustes]).
  static const traducciones = '$ajustes/traducciones';

  /// Enviar un libro a traducir al español: subida, estimación y confirmación.
  static const traducirPatron = '/traducir/:id';
  static String traducir(int libroId) => '/traducir/$libroId';

  /// Progreso de una traducción.
  static const traduccionPatron = '/traduccion/:jobId';
  static String traduccion(String jobId) =>
      '/traduccion/${Uri.encodeComponent(jobId)}';

  /// Ficha de un libro: portada, datos, seguimiento y acciones. Con
  /// [desdeLector] "Abrir" vuelve al lector en vez de abrir otro.
  static const libroPatron = '/libro/:id';
  static String libro(int libroId, {bool desdeLector = false}) =>
      '/libro/$libroId${desdeLector ? '?desde=lector' : ''}';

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
