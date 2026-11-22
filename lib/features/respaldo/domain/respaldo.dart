// Modelo del archivo de copia de seguridad y reglas para combinar dos
// copias. Dart puro: lo usan la importación, los datos pendientes y, más
// adelante, la sincronización.
//
// Regla general: gana el cambio más reciente. Cada dato del libro lleva su
// marca (hora del último cambio, en milisegundos); los períodos y las
// anotaciones se identifican por su uuid y llevan su propia hora; un
// borrado gana a una copia que no se cambió después de borrarse.

/// Versión del formato del archivo. Subirla solo si cambia de forma
/// incompatible; los campos nuevos se añaden sin subirla.
const formatoRespaldo = 1;

/// Los datos de un archivo no son una copia de MiLector válida.
class RespaldoInvalido implements Exception {
  const RespaldoInvalido(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Nombres de los datos de un libro que el usuario puede cambiar (las
/// claves de `campos` y de `marcas`).
abstract final class CamposLibro {
  static const estado = 'estado';
  static const puntaje = 'puntaje';
  static const favorito = 'favorito';
  static const tituloPersonalizado = 'tituloPersonalizado';
  static const autorPersonalizado = 'autorPersonalizado';

  /// `{"jpeg": base64, "web": bool}` o null (sin portada propia).
  static const portada = 'portada';
  static const numeroPaginas = 'numeroPaginas';
  static const isbn = 'isbn';
  static const ajustesPropios = 'ajustesPropios';
  static const quitado = 'quitado';

  /// Nombres de las categorías del libro.
  static const categorias = 'categorias';

  /// Nombres de las colecciones (propias) en las que está.
  static const colecciones = 'colecciones';

  static const todos = [
    estado,
    puntaje,
    favorito,
    tituloPersonalizado,
    autorPersonalizado,
    portada,
    numeroPaginas,
    isbn,
    ajustesPropios,
    quitado,
    categorias,
    colecciones,
  ];
}

/// Tablas de las marcas de borrado (`Borrados.tabla`).
abstract final class TablasBorrado {
  static const periodos = 'periodos';
  static const anotaciones = 'anotaciones';
  static const colecciones = 'colecciones';
  static const metas = 'metas';
}

/// Marcas de borrado indexadas por (tabla, clave) → hora en milisegundos.
typedef MapaBorrados = Map<(String, String), int>;

/// Une dos conjuntos de marcas de borrado quedándose con la más reciente.
MapaBorrados unirBorrados(MapaBorrados a, MapaBorrados b) {
  final resultado = {...a};
  b.forEach((clave, ms) {
    final actual = resultado[clave];
    if (actual == null || ms > actual) resultado[clave] = ms;
  });
  return resultado;
}

/// Si un elemento cambiado a la hora [actualizadoMs] sigue vivo frente a
/// la marca de borrado [borradoMs] (null: nunca se borró). Si coinciden,
/// gana el borrado.
bool sigueVivo(int actualizadoMs, int? borradoMs) =>
    borradoMs == null || actualizadoMs > borradoMs;

class ProgresoRespaldo {
  const ProgresoRespaldo({
    required this.posicion,
    required this.progreso,
    required this.actualizadoMs,
  });

  final String posicion;
  final double progreso;
  final int actualizadoMs;

  Map<String, Object?> toJson() => {
    'posicion': posicion,
    'progreso': progreso,
    'actualizadoMs': actualizadoMs,
  };

  static ProgresoRespaldo fromJson(Map<String, Object?> json) =>
      ProgresoRespaldo(
        posicion: _texto(json, 'posicion'),
        progreso: _real(json, 'progreso') ?? 0,
        actualizadoMs: _entero(json, 'actualizadoMs') ?? 0,
      );
}

class PeriodoRespaldo {
  const PeriodoRespaldo({
    required this.uuid,
    required this.inicioMs,
    required this.finMs,
    required this.esRelectura,
    required this.nota,
    required this.actualizadoMs,
  });

  final String uuid;
  final int inicioMs;
  final int? finMs;
  final bool esRelectura;
  final String? nota;
  final int actualizadoMs;

  bool get abierto => finMs == null;

  Map<String, Object?> toJson() => {
    'uuid': uuid,
    'inicioMs': inicioMs,
    'finMs': finMs,
    'esRelectura': esRelectura,
    'nota': nota,
    'actualizadoMs': actualizadoMs,
  };

  static PeriodoRespaldo fromJson(Map<String, Object?> json) {
    final inicio = _entero(json, 'inicioMs') ?? _falta('inicioMs');
    final fin = _entero(json, 'finMs');
    if (fin != null && fin < inicio) {
      throw const RespaldoInvalido('Un período termina antes de empezar.');
    }
    return PeriodoRespaldo(
      uuid: _texto(json, 'uuid'),
      inicioMs: inicio,
      finMs: fin,
      esRelectura: json['esRelectura'] == true,
      nota: _textoONulo(json, 'nota'),
      actualizadoMs: _entero(json, 'actualizadoMs') ?? 0,
    );
  }
}

class AnotacionRespaldo {
  const AnotacionRespaldo({
    required this.uuid,
    required this.tipo,
    required this.localizador,
    required this.texto,
    required this.nota,
    required this.color,
    required this.creadaMs,
    required this.actualizadoMs,
  });

  final String uuid;

  /// `marcador` o `subrayado`.
  final String tipo;
  final String localizador;
  final String? texto;
  final String? nota;
  final int? color;
  final int creadaMs;
  final int actualizadoMs;

  Map<String, Object?> toJson() => {
    'uuid': uuid,
    'tipo': tipo,
    'localizador': localizador,
    'texto': texto,
    'nota': nota,
    'color': color,
    'creadaMs': creadaMs,
    'actualizadoMs': actualizadoMs,
  };

  static AnotacionRespaldo fromJson(Map<String, Object?> json) =>
      AnotacionRespaldo(
        uuid: _texto(json, 'uuid'),
        tipo: _texto(json, 'tipo'),
        localizador: _texto(json, 'localizador'),
        texto: _textoONulo(json, 'texto'),
        nota: _textoONulo(json, 'nota'),
        color: _entero(json, 'color'),
        creadaMs: _entero(json, 'creadaMs') ?? 0,
        actualizadoMs: _entero(json, 'actualizadoMs') ?? 0,
      );
}

class SesionRespaldo {
  const SesionRespaldo({
    required this.uuid,
    required this.inicioMs,
    required this.segundos,
    required this.unidades,
  });

  final String uuid;
  final int inicioMs;
  final int segundos;
  final int unidades;

  Map<String, Object?> toJson() => {
    'uuid': uuid,
    'inicioMs': inicioMs,
    'segundos': segundos,
    'unidades': unidades,
  };

  static SesionRespaldo fromJson(Map<String, Object?> json) => SesionRespaldo(
    uuid: _texto(json, 'uuid'),
    inicioMs: _entero(json, 'inicioMs') ?? _falta('inicioMs'),
    segundos: _entero(json, 'segundos') ?? 0,
    unidades: _entero(json, 'unidades') ?? 0,
  );
}

/// Todo lo del usuario sobre un libro. El libro se reconoce por [hash]
/// (el hash parcial del archivo); [ruta], [nombreArchivo] y [titulo] solo
/// sirven para mostrarlo y para emparejarlo en el mismo dispositivo.
class LibroRespaldo {
  const LibroRespaldo({
    required this.hash,
    required this.ruta,
    required this.nombreArchivo,
    required this.titulo,
    required this.campos,
    required this.marcas,
    required this.ultimaLecturaMs,
    required this.progreso,
    required this.periodos,
    required this.anotaciones,
    required this.sesiones,
  });

  final String hash;
  final String? ruta;
  final String? nombreArchivo;
  final String titulo;

  /// Valor de cada dato de [CamposLibro.todos].
  final Map<String, Object?> campos;

  /// Hora del último cambio de cada dato; sin marca = 0.
  final Map<String, int> marcas;
  final int? ultimaLecturaMs;
  final ProgresoRespaldo? progreso;
  final List<PeriodoRespaldo> periodos;
  final List<AnotacionRespaldo> anotaciones;
  final List<SesionRespaldo> sesiones;

  int marca(String campo) => marcas[campo] ?? 0;

  Map<String, Object?> toJson() => {
    'hash': hash,
    'ruta': ruta,
    'nombreArchivo': nombreArchivo,
    'titulo': titulo,
    'campos': campos,
    'marcas': marcas,
    'ultimaLecturaMs': ultimaLecturaMs,
    'progreso': progreso?.toJson(),
    'periodos': [for (final p in periodos) p.toJson()],
    'anotaciones': [for (final a in anotaciones) a.toJson()],
    'sesiones': [for (final s in sesiones) s.toJson()],
  };

  static LibroRespaldo fromJson(Map<String, Object?> json) {
    final campos = _mapa(json, 'campos');
    final marcas = <String, int>{};
    _mapa(json, 'marcas').forEach((clave, valor) {
      if (valor is num) marcas[clave] = valor.toInt();
    });
    return LibroRespaldo(
      hash: _texto(json, 'hash'),
      ruta: _textoONulo(json, 'ruta'),
      nombreArchivo: _textoONulo(json, 'nombreArchivo'),
      titulo: _textoONulo(json, 'titulo') ?? '',
      campos: {
        for (final campo in CamposLibro.todos)
          campo: _validarCampo(campo, campos[campo]),
      },
      marcas: marcas,
      ultimaLecturaMs: _entero(json, 'ultimaLecturaMs'),
      progreso: json['progreso'] == null
          ? null
          : ProgresoRespaldo.fromJson(_mapa(json, 'progreso')),
      periodos: _lista(json, 'periodos', PeriodoRespaldo.fromJson),
      anotaciones: _lista(json, 'anotaciones', AnotacionRespaldo.fromJson),
      sesiones: _lista(json, 'sesiones', SesionRespaldo.fromJson),
    );
  }
}

/// Comprueba el tipo de un dato del libro; si no cuadra, se toma como
/// vacío (la marca seguirá decidiendo).
Object? _validarCampo(String campo, Object? valor) {
  switch (campo) {
    case CamposLibro.favorito || CamposLibro.quitado:
      return valor == true;
    case CamposLibro.puntaje:
      return valor is num && valor >= 1 && valor <= 5 ? valor.toDouble() : null;
    case CamposLibro.numeroPaginas:
      return valor is num && valor > 0 ? valor.toInt() : null;
    case CamposLibro.categorias || CamposLibro.colecciones:
      return valor is List
          ? [
              for (final nombre in valor)
                if (nombre is String && nombre.trim().isNotEmpty) nombre,
            ]
          : <String>[];
    case CamposLibro.portada:
      return valor is Map && valor['jpeg'] is String
          ? {'jpeg': valor['jpeg'], 'web': valor['web'] == true}
          : null;
    default:
      return valor is String ? valor : null;
  }
}

class ColeccionRespaldo {
  const ColeccionRespaldo({required this.nombre, required this.creadaMs});

  final String nombre;
  final int creadaMs;

  Map<String, Object?> toJson() => {'nombre': nombre, 'creadaMs': creadaMs};

  static ColeccionRespaldo fromJson(Map<String, Object?> json) =>
      ColeccionRespaldo(
        nombre: _texto(json, 'nombre'),
        creadaMs: _entero(json, 'creadaMs') ?? 0,
      );
}

class CategoriaRespaldo {
  const CategoriaRespaldo({required this.nombre, required this.origen});

  final String nombre;

  /// `manual`, `openlibrary` o `googlebooks`.
  final String origen;

  Map<String, Object?> toJson() => {'nombre': nombre, 'origen': origen};

  static CategoriaRespaldo fromJson(Map<String, Object?> json) =>
      CategoriaRespaldo(
        nombre: _texto(json, 'nombre'),
        origen: _textoONulo(json, 'origen') ?? 'manual',
      );
}

class MetaRespaldo {
  const MetaRespaldo({
    required this.anio,
    required this.meta,
    required this.actualizadoMs,
  });

  final int anio;
  final int meta;
  final int actualizadoMs;

  Map<String, Object?> toJson() => {
    'anio': anio,
    'meta': meta,
    'actualizadoMs': actualizadoMs,
  };

  static MetaRespaldo fromJson(Map<String, Object?> json) {
    final meta = _entero(json, 'meta') ?? 0;
    if (meta <= 0) throw const RespaldoInvalido('Una meta anual no es válida.');
    return MetaRespaldo(
      anio: _entero(json, 'anio') ?? _falta('anio'),
      meta: meta,
      actualizadoMs: _entero(json, 'actualizadoMs') ?? 0,
    );
  }
}

/// Una copia de seguridad completa.
class Respaldo {
  const Respaldo({
    required this.creadoMs,
    required this.libros,
    required this.colecciones,
    required this.categorias,
    required this.metas,
    required this.borrados,
    required this.ajustes,
  });

  final int creadoMs;
  final List<LibroRespaldo> libros;
  final List<ColeccionRespaldo> colecciones;
  final List<CategoriaRespaldo> categorias;
  final List<MetaRespaldo> metas;
  final MapaBorrados borrados;

  /// Preferencias de apariencia, biblioteca y lectura (clave → valor).
  final Map<String, String> ajustes;

  Map<String, Object?> toJson() => {
    'app': 'MiLector',
    'formato': formatoRespaldo,
    'creadoMs': creadoMs,
    'libros': [for (final l in libros) l.toJson()],
    'colecciones': [for (final c in colecciones) c.toJson()],
    'categorias': [for (final c in categorias) c.toJson()],
    'metas': [for (final m in metas) m.toJson()],
    'borrados': [
      for (final MapEntry(key: (tabla, clave), value: ms) in borrados.entries)
        {'tabla': tabla, 'clave': clave, 'borradoMs': ms},
    ],
    'ajustes': ajustes,
  };

  /// Lanza [RespaldoInvalido] si [json] no es una copia de MiLector que esta
  /// versión entienda.
  static Respaldo fromJson(Object? json) {
    if (json is! Map || json['app'] != 'MiLector') {
      throw const RespaldoInvalido(
        'El archivo no es una copia de seguridad de MiLector.',
      );
    }
    final datos = json.cast<String, Object?>();
    final formato = _entero(datos, 'formato');
    if (formato == null || formato > formatoRespaldo) {
      throw const RespaldoInvalido(
        'La copia es de una versión más nueva de MiLector. Actualiza la app '
        'para importarla.',
      );
    }
    final borrados = <(String, String), int>{};
    for (final b in _lista(datos, 'borrados', (m) => m)) {
      final ms = _entero(b, 'borradoMs');
      if (ms != null) borrados[(_texto(b, 'tabla'), _texto(b, 'clave'))] = ms;
    }
    final ajustes = <String, String>{};
    _mapa(datos, 'ajustes').forEach((clave, valor) {
      if (valor is String) ajustes[clave] = valor;
    });
    return Respaldo(
      creadoMs: _entero(datos, 'creadoMs') ?? 0,
      libros: _lista(datos, 'libros', LibroRespaldo.fromJson),
      colecciones: _lista(datos, 'colecciones', ColeccionRespaldo.fromJson),
      categorias: _lista(datos, 'categorias', CategoriaRespaldo.fromJson),
      metas: _lista(datos, 'metas', MetaRespaldo.fromJson),
      borrados: borrados,
      ajustes: ajustes,
    );
  }
}

// ---------------------------------------------------------------------------
// Combinar

/// Si el dato entrante (cambiado a la hora [entrante]) sustituye al local
/// (cambiado a la hora [local]).
bool _ganaEntrante(int entrante, int local, bool empateGanaEntrante) =>
    empateGanaEntrante ? entrante >= local : entrante > local;

/// Combina dos versiones de los datos del mismo libro. [local] es la que
/// ya hay en el dispositivo: aporta ruta y título y gana los empates, salvo
/// con [empateGanaEntrante] (la sincronización da la razón a la nube para
/// que todos los dispositivos lleguen al mismo resultado).
/// [borrados] son las marcas de borrado de los dos lados ya unidas.
LibroRespaldo combinarLibro(
  LibroRespaldo local,
  LibroRespaldo entrante,
  MapaBorrados borrados, {
  bool empateGanaEntrante = false,
}) {
  bool gana(int entrante, int local) =>
      _ganaEntrante(entrante, local, empateGanaEntrante);

  final campos = <String, Object?>{};
  final marcas = <String, int>{};
  for (final campo in CamposLibro.todos) {
    final ganaEntrante = gana(entrante.marca(campo), local.marca(campo));
    final origen = ganaEntrante ? entrante : local;
    campos[campo] = origen.campos[campo];
    if (origen.marcas.containsKey(campo)) marcas[campo] = origen.marca(campo);
  }

  final ultimaLectura = switch ((
    local.ultimaLecturaMs,
    entrante.ultimaLecturaMs,
  )) {
    (final a?, final b?) => a >= b ? a : b,
    (final a, final b) => a ?? b,
  };

  final progreso = switch ((local.progreso, entrante.progreso)) {
    (final a?, final b?) => gana(b.actualizadoMs, a.actualizadoMs) ? b : a,
    (final a, final b) => a ?? b,
  };

  final periodos = _combinarPorUuid(
    local.periodos,
    entrante.periodos,
    uuid: (p) => p.uuid,
    actualizado: (p) => p.actualizadoMs,
    borrado: (p) => borrados[(TablasBorrado.periodos, p.uuid)],
    gana: gana,
  );

  final anotaciones = _combinarPorUuid(
    local.anotaciones,
    entrante.anotaciones,
    uuid: (a) => a.uuid,
    actualizado: (a) => a.actualizadoMs,
    borrado: (a) => borrados[(TablasBorrado.anotaciones, a.uuid)],
    gana: gana,
  );

  // Una sesión solo crece mientras se lee: la copia con más segundos es
  // la más reciente.
  final sesiones = <String, SesionRespaldo>{
    for (final s in local.sesiones) s.uuid: s,
  };
  for (final s in entrante.sesiones) {
    final actual = sesiones[s.uuid];
    if (actual == null || gana(s.segundos, actual.segundos)) {
      sesiones[s.uuid] = s;
    }
  }

  return LibroRespaldo(
    hash: local.hash,
    ruta: local.ruta ?? entrante.ruta,
    nombreArchivo: local.nombreArchivo ?? entrante.nombreArchivo,
    titulo: local.titulo.isNotEmpty ? local.titulo : entrante.titulo,
    campos: campos,
    marcas: marcas,
    ultimaLecturaMs: ultimaLectura,
    progreso: progreso,
    periodos: _unSoloPeriodoAbierto(periodos),
    anotaciones: anotaciones,
    sesiones: sesiones.values.toList(),
  );
}

/// Une dos listas por uuid: de cada elemento queda la copia cambiada más
/// recientemente (el empate lo decide [gana]) y desaparece si su borrado es
/// posterior.
List<T> _combinarPorUuid<T>(
  List<T> local,
  List<T> entrante, {
  required String Function(T) uuid,
  required int Function(T) actualizado,
  required int? Function(T) borrado,
  required bool Function(int entrante, int local) gana,
}) {
  final porUuid = <String, T>{for (final e in local) uuid(e): e};
  for (final e in entrante) {
    final actual = porUuid[uuid(e)];
    if (actual == null || gana(actualizado(e), actualizado(actual))) {
      porUuid[uuid(e)] = e;
    }
  }
  return [
    for (final e in porUuid.values)
      if (sigueVivo(actualizado(e), borrado(e))) e,
  ];
}

/// Un libro solo puede tener un período en curso (lo exige la base de
/// datos). Si al combinar quedan varios, son la misma lectura empezada en
/// dos dispositivos: se queda el que empezó antes (si empezaron a la vez,
/// el de menor uuid, para que el resultado no dependa del orden).
List<PeriodoRespaldo> _unSoloPeriodoAbierto(List<PeriodoRespaldo> periodos) {
  final abiertos = periodos.where((p) => p.abierto).toList()
    ..sort((a, b) {
      final porInicio = a.inicioMs.compareTo(b.inicioMs);
      return porInicio != 0 ? porInicio : a.uuid.compareTo(b.uuid);
    });
  if (abiertos.length <= 1) return periodos;
  final descartados = abiertos.skip(1).map((p) => p.uuid).toSet();
  return [
    for (final p in periodos)
      if (!descartados.contains(p.uuid)) p,
  ];
}

/// Une los catálogos de colecciones por la clave del nombre ([clave]); una
/// colección borrada después de crearse desaparece.
List<ColeccionRespaldo> combinarColecciones(
  List<ColeccionRespaldo> local,
  List<ColeccionRespaldo> entrante,
  MapaBorrados borrados,
  String Function(String nombre) clave,
) {
  final porClave = <String, ColeccionRespaldo>{
    for (final c in local) clave(c.nombre): c,
  };
  for (final c in entrante) {
    porClave.putIfAbsent(clave(c.nombre), () => c);
  }
  return [
    for (final MapEntry(key: k, value: c) in porClave.entries)
      if (sigueVivo(c.creadaMs, borrados[(TablasBorrado.colecciones, k)])) c,
  ];
}

/// Une las metas anuales: gana la cambiada más recientemente (en empate,
/// la local, salvo con [empateGanaEntrante]) y desaparece la que se quitó
/// después.
List<MetaRespaldo> combinarMetas(
  List<MetaRespaldo> local,
  List<MetaRespaldo> entrante,
  MapaBorrados borrados, {
  bool empateGanaEntrante = false,
}) {
  final porAnio = <int, MetaRespaldo>{for (final m in local) m.anio: m};
  for (final m in entrante) {
    final actual = porAnio[m.anio];
    if (actual == null ||
        _ganaEntrante(
          m.actualizadoMs,
          actual.actualizadoMs,
          empateGanaEntrante,
        )) {
      porAnio[m.anio] = m;
    }
  }
  return [
    for (final m in porAnio.values)
      if (sigueVivo(
        m.actualizadoMs,
        borrados[(TablasBorrado.metas, '${m.anio}')],
      ))
        m,
  ];
}

// ---------------------------------------------------------------------------
// Lectura del JSON

Never _falta(String clave) =>
    throw RespaldoInvalido('Falta el dato "$clave" en la copia.');

String _texto(Map<String, Object?> json, String clave) {
  final valor = json[clave];
  if (valor is String && valor.isNotEmpty) return valor;
  _falta(clave);
}

String? _textoONulo(Map<String, Object?> json, String clave) {
  final valor = json[clave];
  return valor is String ? valor : null;
}

int? _entero(Map<String, Object?> json, String clave) {
  final valor = json[clave];
  return valor is num ? valor.toInt() : null;
}

double? _real(Map<String, Object?> json, String clave) {
  final valor = json[clave];
  return valor is num ? valor.toDouble() : null;
}

Map<String, Object?> _mapa(Map<String, Object?> json, String clave) {
  final valor = json[clave];
  return valor is Map ? valor.cast<String, Object?>() : const {};
}

List<T> _lista<T>(
  Map<String, Object?> json,
  String clave,
  T Function(Map<String, Object?>) leer,
) {
  final valor = json[clave];
  if (valor == null) return const [];
  if (valor is! List) _falta(clave);
  return [
    for (final elemento in valor)
      if (elemento is Map) leer(elemento.cast<String, Object?>()),
  ];
}
