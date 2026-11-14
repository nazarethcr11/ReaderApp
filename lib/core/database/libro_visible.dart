import 'app_database.dart';

/// Lo que se muestra de un libro: lo que el usuario corrigió a mano y, si no
/// corrigió nada, lo que se leyó del archivo. Toda la app (listas, búsqueda,
/// orden, lector, estadísticas…) debe usar esto en vez de `titulo`, `autor`
/// y `rutaPortada`.
extension LibroVisible on Libro {
  String get tituloVisible => _conTexto(tituloPersonalizado) ?? titulo;

  String? get autorVisible => _conTexto(autorPersonalizado) ?? autor;

  String? get portadaVisible =>
      _conTexto(rutaPortadaPersonalizada) ?? rutaPortada;
}

/// Un texto vacío o con solo espacios cuenta como no personalizado.
String? _conTexto(String? valor) {
  final limpio = valor?.trim();
  return limpio == null || limpio.isEmpty ? null : limpio;
}
