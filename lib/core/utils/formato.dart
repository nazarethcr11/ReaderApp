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

/// Solo la fecha: "05/03/2026".
String formatearDia(DateTime fecha) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year}';
}

/// Duración legible: "menos de 1 min", "12 min", "2 h 05 min".
String formatearDuracion(int segundos) {
  final minutos = segundos ~/ 60;
  if (minutos < 1) return 'menos de 1 min';
  if (minutos < 60) return '$minutos min';
  return '${minutos ~/ 60} h ${(minutos % 60).toString().padLeft(2, '0')} min';
}

const _conAcento = 'áàäâãéèëêíìïîóòöôõúùüû';
const _sinAcento = 'aaaaaeeeeiiiiooooouuuu';

/// Clave que hace único un nombre puesto por el usuario (colecciones,
/// categorías): sin espacios sobrantes y en minúsculas, también las letras
/// acentuadas y la ñ. Los acentos se conservan: "Etica" y "Ética" son
/// distintos.
String claveNombre(String nombre) =>
    nombre.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// Minúsculas y sin acentos, para que la búsqueda no dependa de ellos.
String normalizarBusqueda(String texto) {
  final salida = StringBuffer();
  for (final caracter in texto.toLowerCase().split('')) {
    final indice = _conAcento.indexOf(caracter);
    salida.write(indice < 0 ? caracter : _sinAcento[indice]);
  }
  return salida.toString();
}
