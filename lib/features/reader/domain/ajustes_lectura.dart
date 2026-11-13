import 'dart:convert';

/// Temas de color del lector, independientes del tema de la app.
enum TemaLectura {
  claro('Claro', 0xFFFDFCFA, 0xFF1F1F1F),
  sepia('Sepia', 0xFFF4ECD8, 0xFF5B4636),
  oscuro('Oscuro', 0xFF1E1E1E, 0xFFD0D0D0),
  negro('Negro', 0xFF000000, 0xFFB8B8B8),

  /// Usa los colores elegidos por el usuario (ver [AjustesLectura]).
  personalizado('Propio', 0xFFFDF6E3, 0xFF3B3A36);

  const TemaLectura(this.etiqueta, this.fondo, this.texto);

  final String etiqueta;

  /// Colores ARGB de fondo y de texto.
  final int fondo;
  final int texto;
}

enum AnimacionPagina {
  deslizar('Deslizar'),
  fundido('Fundido'),
  ninguna('Ninguna');

  const AnimacionPagina(this.etiqueta);

  final String etiqueta;
}

/// Archivo de una familia tipográfica (un peso y estilo).
class ArchivoFuente {
  const ArchivoFuente(
    this.archivo, {
    this.peso = 'normal',
    this.estilo = 'normal',
  });

  final String archivo;

  /// Valor CSS de `font-weight`; un rango (`200 900`) en fuentes variables.
  final String peso;

  /// Valor CSS de `font-style`.
  final String estilo;
}

/// Fuente que se puede elegir para leer.
class FuenteLectura {
  const FuenteLectura(this.id, this.nombre, this.archivos);

  /// Valor de [AjustesLectura.fuente] que respeta la fuente del propio libro.
  static const delLibro = 'libro';

  /// Prefijo del id de una fuente cargada por el usuario; le sigue el nombre
  /// del archivo, p. ej. `propia:MiFuente.ttf`.
  static const prefijoPropia = 'propia:';

  /// Fuentes empaquetadas en `assets/fuentes/` (todas con licencia OFL).
  static const incluidas = [
    FuenteLectura('serif', 'Literata', [
      ArchivoFuente('Literata.ttf', peso: '200 900'),
      ArchivoFuente('Literata-Italic.ttf', peso: '200 900', estilo: 'italic'),
    ]),
    FuenteLectura('sans', 'Atkinson Hyperlegible', [
      ArchivoFuente('AtkinsonHyperlegible-Regular.ttf'),
      ArchivoFuente('AtkinsonHyperlegible-Bold.ttf', peso: 'bold'),
      ArchivoFuente('AtkinsonHyperlegible-Italic.ttf', estilo: 'italic'),
    ]),
    FuenteLectura('dislexia', 'OpenDyslexic', [
      ArchivoFuente('OpenDyslexic-Regular.otf'),
      ArchivoFuente('OpenDyslexic-Bold.otf', peso: 'bold'),
      ArchivoFuente('OpenDyslexic-Italic.otf', estilo: 'italic'),
    ]),
  ];

  final String id;
  final String nombre;
  final List<ArchivoFuente> archivos;
}

/// Todo lo que el usuario puede personalizar de la lectura.
///
/// Se guarda como JSON: una copia global en preferencias y, si el usuario lo
/// pide, otra propia de cada libro. Los motores aplican lo que tenga sentido
/// para su formato (un PDF ignora la tipografía).
class AjustesLectura {
  const AjustesLectura({
    this.tamanoFuente = 18,
    this.interlineado = 1.5,
    this.margen = 5,
    this.justificar = true,
    this.sangria = 1,
    this.espaciadoParrafos = 0.3,
    this.fuente = FuenteLectura.delLibro,
    this.tema = TemaLectura.claro,
    this.fondoPropio = 0xFFFDF6E3,
    this.textoPropio = 0xFF3B3A36,
    this.brillo,
    this.luzCalida = 0,
    this.animacion = AnimacionPagina.deslizar,
    this.verHora = true,
    this.verBateria = true,
    this.verPagina = true,
    this.verPorcentajeCapitulo = false,
    this.verTiempoCapitulo = false,
    this.pantallaEncendida = true,
  });

  /// Lee los ajustes guardados; con un texto nulo o dañado devuelve los
  /// valores por defecto.
  factory AjustesLectura.desdeTexto(String? texto) {
    if (texto == null) return const AjustesLectura();
    try {
      final m = jsonDecode(texto) as Map<String, dynamic>;
      const base = AjustesLectura();
      double numero(String clave, double porDefecto) =>
          (m[clave] as num?)?.toDouble() ?? porDefecto;
      bool logico(String clave, bool porDefecto) =>
          m[clave] as bool? ?? porDefecto;
      return AjustesLectura(
        tamanoFuente: numero('tamanoFuente', base.tamanoFuente),
        interlineado: numero('interlineado', base.interlineado),
        margen: numero('margen', base.margen),
        justificar: logico('justificar', base.justificar),
        sangria: numero('sangria', base.sangria),
        espaciadoParrafos: numero('espaciadoParrafos', base.espaciadoParrafos),
        fuente: m['fuente'] as String? ?? base.fuente,
        tema: TemaLectura.values.asNameMap()[m['tema']] ?? base.tema,
        fondoPropio: (m['fondoPropio'] as num?)?.toInt() ?? base.fondoPropio,
        textoPropio: (m['textoPropio'] as num?)?.toInt() ?? base.textoPropio,
        brillo: (m['brillo'] as num?)?.toDouble(),
        luzCalida: numero('luzCalida', base.luzCalida),
        animacion:
            AnimacionPagina.values.asNameMap()[m['animacion']] ??
            base.animacion,
        verHora: logico('verHora', base.verHora),
        verBateria: logico('verBateria', base.verBateria),
        verPagina: logico('verPagina', base.verPagina),
        verPorcentajeCapitulo: logico(
          'verPorcentajeCapitulo',
          base.verPorcentajeCapitulo,
        ),
        verTiempoCapitulo: logico('verTiempoCapitulo', base.verTiempoCapitulo),
        pantallaEncendida: logico('pantallaEncendida', base.pantallaEncendida),
      );
    } on FormatException {
      return const AjustesLectura();
    } on TypeError {
      return const AjustesLectura();
    }
  }

  /// Tamaño de letra en píxeles.
  final double tamanoFuente;

  /// Altura de línea, como múltiplo del tamaño de letra.
  final double interlineado;

  /// Margen lateral, en porcentaje del ancho de la pantalla.
  final double margen;

  /// Texto justificado (true) o alineado a la izquierda (false).
  final bool justificar;

  /// Sangría de la primera línea de cada párrafo, en "em".
  final double sangria;

  /// Separación entre párrafos, en "em".
  final double espaciadoParrafos;

  /// [FuenteLectura.delLibro], el id de una fuente incluida o
  /// `propia:<archivo>`.
  final String fuente;

  final TemaLectura tema;

  /// Colores ARGB del tema [TemaLectura.personalizado].
  final int fondoPropio;
  final int textoPropio;

  /// Brillo de la pantalla de 0 a 1; null deja el del sistema.
  final double? brillo;

  /// Intensidad del filtro de luz cálida, de 0 (apagado) a 1.
  final double luzCalida;

  final AnimacionPagina animacion;

  // Qué muestra la barra de estado del lector.
  final bool verHora;
  final bool verBateria;
  final bool verPagina;
  final bool verPorcentajeCapitulo;
  final bool verTiempoCapitulo;

  /// Mantener la pantalla encendida mientras se lee.
  final bool pantallaEncendida;

  /// Color ARGB de fondo según el tema.
  int get colorFondo =>
      tema == TemaLectura.personalizado ? fondoPropio : tema.fondo;

  /// Color ARGB del texto según el tema.
  int get colorTexto =>
      tema == TemaLectura.personalizado ? textoPropio : tema.texto;

  /// El fondo es oscuro (sirve para invertir los colores de un PDF).
  bool get esOscuro {
    final c = colorFondo;
    final r = (c >> 16) & 0xFF, g = (c >> 8) & 0xFF, b = c & 0xFF;
    return (r * 299 + g * 587 + b * 114) / 1000 < 110;
  }

  bool get muestraBarraEstado =>
      verHora ||
      verBateria ||
      verPagina ||
      verPorcentajeCapitulo ||
      verTiempoCapitulo;

  static const _sinCambio = Object();

  AjustesLectura copiarCon({
    double? tamanoFuente,
    double? interlineado,
    double? margen,
    bool? justificar,
    double? sangria,
    double? espaciadoParrafos,
    String? fuente,
    TemaLectura? tema,
    int? fondoPropio,
    int? textoPropio,
    Object? brillo = _sinCambio,
    double? luzCalida,
    AnimacionPagina? animacion,
    bool? verHora,
    bool? verBateria,
    bool? verPagina,
    bool? verPorcentajeCapitulo,
    bool? verTiempoCapitulo,
    bool? pantallaEncendida,
  }) {
    return AjustesLectura(
      tamanoFuente: tamanoFuente ?? this.tamanoFuente,
      interlineado: interlineado ?? this.interlineado,
      margen: margen ?? this.margen,
      justificar: justificar ?? this.justificar,
      sangria: sangria ?? this.sangria,
      espaciadoParrafos: espaciadoParrafos ?? this.espaciadoParrafos,
      fuente: fuente ?? this.fuente,
      tema: tema ?? this.tema,
      fondoPropio: fondoPropio ?? this.fondoPropio,
      textoPropio: textoPropio ?? this.textoPropio,
      brillo: identical(brillo, _sinCambio) ? this.brillo : brillo as double?,
      luzCalida: luzCalida ?? this.luzCalida,
      animacion: animacion ?? this.animacion,
      verHora: verHora ?? this.verHora,
      verBateria: verBateria ?? this.verBateria,
      verPagina: verPagina ?? this.verPagina,
      verPorcentajeCapitulo:
          verPorcentajeCapitulo ?? this.verPorcentajeCapitulo,
      verTiempoCapitulo: verTiempoCapitulo ?? this.verTiempoCapitulo,
      pantallaEncendida: pantallaEncendida ?? this.pantallaEncendida,
    );
  }

  String aTexto() => jsonEncode({
    'tamanoFuente': tamanoFuente,
    'interlineado': interlineado,
    'margen': margen,
    'justificar': justificar,
    'sangria': sangria,
    'espaciadoParrafos': espaciadoParrafos,
    'fuente': fuente,
    'tema': tema.name,
    'fondoPropio': fondoPropio,
    'textoPropio': textoPropio,
    'brillo': brillo,
    'luzCalida': luzCalida,
    'animacion': animacion.name,
    'verHora': verHora,
    'verBateria': verBateria,
    'verPagina': verPagina,
    'verPorcentajeCapitulo': verPorcentajeCapitulo,
    'verTiempoCapitulo': verTiempoCapitulo,
    'pantallaEncendida': pantallaEncendida,
  });
}
