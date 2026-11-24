/// Traducción al español con epub-translator-api (Dart puro).
///
/// El servidor guarda cada traducción en `jobs/{jobId}` (Firestore) y la app la
/// sigue en tiempo real. Aquí están el modelo de ese documento, la estimación
/// que devuelve `GET /v1/estimate` y los mensajes en español de cada error.
library;

/// Tamaño máximo de un EPUB (MAX_EPUB_BYTES del servidor y `storage.rules`).
const tamanoMaximoTraduccion = 100 * 1024 * 1024;

/// Etapas de una traducción, en el orden en que ocurren.
enum EtapaTraduccion {
  enCola('queued', 'En cola'),
  leyendo('parsing', 'Leyendo el libro'),
  traduciendo('translating', 'Traduciendo'),
  revisando('reviewing', 'Revisando con Claude'),
  empaquetando('packaging', 'Empaquetando'),
  validando('validating', 'Validando'),
  listo('done', 'Listo'),
  fallido('failed', 'No se pudo traducir');

  const EtapaTraduccion(this.clave, this.etiqueta);

  /// El valor de `status` en el documento.
  final String clave;
  final String etiqueta;

  static EtapaTraduccion desdeClave(String? clave) =>
      values.firstWhere((etapa) => etapa.clave == clave, orElse: () => enCola);

  bool get terminal => this == listo || this == fallido;
}

/// Una traducción tal como la ve la app (documento `jobs/{jobId}`).
class TrabajoTraduccion {
  const TrabajoTraduccion({
    required this.id,
    required this.etapa,
    this.progreso = 0,
    this.paso = '',
    this.motor = 'google',
    this.revision = false,
    this.error,
    this.codigoError,
    this.avisos = const [],
    this.rutaSalida,
    this.cancelacionPedida = false,
  });

  factory TrabajoTraduccion.desdeDocumento(
    String id,
    Map<String, Object?> datos,
  ) {
    final progreso = datos['progress'];
    return TrabajoTraduccion(
      id: id,
      etapa: EtapaTraduccion.desdeClave(datos['status'] as String?),
      progreso: progreso is num ? progreso.round().clamp(0, 100) : 0,
      paso: datos['step'] as String? ?? '',
      motor: datos['engine'] as String? ?? 'google',
      revision: datos['review'] == true,
      error: datos['error'] as String?,
      codigoError: datos['errorCode'] as String?,
      avisos: [
        for (final aviso in datos['warnings'] as List<Object?>? ?? const [])
          if (aviso is String) aviso,
      ],
      rutaSalida: datos['outputPath'] as String?,
      cancelacionPedida: datos['cancelRequested'] == true,
    );
  }

  final String id;
  final EtapaTraduccion etapa;

  /// 0–100.
  final int progreso;

  /// Qué está haciendo ahora el servidor, en español ("Traduciendo con
  /// Google (3/12)").
  final String paso;

  /// "google" o "haiku".
  final String motor;

  /// Si se revisa con Claude después de Google.
  final bool revision;

  /// Mensaje del servidor si falló.
  final String? error;
  final String? codigoError;

  /// Avisos del resultado (segmentos sin traducir, revisión omitida…).
  final List<String> avisos;

  /// `translated/{uid}/{jobId}.epub` cuando terminó bien.
  final String? rutaSalida;

  final bool cancelacionPedida;

  bool get terminado => etapa.terminal;
  bool get cancelado => codigoError == codigoCancelado;

  /// Se entregó la traducción de Google sin la revisión de Claude (sin saldo).
  bool get sinRevision => avisos.any(esAvisoSinRevision);

  /// El resto de avisos (sin el de la revisión omitida).
  List<String> get otrosAvisos => [
    for (final aviso in avisos)
      if (!esAvisoSinRevision(aviso)) aviso,
  ];

  /// Qué decir al usuario si falló.
  String? get mensajeError => etapa == EtapaTraduccion.fallido
      ? mensajeDeError(codigoError, error)
      : null;

  /// Etapas que recorre este trabajo, para mostrarlas en orden (sin revisión
  /// no hay etapa "Revisando").
  List<EtapaTraduccion> get recorrido => [
    for (final etapa in EtapaTraduccion.values)
      if (etapa != EtapaTraduccion.fallido &&
          (etapa != EtapaTraduccion.revisando || revision))
        etapa,
  ];
}

const codigoCancelado = 'JOB_CANCELLED';

/// Qué significa una lectura de `jobs/{jobId}`: el trabajo; null si hay que
/// seguir esperando; o [ErrorTraduccion] si el servidor confirma que no existe.
///
/// Con la red lenta, Firestore no espera más de 10 s al servidor: entrega una
/// lectura "de la caché" ([deCache]) que, sin caché, viene vacía. Eso no
/// prueba que el trabajo no exista (pasó en un móvil con el DNS lento).
TrabajoTraduccion? interpretarLectura(
  String id,
  Map<String, Object?>? datos, {
  required bool deCache,
}) {
  if (datos != null) return TrabajoTraduccion.desdeDocumento(id, datos);
  if (deCache) return null;
  throw ErrorTraduccion.delServidor('JOB_NOT_FOUND', null);
}

/// El aviso con que el servidor marca un libro entregado sin la revisión de
/// Claude (`REVIEW_SKIPPED_NO_CREDIT` en el backend).
bool esAvisoSinRevision(String aviso) =>
    aviso.startsWith('La revisión con Claude se omitió');

/// Respuesta de `GET /v1/estimate`.
class Estimacion {
  const Estimacion({
    required this.caracteres,
    required this.segmentos,
    required this.motor,
    required this.revision,
    required this.tramoRestante,
    required this.costoUsd,
  });

  factory Estimacion.desdeJson(Map<String, Object?> json) {
    final costo = json['cost_usd'];
    final total = costo is Map ? costo['total'] : null;
    return Estimacion(
      caracteres: (json['characters'] as num?)?.toInt() ?? 0,
      segmentos: (json['segments'] as num?)?.toInt() ?? 0,
      motor: json['engine'] as String? ?? 'google',
      revision: json['review'] == true,
      tramoRestante: (json['freeTierRemaining'] as num?)?.toInt() ?? 0,
      costoUsd: total is num ? total.toDouble() : 0,
    );
  }

  /// Caracteres que se envían al motor (texto, etiquetas y espacios).
  final int caracteres;
  final int segmentos;
  final String motor;
  final bool revision;

  /// Caracteres de Google gratis que quedan este mes.
  final int tramoRestante;

  /// Costo total estimado en dólares (Google dentro del tramo gratis: 0).
  final double costoUsd;
}

/// Nombre del motor para el usuario.
String nombreMotor(String motor) =>
    motor == 'haiku' ? 'Claude (Haiku)' : 'Google Translate';

/// "Gratis", "Menos de 1 centavo" o "≈ US$ 0,04".
String textoCosto(double usd) {
  if (usd <= 0) return 'Gratis';
  if (usd < 0.01) return 'Menos de 1 centavo de dólar';
  return '≈ US\$ ${usd.toStringAsFixed(2).replaceAll('.', ',')}';
}

/// 165270 → "165.270".
String conMiles(int numero) {
  final digitos = numero.abs().toString();
  final grupos = <String>[];
  for (var fin = digitos.length; fin > 0; fin -= 3) {
    grupos.insert(0, digitos.substring(fin - 3 < 0 ? 0 : fin - 3, fin));
  }
  return '${numero < 0 ? '-' : ''}${grupos.join('.')}';
}

/// Algo impidió traducir. [mensaje] se muestra tal cual.
class ErrorTraduccion implements Exception {
  const ErrorTraduccion(this.codigo, this.mensaje);

  /// Error devuelto por el servidor: el mensaje propio del [codigo] o, si no
  /// se conoce, el del servidor.
  factory ErrorTraduccion.delServidor(String? codigo, String? mensaje) =>
      ErrorTraduccion(
        codigo ?? 'INTERNAL_ERROR',
        mensajeDeError(codigo, mensaje),
      );

  static const sinRed = ErrorTraduccion(codigoSinRed, _mensajeSinRed);
  static const sinSesion = ErrorTraduccion(
    'UNAUTHENTICATED',
    _mensajeSinSesion,
  );

  final String codigo;
  final String mensaje;

  @override
  String toString() => 'ErrorTraduccion($codigo): $mensaje';
}

/// Códigos propios de la app (los demás son del servidor).
const codigoSinRed = 'SIN_RED';
const codigoArchivoGrande = 'ARCHIVO_GRANDE';
const codigoFormato = 'FORMATO_NO_EPUB';

const _mensajeSinRed =
    'Sin conexión. Revisa tu red e inténtalo de nuevo. Si la traducción ya '
    'estaba en marcha, sigue en el servidor y se retomará sola.';
const _mensajeSinSesion =
    'Para traducir hay que iniciar sesión con Google en Ajustes › Cuenta y '
    'sincronización.';

/// Mensaje en español para cada código de error del servidor o de la app.
String mensajeDeError(String? codigo, String? delServidor) => switch (codigo) {
  'EPUB_DRM_PROTECTED' =>
    'Este libro tiene DRM (protección anticopia) y no se puede traducir.',
  codigoArchivoGrande || 'EPUB_TOO_LARGE' =>
    'El libro es demasiado grande para traducirlo: el máximo es 100 MB.',
  'LLM_CREDITS_EXHAUSTED' =>
    'Ahora no se puede traducir con Claude: la cuenta del traductor no tiene '
        'saldo. Inténtalo más adelante; lo ya traducido se aprovecha.',
  'GOOGLE_QUOTA_EXCEEDED' =>
    'Se alcanzó el límite diario de traducción con Google. Inténtalo mañana; '
        'lo ya traducido se aprovecha.',
  'TOO_MANY_JOBS' =>
    'Ya tienes dos traducciones en curso. Espera a que termine alguna.',
  'UNAUTHENTICATED' => _mensajeSinSesion,
  'EPUB_INVALID' ||
  'EPUB_UNSAFE_PATH' => 'El archivo no es un EPUB válido o está dañado.',
  codigoFormato => 'Solo se pueden traducir libros EPUB.',
  'FILE_NOT_FOUND' ||
  'JOB_NOT_FOUND' => 'El servidor no encontró el libro. Vuelve a intentarlo.',
  'SERVICE_UNAVAILABLE' =>
    'El servicio de traducción no responde. Inténtalo en unos minutos.',
  codigoCancelado => 'Traducción cancelada.',
  codigoSinRed => _mensajeSinRed,
  _ => delServidor ?? 'No se pudo traducir el libro.',
};
