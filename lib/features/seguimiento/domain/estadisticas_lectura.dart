// Estadísticas de lo leído: modelos y cálculos puros. Una lectura es un
// período de lectura terminado; cuenta en el mes y el año de su fin.
import '../../../core/database/app_database.dart';

/// Qué lecturas se cuentan.
class FiltroEstadisticas {
  const FiltroEstadisticas({this.anio, this.relecturas = true});

  /// Null: todo el tiempo.
  final int? anio;

  /// Si cuentan los períodos marcados como relectura.
  final bool relecturas;

  @override
  bool operator ==(Object other) =>
      other is FiltroEstadisticas &&
      other.anio == anio &&
      other.relecturas == relecturas;

  @override
  int get hashCode => Object.hash(anio, relecturas);
}

/// Un libro terminado y su período.
class LibroLeido {
  const LibroLeido({required this.libro, required this.inicio, this.fin});

  final Libro libro;
  final DateTime inicio;
  final DateTime? fin;

  /// Días naturales que duró la lectura (los dos extremos cuentan).
  int get dias {
    final f = fin ?? inicio;
    return DateTime.utc(f.year, f.month, f.day)
            .difference(DateTime.utc(inicio.year, inicio.month, inicio.day))
            .inDays +
        1;
  }
}

class Puntajes {
  const Puntajes({
    required this.promedio,
    required this.histograma,
    required this.mejores,
  });

  /// Null si ningún libro tiene puntaje.
  final double? promedio;

  /// Libros por estrellas ([intervaloPuntaje]): 5 valores, de 1 a 5.
  final List<int> histograma;

  /// Los mejor puntuados, de mayor a menor.
  final List<Libro> mejores;
}

class CategoriaLeida {
  const CategoriaLeida({
    required this.id,
    required this.nombre,
    required this.lecturas,
    required this.porcentaje,
  });

  final int id;
  final String nombre;
  final int lecturas;

  /// De 0 a 100, sobre el total de lecturas.
  final double porcentaje;
}

class AutorLeido {
  const AutorLeido({required this.nombre, required this.libros, this.promedio});

  final String nombre;
  final int libros;
  final double? promedio;
}

class ResumenLecturas {
  const ResumenLecturas({
    required this.lecturas,
    required this.paginas,
    required this.librosConPaginas,
    required this.segundos,
    required this.rachaActual,
    required this.rachaMaxima,
    this.masLargo,
    this.masRapida,
    this.masLenta,
  });

  final int lecturas;

  /// Suma de páginas de las lecturas que las tienen ([librosConPaginas]).
  final int paginas;
  final int librosConPaginas;
  final int segundos;
  final int rachaActual;
  final int rachaMaxima;
  final Libro? masLargo;
  final LibroLeido? masRapida;
  final LibroLeido? masLenta;
}

/// Tiempo de lectura de un día o de un libro.
typedef TiempoDia = ({DateTime dia, int segundos});
typedef TiempoLibro = ({Libro libro, int segundos, int sesiones, int unidades});

class TiempoLectura {
  const TiempoLectura({
    required this.segundos,
    required this.sesiones,
    required this.unidades,
    required this.ultimosDias,
    required this.porLibro,
  });

  final int segundos;
  final int sesiones;

  /// Páginas (o ubicaciones) avanzadas en total.
  final int unidades;
  double get unidadesPorSesion => sesiones == 0 ? 0 : unidades / sesiones;

  /// Los últimos días, del más antiguo a hoy, también los días sin lectura.
  final List<TiempoDia> ultimosDias;

  /// De más a menos tiempo.
  final List<TiempoLibro> porLibro;
}

/// Estrellas enteras de un puntaje (redondeando, 4,5 cuenta como 5),
/// como índice: 0 = 1 estrella, …, 4 = 5 estrellas.
int intervaloPuntaje(double puntaje) => (puntaje + 0.5).floor().clamp(1, 5) - 1;

/// Racha de días seguidos leyendo: la que llega a hoy (o a ayer, si hoy aún
/// no se ha leído) y la más larga. [dias] sin repetir y en cualquier orden.
({int actual, int maxima}) rachas(Iterable<DateTime> dias, DateTime hoy) {
  final ordenados = {
    for (final d in dias) DateTime.utc(d.year, d.month, d.day),
  }.toList()..sort();
  var maxima = 0, seguidos = 0;
  DateTime? anterior;
  for (final dia in ordenados) {
    seguidos = anterior != null && dia.difference(anterior).inDays == 1
        ? seguidos + 1
        : 1;
    if (seguidos > maxima) maxima = seguidos;
    anterior = dia;
  }
  final hoyUtc = DateTime.utc(hoy.year, hoy.month, hoy.day);
  final viva = anterior != null && hoyUtc.difference(anterior).inDays <= 1;
  return (actual: viva ? seguidos : 0, maxima: maxima);
}

/// Cómo va la meta de [anio] a fecha de [hoy].
class RitmoMeta {
  const RitmoMeta({
    required this.esperados,
    required this.diferencia,
    required this.porMes,
  });

  /// Libros que tocaría llevar a estas alturas del año.
  final double esperados;

  /// Leídos menos esperados: positivo, adelantado; negativo, atrasado.
  final double diferencia;

  /// Libros al mes que faltan para cumplirla (contando el mes actual); 0 si
  /// ya está cumplida.
  final double porMes;
}

RitmoMeta ritmoMeta({
  required int meta,
  required int leidos,
  required int anio,
  required DateTime hoy,
}) {
  final inicio = DateTime(anio);
  final fin = DateTime(anio + 1);
  final double transcurrido;
  if (hoy.isBefore(inicio)) {
    transcurrido = 0;
  } else if (!hoy.isBefore(fin)) {
    transcurrido = 1;
  } else {
    transcurrido =
        hoy.difference(inicio).inHours / fin.difference(inicio).inHours;
  }
  final esperados = meta * transcurrido;
  final faltan = (meta - leidos).clamp(0, meta);
  final mesesRestantes = hoy.year < anio
      ? 12
      : hoy.year > anio
      ? 0
      : 13 - hoy.month;
  return RitmoMeta(
    esperados: esperados,
    diferencia: leidos - esperados,
    porMes: faltan == 0 || mesesRestantes == 0 ? 0 : faltan / mesesRestantes,
  );
}
