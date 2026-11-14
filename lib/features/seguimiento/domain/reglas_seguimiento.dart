// Reglas puras del seguimiento de lectura: sin base de datos ni Flutter,
// para poder probarlas directamente.
import '../../../core/database/app_database.dart';

const puntajeMinimo = 1.0;
const puntajeMaximo = 5.0;

/// Separación entre dos puntajes posibles.
const pasoPuntaje = 0.25;

/// Un puntaje va de 1 a 5 en pasos de 0,25.
bool puntajeValido(double puntaje) {
  if (puntaje.isNaN || puntaje < puntajeMinimo || puntaje > puntajeMaximo) {
    return false;
  }
  final pasos = puntaje / pasoPuntaje;
  return (pasos - pasos.round()).abs() < 1e-9;
}

/// Error de validación de un período, con el mensaje para el usuario.
class PeriodoInvalido implements Exception {
  const PeriodoInvalido(this.mensaje);

  final String mensaje;

  @override
  String toString() => 'PeriodoInvalido: $mensaje';
}

/// Motivo por el que el período no es válido, o null si lo es. Un período
/// sin [fin] está abierto (se está leyendo).
String? validarPeriodo(DateTime inicio, DateTime? fin) {
  if (fin != null && fin.isBefore(inicio)) {
    return 'La fecha de fin no puede ser anterior a la de inicio.';
  }
  return null;
}

/// Si dos períodos comparten algún momento. Uno abierto (fin null) llega
/// hasta hoy y más allá. Que uno empiece justo cuando acaba el otro no
/// cuenta como solape.
bool seSolapan(
  ({DateTime inicio, DateTime? fin}) a,
  ({DateTime inicio, DateTime? fin}) b,
) {
  final aAntesDeFinB = b.fin == null || a.inicio.isBefore(b.fin!);
  final bAntesDeFinA = a.fin == null || b.inicio.isBefore(a.fin!);
  return aAntesDeFinB && bAntesDeFinA;
}

/// Al llegar a la última página se pregunta "¿Terminaste el libro?" salvo
/// que ya esté terminado.
bool debePreguntarSiTermino(EstadoLectura? estado) =>
    estado != EstadoLectura.terminado;

/// Si el lector debe preguntar "¿Terminaste el libro?" con la posición
/// nueva: solo al *llegar* a la última página desde otra (no al abrir el
/// libro ya en ella), una vez por sesión y si no está terminado.
bool hayQuePreguntarSiTermino({
  required bool? anteriorEraFinal,
  required bool esFinal,
  required bool yaPreguntado,
  required EstadoLectura? estado,
}) =>
    esFinal &&
    anteriorEraFinal == false &&
    !yaPreguntado &&
    debePreguntarSiTermino(estado);

/// Al abrir un libro, si debe pasar a "Leyendo": solo los que están por leer
/// o sin estado, y solo con el ajuste activado.
bool pasaALeyendoAlAbrir(
  EstadoLectura? estado, {
  required bool marcarLeyendoAlAbrir,
}) =>
    marcarLeyendoAlAbrir && (estado == null || estado == EstadoLectura.porLeer);
