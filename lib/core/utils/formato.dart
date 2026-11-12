/// Tamaño de archivo legible: "512 B", "3.4 KB", "12.0 MB".
String formatearTamano(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Fecha y hora local como "05/03/2026 18:07".
String formatearFecha(DateTime fecha) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year} '
      '${dos(fecha.hour)}:${dos(fecha.minute)}';
}

const _conAcento = 'áàäâãéèëêíìïîóòöôõúùüû';
const _sinAcento = 'aaaaaeeeeiiiiooooouuuu';

/// Minúsculas y sin acentos, para que la búsqueda no dependa de ellos.
String normalizarBusqueda(String texto) {
  final salida = StringBuffer();
  for (final caracter in texto.toLowerCase().split('')) {
    final indice = _conAcento.indexOf(caracter);
    salida.write(indice < 0 ? caracter : _sinAcento[indice]);
  }
  return salida.toString();
}
