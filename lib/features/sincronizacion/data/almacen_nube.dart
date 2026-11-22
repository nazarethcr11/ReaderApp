import '../../respaldo/domain/respaldo.dart';

/// Lo que cambió en la nube desde la última vez.
class CambiosNube {
  const CambiosNube({
    required this.libros,
    required this.catalogo,
    required this.servidorMs,
  });

  /// Libros escritos en la nube después de la hora pedida.
  final List<LibroRespaldo> libros;

  /// El catálogo (colecciones, categorías, metas y borrados), o null si aún
  /// no existe.
  final Respaldo? catalogo;

  /// La hora del servidor del cambio más reciente visto (o la pedida, si no
  /// hubo ninguno): la próxima lectura empieza ahí.
  final int servidorMs;
}

/// Los datos de un usuario en la nube. Firestore en la app
/// (`NubeFirestore`); una versión en memoria en los tests.
abstract interface class AlmacenNube {
  /// Libros escritos después de [desdeMs] (hora del servidor; 0 = todos) y
  /// el catálogo.
  Future<CambiosNube> leerCambios({required int desdeMs});

  /// Combina [local] con lo que haya en la nube (ver `combinarParaSubir`)
  /// y lo guarda de forma atómica. Devuelve lo que quedó en la nube.
  Future<LibroRespaldo> subirLibro(LibroRespaldo local, MapaBorrados borrados);

  /// Lo mismo para el catálogo (ver `combinarCatalogos`).
  Future<Respaldo> subirCatalogo(Respaldo local);
}

/// No hay conexión o el servidor no responde. Se reintenta más tarde.
class SinConexionNube implements Exception {
  const SinConexionNube();
}
