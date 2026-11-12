/// Rutas de navegación de la app.
abstract final class Rutas {
  static const biblioteca = '/biblioteca';
  static const recientes = '/recientes';
  static const colecciones = '/colecciones';
  static const ajustes = '/ajustes';

  static const onboarding = '/bienvenida';
  static const permisoDenegado = '/permiso-denegado';

  /// Archivo recibido por "Abrir con…". Necesita un `ArchivoRecibido` en `extra`.
  static const archivoRecibido = '/archivo-recibido';
}
