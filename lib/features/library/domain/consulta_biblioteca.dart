// Qué libros pide la Biblioteca a la base de datos y cómo se describen los
// filtros. Dart puro: lo usan el repositorio (data) y la pantalla
// (presentation).
import '../../../core/formats/formato_libro.dart';

enum OrdenBiblioteca {
  nombre('Nombre'),
  autor('Autor'),
  fechaAnadida('Fecha añadida'),
  ultimoLeido('Último leído'),
  tamano('Tamaño');

  const OrdenBiblioteca(this.etiqueta);

  final String etiqueta;
}

/// Fecha por la que se filtra.
enum CampoFecha {
  anadido('Fecha añadido'),

  /// Fecha de modificación del archivo.
  modificado('Fecha de modificación'),

  /// Los libros que nunca se han abierto no tienen esta fecha.
  ultimoAbierto('Último abierto');

  const CampoFecha(this.etiqueta);

  final String etiqueta;
}

/// Rango de días completos, los dos extremos incluidos. Solo cuenta la
/// fecha (en hora local), no la hora.
class RangoDias {
  RangoDias(DateTime inicio, DateTime fin)
    : inicio = _dia(inicio),
      fin = _dia(fin) {
    if (this.fin.isBefore(this.inicio)) {
      throw ArgumentError('El fin del rango es anterior al inicio.');
    }
  }

  final DateTime inicio;
  final DateTime fin;

  /// Primer instante fuera del rango: la medianoche que sigue a [fin].
  DateTime get finExclusivo => DateTime(fin.year, fin.month, fin.day + 1);

  @override
  bool operator ==(Object other) =>
      other is RangoDias && other.inicio == inicio && other.fin == fin;

  @override
  int get hashCode => Object.hash(inicio, fin);

  @override
  String toString() => 'RangoDias($inicio, $fin)';
}

DateTime _dia(DateTime fecha) => DateTime(fecha.year, fecha.month, fecha.day);

/// Rangos rápidos. Se recalculan cada día: "Últimos 7 días" sigue siendo
/// eso aunque la app pase la noche abierta.
enum AtajoFecha {
  ultimos7('Últimos 7 días'),
  ultimos30('Últimos 30 días'),
  esteAnio('Este año');

  const AtajoFecha(this.etiqueta);

  final String etiqueta;

  /// Rango del atajo visto desde [hoy] (hoy incluido).
  RangoDias rango(DateTime hoy) => switch (this) {
    AtajoFecha.ultimos7 => RangoDias(
      DateTime(hoy.year, hoy.month, hoy.day - 6),
      hoy,
    ),
    AtajoFecha.ultimos30 => RangoDias(
      DateTime(hoy.year, hoy.month, hoy.day - 29),
      hoy,
    ),
    AtajoFecha.esteAnio => RangoDias(DateTime(hoy.year), hoy),
  };
}

/// Filtro de fechas: un atajo o un rango elegido en el calendario (uno de
/// los dos).
class FiltroFechas {
  FiltroFechas({this.campo = CampoFecha.anadido, this.atajo, this.rango}) {
    if ((atajo == null) == (rango == null)) {
      throw ArgumentError('Hace falta un atajo o un rango, no los dos.');
    }
  }

  final CampoFecha campo;
  final AtajoFecha? atajo;
  final RangoDias? rango;

  RangoDias rangoEn(DateTime hoy) => rango ?? atajo!.rango(hoy);

  @override
  bool operator ==(Object other) =>
      other is FiltroFechas &&
      other.campo == campo &&
      other.atajo == atajo &&
      other.rango == rango;

  @override
  int get hashCode => Object.hash(campo, atajo, rango);
}

/// Todo lo que decide qué libros devuelve la consulta y en qué orden. Las
/// condiciones se combinan con AND.
class ConsultaBiblioteca {
  const ConsultaBiblioteca({
    this.formatos = const {},
    this.campoFecha = CampoFecha.anadido,
    this.rango,
    this.busqueda = '',
    this.orden = OrdenBiblioteca.nombre,
  });

  /// Vacío: todos los formatos.
  final Set<FormatoLibro> formatos;

  final CampoFecha campoFecha;

  /// Null: sin límite de fechas.
  final RangoDias? rango;

  /// Texto tal como lo escribe el usuario; el repositorio lo normaliza.
  final String busqueda;

  final OrdenBiblioteca orden;

  @override
  bool operator ==(Object other) =>
      other is ConsultaBiblioteca &&
      other.formatos.length == formatos.length &&
      other.formatos.containsAll(formatos) &&
      other.campoFecha == campoFecha &&
      other.rango == rango &&
      other.busqueda == busqueda &&
      other.orden == orden;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(formatos),
    campoFecha,
    rango,
    busqueda,
    orden,
  );
}

const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String _mes(int mes) => _meses[mes - 1];

String _mesMayuscula(int mes) {
  final nombre = _mes(mes);
  return nombre[0].toUpperCase() + nombre.substring(1);
}

/// Rango legible y corto: "2026", "Mar 2026", "Ene–Mar 2026",
/// "5 ene – 20 mar 2026"…
String describirRango(RangoDias rango) {
  final inicio = rango.inicio, fin = rango.fin;
  final mismoAnio = inicio.year == fin.year;
  final ultimoDiaDelMes = DateTime(fin.year, fin.month + 1, 0).day;

  // Meses completos: se nombran solo los meses.
  if (inicio.day == 1 && fin.day == ultimoDiaDelMes) {
    if (mismoAnio && inicio.month == 1 && fin.month == 12) {
      return '${inicio.year}';
    }
    final desde = _mesMayuscula(inicio.month);
    final hasta = _mesMayuscula(fin.month);
    if (!mismoAnio) return '$desde ${inicio.year}–$hasta ${fin.year}';
    if (inicio.month == fin.month) return '$desde ${inicio.year}';
    return '$desde–$hasta ${inicio.year}';
  }

  String dia(DateTime fecha, {bool conAnio = true}) =>
      '${fecha.day} ${_mes(fecha.month)}${conAnio ? ' ${fecha.year}' : ''}';
  if (inicio == fin) return dia(inicio);
  if (mismoAnio) return '${dia(inicio, conAnio: false)} – ${dia(fin)}';
  return '${dia(inicio)} – ${dia(fin)}';
}

/// Texto del filtro de fechas en la línea de filtros activos. Con la fecha
/// por defecto (añadido) no se nombra el campo.
String describirFechas(FiltroFechas fechas) {
  final atajo = fechas.atajo;
  final texto = atajo != null ? atajo.etiqueta : describirRango(fechas.rango!);
  return switch (fechas.campo) {
    CampoFecha.anadido => texto,
    CampoFecha.modificado => 'Modificado: $texto',
    CampoFecha.ultimoAbierto => 'Abierto: $texto',
  };
}
