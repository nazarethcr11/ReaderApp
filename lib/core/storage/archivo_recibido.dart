/// Archivo que otra app entregó a MiLector mediante "Abrir con…".
class ArchivoRecibido {
  const ArchivoRecibido({
    required this.uri,
    required this.nombre,
    this.ruta,
    this.mime,
    this.tamano,
  });

  /// Construye el archivo a partir del mapa que envía el código nativo.
  factory ArchivoRecibido.desdeMapa(Map<Object?, Object?> mapa) {
    return ArchivoRecibido(
      uri: mapa['uri']! as String,
      nombre: mapa['nombre'] as String? ?? 'Archivo sin nombre',
      ruta: mapa['ruta'] as String?,
      mime: mapa['mime'] as String?,
      tamano: (mapa['tamano'] as num?)?.toInt(),
    );
  }

  /// URI original (content:// o file://).
  final String uri;

  final String nombre;

  /// Ruta en el sistema de archivos; nula si el proveedor solo da una URI.
  final String? ruta;

  final String? mime;

  /// Tamaño en bytes, si se conoce.
  final int? tamano;
}

/// Carpeta elegida con el selector del sistema (SAF).
class CarpetaElegida {
  const CarpetaElegida({required this.uri, required this.nombre});

  final String uri;
  final String nombre;
}
