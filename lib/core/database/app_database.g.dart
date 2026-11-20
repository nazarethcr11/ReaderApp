// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LibrosTable extends Libros with TableInfo<$LibrosTable, Libro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibrosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _rutaMeta = const VerificationMeta('ruta');
  @override
  late final GeneratedColumn<String> ruta = GeneratedColumn<String>(
    'ruta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _carpetaMeta = const VerificationMeta(
    'carpeta',
  );
  @override
  late final GeneratedColumn<String> carpeta = GeneratedColumn<String>(
    'carpeta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreArchivoMeta = const VerificationMeta(
    'nombreArchivo',
  );
  @override
  late final GeneratedColumn<String> nombreArchivo = GeneratedColumn<String>(
    'nombre_archivo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FormatoLibro, String> formato =
      GeneratedColumn<String>(
        'formato',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FormatoLibro>($LibrosTable.$converterformato);
  static const VerificationMeta _tamanoMeta = const VerificationMeta('tamano');
  @override
  late final GeneratedColumn<int> tamano = GeneratedColumn<int>(
    'tamano',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modificadoMsMeta = const VerificationMeta(
    'modificadoMs',
  );
  @override
  late final GeneratedColumn<int> modificadoMs = GeneratedColumn<int>(
    'modificado_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashParcialMeta = const VerificationMeta(
    'hashParcial',
  );
  @override
  late final GeneratedColumn<String> hashParcial = GeneratedColumn<String>(
    'hash_parcial',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autorMeta = const VerificationMeta('autor');
  @override
  late final GeneratedColumn<String> autor = GeneratedColumn<String>(
    'autor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rutaPortadaMeta = const VerificationMeta(
    'rutaPortada',
  );
  @override
  late final GeneratedColumn<String> rutaPortada = GeneratedColumn<String>(
    'ruta_portada',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _portadaPendienteMeta = const VerificationMeta(
    'portadaPendiente',
  );
  @override
  late final GeneratedColumn<bool> portadaPendiente = GeneratedColumn<bool>(
    'portada_pendiente',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("portada_pendiente" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _anadidoEnMeta = const VerificationMeta(
    'anadidoEn',
  );
  @override
  late final GeneratedColumn<DateTime> anadidoEn = GeneratedColumn<DateTime>(
    'anadido_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _ultimaLecturaMeta = const VerificationMeta(
    'ultimaLectura',
  );
  @override
  late final GeneratedColumn<DateTime> ultimaLectura =
      GeneratedColumn<DateTime>(
        'ultima_lectura',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ajustesPropiosMeta = const VerificationMeta(
    'ajustesPropios',
  );
  @override
  late final GeneratedColumn<String> ajustesPropios = GeneratedColumn<String>(
    'ajustes_propios',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstadoLectura?, String> estado =
      GeneratedColumn<String>(
        'estado',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<EstadoLectura?>($LibrosTable.$converterestadon);
  static const VerificationMeta _puntajeMeta = const VerificationMeta(
    'puntaje',
  );
  @override
  late final GeneratedColumn<double> puntaje = GeneratedColumn<double>(
    'puntaje',
    aliasedName,
    true,
    check: () => ComparableExpr(puntaje).isBetweenValues(1, 5),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tituloPersonalizadoMeta =
      const VerificationMeta('tituloPersonalizado');
  @override
  late final GeneratedColumn<String> tituloPersonalizado =
      GeneratedColumn<String>(
        'titulo_personalizado',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _autorPersonalizadoMeta =
      const VerificationMeta('autorPersonalizado');
  @override
  late final GeneratedColumn<String> autorPersonalizado =
      GeneratedColumn<String>(
        'autor_personalizado',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _rutaPortadaPersonalizadaMeta =
      const VerificationMeta('rutaPortadaPersonalizada');
  @override
  late final GeneratedColumn<String> rutaPortadaPersonalizada =
      GeneratedColumn<String>(
        'ruta_portada_personalizada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _numeroPaginasMeta = const VerificationMeta(
    'numeroPaginas',
  );
  @override
  late final GeneratedColumn<int> numeroPaginas = GeneratedColumn<int>(
    'numero_paginas',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isbnMeta = const VerificationMeta('isbn');
  @override
  late final GeneratedColumn<String> isbn = GeneratedColumn<String>(
    'isbn',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoritoMeta = const VerificationMeta(
    'favorito',
  );
  @override
  late final GeneratedColumn<bool> favorito = GeneratedColumn<bool>(
    'favorito',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorito" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _quitadoMeta = const VerificationMeta(
    'quitado',
  );
  @override
  late final GeneratedColumn<bool> quitado = GeneratedColumn<bool>(
    'quitado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("quitado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noDisponibleDesdeMeta = const VerificationMeta(
    'noDisponibleDesde',
  );
  @override
  late final GeneratedColumn<DateTime> noDisponibleDesde =
      GeneratedColumn<DateTime>(
        'no_disponible_desde',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _marcasMeta = const VerificationMeta('marcas');
  @override
  late final GeneratedColumn<String> marcas = GeneratedColumn<String>(
    'marcas',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ruta,
    carpeta,
    nombreArchivo,
    formato,
    tamano,
    modificadoMs,
    hashParcial,
    titulo,
    autor,
    rutaPortada,
    portadaPendiente,
    anadidoEn,
    ultimaLectura,
    ajustesPropios,
    estado,
    puntaje,
    tituloPersonalizado,
    autorPersonalizado,
    rutaPortadaPersonalizada,
    numeroPaginas,
    isbn,
    favorito,
    quitado,
    noDisponibleDesde,
    marcas,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'libros';
  @override
  VerificationContext validateIntegrity(
    Insertable<Libro> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ruta')) {
      context.handle(
        _rutaMeta,
        ruta.isAcceptableOrUnknown(data['ruta']!, _rutaMeta),
      );
    } else if (isInserting) {
      context.missing(_rutaMeta);
    }
    if (data.containsKey('carpeta')) {
      context.handle(
        _carpetaMeta,
        carpeta.isAcceptableOrUnknown(data['carpeta']!, _carpetaMeta),
      );
    } else if (isInserting) {
      context.missing(_carpetaMeta);
    }
    if (data.containsKey('nombre_archivo')) {
      context.handle(
        _nombreArchivoMeta,
        nombreArchivo.isAcceptableOrUnknown(
          data['nombre_archivo']!,
          _nombreArchivoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreArchivoMeta);
    }
    if (data.containsKey('tamano')) {
      context.handle(
        _tamanoMeta,
        tamano.isAcceptableOrUnknown(data['tamano']!, _tamanoMeta),
      );
    } else if (isInserting) {
      context.missing(_tamanoMeta);
    }
    if (data.containsKey('modificado_ms')) {
      context.handle(
        _modificadoMsMeta,
        modificadoMs.isAcceptableOrUnknown(
          data['modificado_ms']!,
          _modificadoMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modificadoMsMeta);
    }
    if (data.containsKey('hash_parcial')) {
      context.handle(
        _hashParcialMeta,
        hashParcial.isAcceptableOrUnknown(
          data['hash_parcial']!,
          _hashParcialMeta,
        ),
      );
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('autor')) {
      context.handle(
        _autorMeta,
        autor.isAcceptableOrUnknown(data['autor']!, _autorMeta),
      );
    }
    if (data.containsKey('ruta_portada')) {
      context.handle(
        _rutaPortadaMeta,
        rutaPortada.isAcceptableOrUnknown(
          data['ruta_portada']!,
          _rutaPortadaMeta,
        ),
      );
    }
    if (data.containsKey('portada_pendiente')) {
      context.handle(
        _portadaPendienteMeta,
        portadaPendiente.isAcceptableOrUnknown(
          data['portada_pendiente']!,
          _portadaPendienteMeta,
        ),
      );
    }
    if (data.containsKey('anadido_en')) {
      context.handle(
        _anadidoEnMeta,
        anadidoEn.isAcceptableOrUnknown(data['anadido_en']!, _anadidoEnMeta),
      );
    }
    if (data.containsKey('ultima_lectura')) {
      context.handle(
        _ultimaLecturaMeta,
        ultimaLectura.isAcceptableOrUnknown(
          data['ultima_lectura']!,
          _ultimaLecturaMeta,
        ),
      );
    }
    if (data.containsKey('ajustes_propios')) {
      context.handle(
        _ajustesPropiosMeta,
        ajustesPropios.isAcceptableOrUnknown(
          data['ajustes_propios']!,
          _ajustesPropiosMeta,
        ),
      );
    }
    if (data.containsKey('puntaje')) {
      context.handle(
        _puntajeMeta,
        puntaje.isAcceptableOrUnknown(data['puntaje']!, _puntajeMeta),
      );
    }
    if (data.containsKey('titulo_personalizado')) {
      context.handle(
        _tituloPersonalizadoMeta,
        tituloPersonalizado.isAcceptableOrUnknown(
          data['titulo_personalizado']!,
          _tituloPersonalizadoMeta,
        ),
      );
    }
    if (data.containsKey('autor_personalizado')) {
      context.handle(
        _autorPersonalizadoMeta,
        autorPersonalizado.isAcceptableOrUnknown(
          data['autor_personalizado']!,
          _autorPersonalizadoMeta,
        ),
      );
    }
    if (data.containsKey('ruta_portada_personalizada')) {
      context.handle(
        _rutaPortadaPersonalizadaMeta,
        rutaPortadaPersonalizada.isAcceptableOrUnknown(
          data['ruta_portada_personalizada']!,
          _rutaPortadaPersonalizadaMeta,
        ),
      );
    }
    if (data.containsKey('numero_paginas')) {
      context.handle(
        _numeroPaginasMeta,
        numeroPaginas.isAcceptableOrUnknown(
          data['numero_paginas']!,
          _numeroPaginasMeta,
        ),
      );
    }
    if (data.containsKey('isbn')) {
      context.handle(
        _isbnMeta,
        isbn.isAcceptableOrUnknown(data['isbn']!, _isbnMeta),
      );
    }
    if (data.containsKey('favorito')) {
      context.handle(
        _favoritoMeta,
        favorito.isAcceptableOrUnknown(data['favorito']!, _favoritoMeta),
      );
    }
    if (data.containsKey('quitado')) {
      context.handle(
        _quitadoMeta,
        quitado.isAcceptableOrUnknown(data['quitado']!, _quitadoMeta),
      );
    }
    if (data.containsKey('no_disponible_desde')) {
      context.handle(
        _noDisponibleDesdeMeta,
        noDisponibleDesde.isAcceptableOrUnknown(
          data['no_disponible_desde']!,
          _noDisponibleDesdeMeta,
        ),
      );
    }
    if (data.containsKey('marcas')) {
      context.handle(
        _marcasMeta,
        marcas.isAcceptableOrUnknown(data['marcas']!, _marcasMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Libro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Libro(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ruta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta'],
      )!,
      carpeta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carpeta'],
      )!,
      nombreArchivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_archivo'],
      )!,
      formato: $LibrosTable.$converterformato.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}formato'],
        )!,
      ),
      tamano: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tamano'],
      )!,
      modificadoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modificado_ms'],
      )!,
      hashParcial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash_parcial'],
      ),
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      autor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor'],
      ),
      rutaPortada: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta_portada'],
      ),
      portadaPendiente: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}portada_pendiente'],
      )!,
      anadidoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}anadido_en'],
      )!,
      ultimaLectura: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_lectura'],
      ),
      ajustesPropios: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ajustes_propios'],
      ),
      estado: $LibrosTable.$converterestadon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estado'],
        ),
      ),
      puntaje: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}puntaje'],
      ),
      tituloPersonalizado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo_personalizado'],
      ),
      autorPersonalizado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor_personalizado'],
      ),
      rutaPortadaPersonalizada: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta_portada_personalizada'],
      ),
      numeroPaginas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero_paginas'],
      ),
      isbn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isbn'],
      ),
      favorito: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorito'],
      )!,
      quitado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quitado'],
      )!,
      noDisponibleDesde: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}no_disponible_desde'],
      ),
      marcas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marcas'],
      )!,
    );
  }

  @override
  $LibrosTable createAlias(String alias) {
    return $LibrosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FormatoLibro, String, String> $converterformato =
      const EnumNameConverter<FormatoLibro>(FormatoLibro.values);
  static JsonTypeConverter2<EstadoLectura, String, String> $converterestado =
      const EnumNameConverter<EstadoLectura>(EstadoLectura.values);
  static JsonTypeConverter2<EstadoLectura?, String?, String?>
  $converterestadon = JsonTypeConverter2.asNullable($converterestado);
}

class Libro extends DataClass implements Insertable<Libro> {
  final int id;

  /// Ruta absoluta del archivo.
  final String ruta;

  /// Carpeta que contiene el archivo (para la sección "Por carpeta").
  final String carpeta;
  final String nombreArchivo;

  /// Formato real, validado con los primeros bytes cuando es posible.
  final FormatoLibro formato;
  final int tamano;

  /// Fecha de modificación en milisegundos. Junto con [tamano] decide si un
  /// archivo cambió desde el último escaneo.
  final int modificadoMs;

  /// SHA-1 de los primeros y últimos 64 KB más el tamaño. Dos libros con el
  /// mismo valor se consideran duplicados.
  final String? hashParcial;
  final String titulo;
  final String? autor;

  /// Miniatura JPEG en la caché de portadas.
  final String? rutaPortada;

  /// PDF cuya portada aún no se ha generado (se hace fuera del Isolate).
  final bool portadaPendiente;
  final DateTime anadidoEn;

  /// Última vez que se abrió o cerró el lector. No se actualiza con cada
  /// cambio de página (eso va en [ProgresoLectura]) para no recalcular la
  /// biblioteca mientras se lee.
  final DateTime? ultimaLectura;

  /// Ajustes de lectura propios de este libro, en JSON. Null: usa los
  /// globales.
  final String? ajustesPropios;

  /// Null: sin estado (los libros recién encontrados). Los cambios pasan por
  /// `ServicioEstadoLectura`, que mantiene los períodos de lectura.
  final EstadoLectura? estado;

  /// Valoración de 1 a 5 en pasos de 0,25 (los pasos los valida el
  /// servicio); null si no tiene.
  final double? puntaje;

  /// Datos que el usuario corrige a mano. Tienen prioridad sobre los
  /// leídos del archivo (ver `LibroVisible`); el escáner nunca los toca.
  final String? tituloPersonalizado;
  final String? autorPersonalizado;
  final String? rutaPortadaPersonalizada;
  final int? numeroPaginas;
  final String? isbn;
  final bool favorito;

  /// El usuario lo quitó de la biblioteca sin borrar el archivo. La fila se
  /// conserva para que el siguiente escaneo no lo vuelva a añadir.
  final bool quitado;

  /// Desde cuándo el escáner no encuentra el archivo en su ruta. Null si está
  /// disponible. A diferencia de [quitado], no lo decide el usuario: la fila
  /// (con su historial) se conserva y se reactiva si el archivo reaparece.
  final DateTime? noDisponibleDesde;

  /// Cuándo cambió por última vez cada dato del usuario, en JSON
  /// (`{"estado": 1763600000000, …}`, milisegundos). Lo mantienen los
  /// disparadores de `disparadores.drift`; el respaldo y la sincronización
  /// lo usan para que gane el cambio más reciente de cada campo. Un campo
  /// sin marca cuenta como 0 (más antiguo que cualquier cambio).
  final String marcas;
  const Libro({
    required this.id,
    required this.ruta,
    required this.carpeta,
    required this.nombreArchivo,
    required this.formato,
    required this.tamano,
    required this.modificadoMs,
    this.hashParcial,
    required this.titulo,
    this.autor,
    this.rutaPortada,
    required this.portadaPendiente,
    required this.anadidoEn,
    this.ultimaLectura,
    this.ajustesPropios,
    this.estado,
    this.puntaje,
    this.tituloPersonalizado,
    this.autorPersonalizado,
    this.rutaPortadaPersonalizada,
    this.numeroPaginas,
    this.isbn,
    required this.favorito,
    required this.quitado,
    this.noDisponibleDesde,
    required this.marcas,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ruta'] = Variable<String>(ruta);
    map['carpeta'] = Variable<String>(carpeta);
    map['nombre_archivo'] = Variable<String>(nombreArchivo);
    {
      map['formato'] = Variable<String>(
        $LibrosTable.$converterformato.toSql(formato),
      );
    }
    map['tamano'] = Variable<int>(tamano);
    map['modificado_ms'] = Variable<int>(modificadoMs);
    if (!nullToAbsent || hashParcial != null) {
      map['hash_parcial'] = Variable<String>(hashParcial);
    }
    map['titulo'] = Variable<String>(titulo);
    if (!nullToAbsent || autor != null) {
      map['autor'] = Variable<String>(autor);
    }
    if (!nullToAbsent || rutaPortada != null) {
      map['ruta_portada'] = Variable<String>(rutaPortada);
    }
    map['portada_pendiente'] = Variable<bool>(portadaPendiente);
    map['anadido_en'] = Variable<DateTime>(anadidoEn);
    if (!nullToAbsent || ultimaLectura != null) {
      map['ultima_lectura'] = Variable<DateTime>(ultimaLectura);
    }
    if (!nullToAbsent || ajustesPropios != null) {
      map['ajustes_propios'] = Variable<String>(ajustesPropios);
    }
    if (!nullToAbsent || estado != null) {
      map['estado'] = Variable<String>(
        $LibrosTable.$converterestadon.toSql(estado),
      );
    }
    if (!nullToAbsent || puntaje != null) {
      map['puntaje'] = Variable<double>(puntaje);
    }
    if (!nullToAbsent || tituloPersonalizado != null) {
      map['titulo_personalizado'] = Variable<String>(tituloPersonalizado);
    }
    if (!nullToAbsent || autorPersonalizado != null) {
      map['autor_personalizado'] = Variable<String>(autorPersonalizado);
    }
    if (!nullToAbsent || rutaPortadaPersonalizada != null) {
      map['ruta_portada_personalizada'] = Variable<String>(
        rutaPortadaPersonalizada,
      );
    }
    if (!nullToAbsent || numeroPaginas != null) {
      map['numero_paginas'] = Variable<int>(numeroPaginas);
    }
    if (!nullToAbsent || isbn != null) {
      map['isbn'] = Variable<String>(isbn);
    }
    map['favorito'] = Variable<bool>(favorito);
    map['quitado'] = Variable<bool>(quitado);
    if (!nullToAbsent || noDisponibleDesde != null) {
      map['no_disponible_desde'] = Variable<DateTime>(noDisponibleDesde);
    }
    map['marcas'] = Variable<String>(marcas);
    return map;
  }

  LibrosCompanion toCompanion(bool nullToAbsent) {
    return LibrosCompanion(
      id: Value(id),
      ruta: Value(ruta),
      carpeta: Value(carpeta),
      nombreArchivo: Value(nombreArchivo),
      formato: Value(formato),
      tamano: Value(tamano),
      modificadoMs: Value(modificadoMs),
      hashParcial: hashParcial == null && nullToAbsent
          ? const Value.absent()
          : Value(hashParcial),
      titulo: Value(titulo),
      autor: autor == null && nullToAbsent
          ? const Value.absent()
          : Value(autor),
      rutaPortada: rutaPortada == null && nullToAbsent
          ? const Value.absent()
          : Value(rutaPortada),
      portadaPendiente: Value(portadaPendiente),
      anadidoEn: Value(anadidoEn),
      ultimaLectura: ultimaLectura == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaLectura),
      ajustesPropios: ajustesPropios == null && nullToAbsent
          ? const Value.absent()
          : Value(ajustesPropios),
      estado: estado == null && nullToAbsent
          ? const Value.absent()
          : Value(estado),
      puntaje: puntaje == null && nullToAbsent
          ? const Value.absent()
          : Value(puntaje),
      tituloPersonalizado: tituloPersonalizado == null && nullToAbsent
          ? const Value.absent()
          : Value(tituloPersonalizado),
      autorPersonalizado: autorPersonalizado == null && nullToAbsent
          ? const Value.absent()
          : Value(autorPersonalizado),
      rutaPortadaPersonalizada: rutaPortadaPersonalizada == null && nullToAbsent
          ? const Value.absent()
          : Value(rutaPortadaPersonalizada),
      numeroPaginas: numeroPaginas == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroPaginas),
      isbn: isbn == null && nullToAbsent ? const Value.absent() : Value(isbn),
      favorito: Value(favorito),
      quitado: Value(quitado),
      noDisponibleDesde: noDisponibleDesde == null && nullToAbsent
          ? const Value.absent()
          : Value(noDisponibleDesde),
      marcas: Value(marcas),
    );
  }

  factory Libro.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Libro(
      id: serializer.fromJson<int>(json['id']),
      ruta: serializer.fromJson<String>(json['ruta']),
      carpeta: serializer.fromJson<String>(json['carpeta']),
      nombreArchivo: serializer.fromJson<String>(json['nombreArchivo']),
      formato: $LibrosTable.$converterformato.fromJson(
        serializer.fromJson<String>(json['formato']),
      ),
      tamano: serializer.fromJson<int>(json['tamano']),
      modificadoMs: serializer.fromJson<int>(json['modificadoMs']),
      hashParcial: serializer.fromJson<String?>(json['hashParcial']),
      titulo: serializer.fromJson<String>(json['titulo']),
      autor: serializer.fromJson<String?>(json['autor']),
      rutaPortada: serializer.fromJson<String?>(json['rutaPortada']),
      portadaPendiente: serializer.fromJson<bool>(json['portadaPendiente']),
      anadidoEn: serializer.fromJson<DateTime>(json['anadidoEn']),
      ultimaLectura: serializer.fromJson<DateTime?>(json['ultimaLectura']),
      ajustesPropios: serializer.fromJson<String?>(json['ajustesPropios']),
      estado: $LibrosTable.$converterestadon.fromJson(
        serializer.fromJson<String?>(json['estado']),
      ),
      puntaje: serializer.fromJson<double?>(json['puntaje']),
      tituloPersonalizado: serializer.fromJson<String?>(
        json['tituloPersonalizado'],
      ),
      autorPersonalizado: serializer.fromJson<String?>(
        json['autorPersonalizado'],
      ),
      rutaPortadaPersonalizada: serializer.fromJson<String?>(
        json['rutaPortadaPersonalizada'],
      ),
      numeroPaginas: serializer.fromJson<int?>(json['numeroPaginas']),
      isbn: serializer.fromJson<String?>(json['isbn']),
      favorito: serializer.fromJson<bool>(json['favorito']),
      quitado: serializer.fromJson<bool>(json['quitado']),
      noDisponibleDesde: serializer.fromJson<DateTime?>(
        json['noDisponibleDesde'],
      ),
      marcas: serializer.fromJson<String>(json['marcas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ruta': serializer.toJson<String>(ruta),
      'carpeta': serializer.toJson<String>(carpeta),
      'nombreArchivo': serializer.toJson<String>(nombreArchivo),
      'formato': serializer.toJson<String>(
        $LibrosTable.$converterformato.toJson(formato),
      ),
      'tamano': serializer.toJson<int>(tamano),
      'modificadoMs': serializer.toJson<int>(modificadoMs),
      'hashParcial': serializer.toJson<String?>(hashParcial),
      'titulo': serializer.toJson<String>(titulo),
      'autor': serializer.toJson<String?>(autor),
      'rutaPortada': serializer.toJson<String?>(rutaPortada),
      'portadaPendiente': serializer.toJson<bool>(portadaPendiente),
      'anadidoEn': serializer.toJson<DateTime>(anadidoEn),
      'ultimaLectura': serializer.toJson<DateTime?>(ultimaLectura),
      'ajustesPropios': serializer.toJson<String?>(ajustesPropios),
      'estado': serializer.toJson<String?>(
        $LibrosTable.$converterestadon.toJson(estado),
      ),
      'puntaje': serializer.toJson<double?>(puntaje),
      'tituloPersonalizado': serializer.toJson<String?>(tituloPersonalizado),
      'autorPersonalizado': serializer.toJson<String?>(autorPersonalizado),
      'rutaPortadaPersonalizada': serializer.toJson<String?>(
        rutaPortadaPersonalizada,
      ),
      'numeroPaginas': serializer.toJson<int?>(numeroPaginas),
      'isbn': serializer.toJson<String?>(isbn),
      'favorito': serializer.toJson<bool>(favorito),
      'quitado': serializer.toJson<bool>(quitado),
      'noDisponibleDesde': serializer.toJson<DateTime?>(noDisponibleDesde),
      'marcas': serializer.toJson<String>(marcas),
    };
  }

  Libro copyWith({
    int? id,
    String? ruta,
    String? carpeta,
    String? nombreArchivo,
    FormatoLibro? formato,
    int? tamano,
    int? modificadoMs,
    Value<String?> hashParcial = const Value.absent(),
    String? titulo,
    Value<String?> autor = const Value.absent(),
    Value<String?> rutaPortada = const Value.absent(),
    bool? portadaPendiente,
    DateTime? anadidoEn,
    Value<DateTime?> ultimaLectura = const Value.absent(),
    Value<String?> ajustesPropios = const Value.absent(),
    Value<EstadoLectura?> estado = const Value.absent(),
    Value<double?> puntaje = const Value.absent(),
    Value<String?> tituloPersonalizado = const Value.absent(),
    Value<String?> autorPersonalizado = const Value.absent(),
    Value<String?> rutaPortadaPersonalizada = const Value.absent(),
    Value<int?> numeroPaginas = const Value.absent(),
    Value<String?> isbn = const Value.absent(),
    bool? favorito,
    bool? quitado,
    Value<DateTime?> noDisponibleDesde = const Value.absent(),
    String? marcas,
  }) => Libro(
    id: id ?? this.id,
    ruta: ruta ?? this.ruta,
    carpeta: carpeta ?? this.carpeta,
    nombreArchivo: nombreArchivo ?? this.nombreArchivo,
    formato: formato ?? this.formato,
    tamano: tamano ?? this.tamano,
    modificadoMs: modificadoMs ?? this.modificadoMs,
    hashParcial: hashParcial.present ? hashParcial.value : this.hashParcial,
    titulo: titulo ?? this.titulo,
    autor: autor.present ? autor.value : this.autor,
    rutaPortada: rutaPortada.present ? rutaPortada.value : this.rutaPortada,
    portadaPendiente: portadaPendiente ?? this.portadaPendiente,
    anadidoEn: anadidoEn ?? this.anadidoEn,
    ultimaLectura: ultimaLectura.present
        ? ultimaLectura.value
        : this.ultimaLectura,
    ajustesPropios: ajustesPropios.present
        ? ajustesPropios.value
        : this.ajustesPropios,
    estado: estado.present ? estado.value : this.estado,
    puntaje: puntaje.present ? puntaje.value : this.puntaje,
    tituloPersonalizado: tituloPersonalizado.present
        ? tituloPersonalizado.value
        : this.tituloPersonalizado,
    autorPersonalizado: autorPersonalizado.present
        ? autorPersonalizado.value
        : this.autorPersonalizado,
    rutaPortadaPersonalizada: rutaPortadaPersonalizada.present
        ? rutaPortadaPersonalizada.value
        : this.rutaPortadaPersonalizada,
    numeroPaginas: numeroPaginas.present
        ? numeroPaginas.value
        : this.numeroPaginas,
    isbn: isbn.present ? isbn.value : this.isbn,
    favorito: favorito ?? this.favorito,
    quitado: quitado ?? this.quitado,
    noDisponibleDesde: noDisponibleDesde.present
        ? noDisponibleDesde.value
        : this.noDisponibleDesde,
    marcas: marcas ?? this.marcas,
  );
  Libro copyWithCompanion(LibrosCompanion data) {
    return Libro(
      id: data.id.present ? data.id.value : this.id,
      ruta: data.ruta.present ? data.ruta.value : this.ruta,
      carpeta: data.carpeta.present ? data.carpeta.value : this.carpeta,
      nombreArchivo: data.nombreArchivo.present
          ? data.nombreArchivo.value
          : this.nombreArchivo,
      formato: data.formato.present ? data.formato.value : this.formato,
      tamano: data.tamano.present ? data.tamano.value : this.tamano,
      modificadoMs: data.modificadoMs.present
          ? data.modificadoMs.value
          : this.modificadoMs,
      hashParcial: data.hashParcial.present
          ? data.hashParcial.value
          : this.hashParcial,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      autor: data.autor.present ? data.autor.value : this.autor,
      rutaPortada: data.rutaPortada.present
          ? data.rutaPortada.value
          : this.rutaPortada,
      portadaPendiente: data.portadaPendiente.present
          ? data.portadaPendiente.value
          : this.portadaPendiente,
      anadidoEn: data.anadidoEn.present ? data.anadidoEn.value : this.anadidoEn,
      ultimaLectura: data.ultimaLectura.present
          ? data.ultimaLectura.value
          : this.ultimaLectura,
      ajustesPropios: data.ajustesPropios.present
          ? data.ajustesPropios.value
          : this.ajustesPropios,
      estado: data.estado.present ? data.estado.value : this.estado,
      puntaje: data.puntaje.present ? data.puntaje.value : this.puntaje,
      tituloPersonalizado: data.tituloPersonalizado.present
          ? data.tituloPersonalizado.value
          : this.tituloPersonalizado,
      autorPersonalizado: data.autorPersonalizado.present
          ? data.autorPersonalizado.value
          : this.autorPersonalizado,
      rutaPortadaPersonalizada: data.rutaPortadaPersonalizada.present
          ? data.rutaPortadaPersonalizada.value
          : this.rutaPortadaPersonalizada,
      numeroPaginas: data.numeroPaginas.present
          ? data.numeroPaginas.value
          : this.numeroPaginas,
      isbn: data.isbn.present ? data.isbn.value : this.isbn,
      favorito: data.favorito.present ? data.favorito.value : this.favorito,
      quitado: data.quitado.present ? data.quitado.value : this.quitado,
      noDisponibleDesde: data.noDisponibleDesde.present
          ? data.noDisponibleDesde.value
          : this.noDisponibleDesde,
      marcas: data.marcas.present ? data.marcas.value : this.marcas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Libro(')
          ..write('id: $id, ')
          ..write('ruta: $ruta, ')
          ..write('carpeta: $carpeta, ')
          ..write('nombreArchivo: $nombreArchivo, ')
          ..write('formato: $formato, ')
          ..write('tamano: $tamano, ')
          ..write('modificadoMs: $modificadoMs, ')
          ..write('hashParcial: $hashParcial, ')
          ..write('titulo: $titulo, ')
          ..write('autor: $autor, ')
          ..write('rutaPortada: $rutaPortada, ')
          ..write('portadaPendiente: $portadaPendiente, ')
          ..write('anadidoEn: $anadidoEn, ')
          ..write('ultimaLectura: $ultimaLectura, ')
          ..write('ajustesPropios: $ajustesPropios, ')
          ..write('estado: $estado, ')
          ..write('puntaje: $puntaje, ')
          ..write('tituloPersonalizado: $tituloPersonalizado, ')
          ..write('autorPersonalizado: $autorPersonalizado, ')
          ..write('rutaPortadaPersonalizada: $rutaPortadaPersonalizada, ')
          ..write('numeroPaginas: $numeroPaginas, ')
          ..write('isbn: $isbn, ')
          ..write('favorito: $favorito, ')
          ..write('quitado: $quitado, ')
          ..write('noDisponibleDesde: $noDisponibleDesde, ')
          ..write('marcas: $marcas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ruta,
    carpeta,
    nombreArchivo,
    formato,
    tamano,
    modificadoMs,
    hashParcial,
    titulo,
    autor,
    rutaPortada,
    portadaPendiente,
    anadidoEn,
    ultimaLectura,
    ajustesPropios,
    estado,
    puntaje,
    tituloPersonalizado,
    autorPersonalizado,
    rutaPortadaPersonalizada,
    numeroPaginas,
    isbn,
    favorito,
    quitado,
    noDisponibleDesde,
    marcas,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Libro &&
          other.id == this.id &&
          other.ruta == this.ruta &&
          other.carpeta == this.carpeta &&
          other.nombreArchivo == this.nombreArchivo &&
          other.formato == this.formato &&
          other.tamano == this.tamano &&
          other.modificadoMs == this.modificadoMs &&
          other.hashParcial == this.hashParcial &&
          other.titulo == this.titulo &&
          other.autor == this.autor &&
          other.rutaPortada == this.rutaPortada &&
          other.portadaPendiente == this.portadaPendiente &&
          other.anadidoEn == this.anadidoEn &&
          other.ultimaLectura == this.ultimaLectura &&
          other.ajustesPropios == this.ajustesPropios &&
          other.estado == this.estado &&
          other.puntaje == this.puntaje &&
          other.tituloPersonalizado == this.tituloPersonalizado &&
          other.autorPersonalizado == this.autorPersonalizado &&
          other.rutaPortadaPersonalizada == this.rutaPortadaPersonalizada &&
          other.numeroPaginas == this.numeroPaginas &&
          other.isbn == this.isbn &&
          other.favorito == this.favorito &&
          other.quitado == this.quitado &&
          other.noDisponibleDesde == this.noDisponibleDesde &&
          other.marcas == this.marcas);
}

class LibrosCompanion extends UpdateCompanion<Libro> {
  final Value<int> id;
  final Value<String> ruta;
  final Value<String> carpeta;
  final Value<String> nombreArchivo;
  final Value<FormatoLibro> formato;
  final Value<int> tamano;
  final Value<int> modificadoMs;
  final Value<String?> hashParcial;
  final Value<String> titulo;
  final Value<String?> autor;
  final Value<String?> rutaPortada;
  final Value<bool> portadaPendiente;
  final Value<DateTime> anadidoEn;
  final Value<DateTime?> ultimaLectura;
  final Value<String?> ajustesPropios;
  final Value<EstadoLectura?> estado;
  final Value<double?> puntaje;
  final Value<String?> tituloPersonalizado;
  final Value<String?> autorPersonalizado;
  final Value<String?> rutaPortadaPersonalizada;
  final Value<int?> numeroPaginas;
  final Value<String?> isbn;
  final Value<bool> favorito;
  final Value<bool> quitado;
  final Value<DateTime?> noDisponibleDesde;
  final Value<String> marcas;
  const LibrosCompanion({
    this.id = const Value.absent(),
    this.ruta = const Value.absent(),
    this.carpeta = const Value.absent(),
    this.nombreArchivo = const Value.absent(),
    this.formato = const Value.absent(),
    this.tamano = const Value.absent(),
    this.modificadoMs = const Value.absent(),
    this.hashParcial = const Value.absent(),
    this.titulo = const Value.absent(),
    this.autor = const Value.absent(),
    this.rutaPortada = const Value.absent(),
    this.portadaPendiente = const Value.absent(),
    this.anadidoEn = const Value.absent(),
    this.ultimaLectura = const Value.absent(),
    this.ajustesPropios = const Value.absent(),
    this.estado = const Value.absent(),
    this.puntaje = const Value.absent(),
    this.tituloPersonalizado = const Value.absent(),
    this.autorPersonalizado = const Value.absent(),
    this.rutaPortadaPersonalizada = const Value.absent(),
    this.numeroPaginas = const Value.absent(),
    this.isbn = const Value.absent(),
    this.favorito = const Value.absent(),
    this.quitado = const Value.absent(),
    this.noDisponibleDesde = const Value.absent(),
    this.marcas = const Value.absent(),
  });
  LibrosCompanion.insert({
    this.id = const Value.absent(),
    required String ruta,
    required String carpeta,
    required String nombreArchivo,
    required FormatoLibro formato,
    required int tamano,
    required int modificadoMs,
    this.hashParcial = const Value.absent(),
    required String titulo,
    this.autor = const Value.absent(),
    this.rutaPortada = const Value.absent(),
    this.portadaPendiente = const Value.absent(),
    this.anadidoEn = const Value.absent(),
    this.ultimaLectura = const Value.absent(),
    this.ajustesPropios = const Value.absent(),
    this.estado = const Value.absent(),
    this.puntaje = const Value.absent(),
    this.tituloPersonalizado = const Value.absent(),
    this.autorPersonalizado = const Value.absent(),
    this.rutaPortadaPersonalizada = const Value.absent(),
    this.numeroPaginas = const Value.absent(),
    this.isbn = const Value.absent(),
    this.favorito = const Value.absent(),
    this.quitado = const Value.absent(),
    this.noDisponibleDesde = const Value.absent(),
    this.marcas = const Value.absent(),
  }) : ruta = Value(ruta),
       carpeta = Value(carpeta),
       nombreArchivo = Value(nombreArchivo),
       formato = Value(formato),
       tamano = Value(tamano),
       modificadoMs = Value(modificadoMs),
       titulo = Value(titulo);
  static Insertable<Libro> custom({
    Expression<int>? id,
    Expression<String>? ruta,
    Expression<String>? carpeta,
    Expression<String>? nombreArchivo,
    Expression<String>? formato,
    Expression<int>? tamano,
    Expression<int>? modificadoMs,
    Expression<String>? hashParcial,
    Expression<String>? titulo,
    Expression<String>? autor,
    Expression<String>? rutaPortada,
    Expression<bool>? portadaPendiente,
    Expression<DateTime>? anadidoEn,
    Expression<DateTime>? ultimaLectura,
    Expression<String>? ajustesPropios,
    Expression<String>? estado,
    Expression<double>? puntaje,
    Expression<String>? tituloPersonalizado,
    Expression<String>? autorPersonalizado,
    Expression<String>? rutaPortadaPersonalizada,
    Expression<int>? numeroPaginas,
    Expression<String>? isbn,
    Expression<bool>? favorito,
    Expression<bool>? quitado,
    Expression<DateTime>? noDisponibleDesde,
    Expression<String>? marcas,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ruta != null) 'ruta': ruta,
      if (carpeta != null) 'carpeta': carpeta,
      if (nombreArchivo != null) 'nombre_archivo': nombreArchivo,
      if (formato != null) 'formato': formato,
      if (tamano != null) 'tamano': tamano,
      if (modificadoMs != null) 'modificado_ms': modificadoMs,
      if (hashParcial != null) 'hash_parcial': hashParcial,
      if (titulo != null) 'titulo': titulo,
      if (autor != null) 'autor': autor,
      if (rutaPortada != null) 'ruta_portada': rutaPortada,
      if (portadaPendiente != null) 'portada_pendiente': portadaPendiente,
      if (anadidoEn != null) 'anadido_en': anadidoEn,
      if (ultimaLectura != null) 'ultima_lectura': ultimaLectura,
      if (ajustesPropios != null) 'ajustes_propios': ajustesPropios,
      if (estado != null) 'estado': estado,
      if (puntaje != null) 'puntaje': puntaje,
      if (tituloPersonalizado != null)
        'titulo_personalizado': tituloPersonalizado,
      if (autorPersonalizado != null) 'autor_personalizado': autorPersonalizado,
      if (rutaPortadaPersonalizada != null)
        'ruta_portada_personalizada': rutaPortadaPersonalizada,
      if (numeroPaginas != null) 'numero_paginas': numeroPaginas,
      if (isbn != null) 'isbn': isbn,
      if (favorito != null) 'favorito': favorito,
      if (quitado != null) 'quitado': quitado,
      if (noDisponibleDesde != null) 'no_disponible_desde': noDisponibleDesde,
      if (marcas != null) 'marcas': marcas,
    });
  }

  LibrosCompanion copyWith({
    Value<int>? id,
    Value<String>? ruta,
    Value<String>? carpeta,
    Value<String>? nombreArchivo,
    Value<FormatoLibro>? formato,
    Value<int>? tamano,
    Value<int>? modificadoMs,
    Value<String?>? hashParcial,
    Value<String>? titulo,
    Value<String?>? autor,
    Value<String?>? rutaPortada,
    Value<bool>? portadaPendiente,
    Value<DateTime>? anadidoEn,
    Value<DateTime?>? ultimaLectura,
    Value<String?>? ajustesPropios,
    Value<EstadoLectura?>? estado,
    Value<double?>? puntaje,
    Value<String?>? tituloPersonalizado,
    Value<String?>? autorPersonalizado,
    Value<String?>? rutaPortadaPersonalizada,
    Value<int?>? numeroPaginas,
    Value<String?>? isbn,
    Value<bool>? favorito,
    Value<bool>? quitado,
    Value<DateTime?>? noDisponibleDesde,
    Value<String>? marcas,
  }) {
    return LibrosCompanion(
      id: id ?? this.id,
      ruta: ruta ?? this.ruta,
      carpeta: carpeta ?? this.carpeta,
      nombreArchivo: nombreArchivo ?? this.nombreArchivo,
      formato: formato ?? this.formato,
      tamano: tamano ?? this.tamano,
      modificadoMs: modificadoMs ?? this.modificadoMs,
      hashParcial: hashParcial ?? this.hashParcial,
      titulo: titulo ?? this.titulo,
      autor: autor ?? this.autor,
      rutaPortada: rutaPortada ?? this.rutaPortada,
      portadaPendiente: portadaPendiente ?? this.portadaPendiente,
      anadidoEn: anadidoEn ?? this.anadidoEn,
      ultimaLectura: ultimaLectura ?? this.ultimaLectura,
      ajustesPropios: ajustesPropios ?? this.ajustesPropios,
      estado: estado ?? this.estado,
      puntaje: puntaje ?? this.puntaje,
      tituloPersonalizado: tituloPersonalizado ?? this.tituloPersonalizado,
      autorPersonalizado: autorPersonalizado ?? this.autorPersonalizado,
      rutaPortadaPersonalizada:
          rutaPortadaPersonalizada ?? this.rutaPortadaPersonalizada,
      numeroPaginas: numeroPaginas ?? this.numeroPaginas,
      isbn: isbn ?? this.isbn,
      favorito: favorito ?? this.favorito,
      quitado: quitado ?? this.quitado,
      noDisponibleDesde: noDisponibleDesde ?? this.noDisponibleDesde,
      marcas: marcas ?? this.marcas,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ruta.present) {
      map['ruta'] = Variable<String>(ruta.value);
    }
    if (carpeta.present) {
      map['carpeta'] = Variable<String>(carpeta.value);
    }
    if (nombreArchivo.present) {
      map['nombre_archivo'] = Variable<String>(nombreArchivo.value);
    }
    if (formato.present) {
      map['formato'] = Variable<String>(
        $LibrosTable.$converterformato.toSql(formato.value),
      );
    }
    if (tamano.present) {
      map['tamano'] = Variable<int>(tamano.value);
    }
    if (modificadoMs.present) {
      map['modificado_ms'] = Variable<int>(modificadoMs.value);
    }
    if (hashParcial.present) {
      map['hash_parcial'] = Variable<String>(hashParcial.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (autor.present) {
      map['autor'] = Variable<String>(autor.value);
    }
    if (rutaPortada.present) {
      map['ruta_portada'] = Variable<String>(rutaPortada.value);
    }
    if (portadaPendiente.present) {
      map['portada_pendiente'] = Variable<bool>(portadaPendiente.value);
    }
    if (anadidoEn.present) {
      map['anadido_en'] = Variable<DateTime>(anadidoEn.value);
    }
    if (ultimaLectura.present) {
      map['ultima_lectura'] = Variable<DateTime>(ultimaLectura.value);
    }
    if (ajustesPropios.present) {
      map['ajustes_propios'] = Variable<String>(ajustesPropios.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(
        $LibrosTable.$converterestadon.toSql(estado.value),
      );
    }
    if (puntaje.present) {
      map['puntaje'] = Variable<double>(puntaje.value);
    }
    if (tituloPersonalizado.present) {
      map['titulo_personalizado'] = Variable<String>(tituloPersonalizado.value);
    }
    if (autorPersonalizado.present) {
      map['autor_personalizado'] = Variable<String>(autorPersonalizado.value);
    }
    if (rutaPortadaPersonalizada.present) {
      map['ruta_portada_personalizada'] = Variable<String>(
        rutaPortadaPersonalizada.value,
      );
    }
    if (numeroPaginas.present) {
      map['numero_paginas'] = Variable<int>(numeroPaginas.value);
    }
    if (isbn.present) {
      map['isbn'] = Variable<String>(isbn.value);
    }
    if (favorito.present) {
      map['favorito'] = Variable<bool>(favorito.value);
    }
    if (quitado.present) {
      map['quitado'] = Variable<bool>(quitado.value);
    }
    if (noDisponibleDesde.present) {
      map['no_disponible_desde'] = Variable<DateTime>(noDisponibleDesde.value);
    }
    if (marcas.present) {
      map['marcas'] = Variable<String>(marcas.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibrosCompanion(')
          ..write('id: $id, ')
          ..write('ruta: $ruta, ')
          ..write('carpeta: $carpeta, ')
          ..write('nombreArchivo: $nombreArchivo, ')
          ..write('formato: $formato, ')
          ..write('tamano: $tamano, ')
          ..write('modificadoMs: $modificadoMs, ')
          ..write('hashParcial: $hashParcial, ')
          ..write('titulo: $titulo, ')
          ..write('autor: $autor, ')
          ..write('rutaPortada: $rutaPortada, ')
          ..write('portadaPendiente: $portadaPendiente, ')
          ..write('anadidoEn: $anadidoEn, ')
          ..write('ultimaLectura: $ultimaLectura, ')
          ..write('ajustesPropios: $ajustesPropios, ')
          ..write('estado: $estado, ')
          ..write('puntaje: $puntaje, ')
          ..write('tituloPersonalizado: $tituloPersonalizado, ')
          ..write('autorPersonalizado: $autorPersonalizado, ')
          ..write('rutaPortadaPersonalizada: $rutaPortadaPersonalizada, ')
          ..write('numeroPaginas: $numeroPaginas, ')
          ..write('isbn: $isbn, ')
          ..write('favorito: $favorito, ')
          ..write('quitado: $quitado, ')
          ..write('noDisponibleDesde: $noDisponibleDesde, ')
          ..write('marcas: $marcas')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<OrigenCategoria, String> origen =
      GeneratedColumn<String>(
        'origen',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(OrigenCategoria.manual.name),
      ).withConverter<OrigenCategoria>($CategoriasTable.$converterorigen);
  @override
  List<GeneratedColumn> get $columns => [id, nombre, clave, origen];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      origen: $CategoriasTable.$converterorigen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origen'],
        )!,
      ),
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OrigenCategoria, String, String> $converterorigen =
      const EnumNameConverter<OrigenCategoria>(OrigenCategoria.values);
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final int id;

  /// Tal como se muestra.
  final String nombre;

  /// Nombre normalizado (`claveCategoria`) que hace únicas las categorías
  /// sin distinguir mayúsculas. Se calcula en Dart porque `NOCASE` de SQLite
  /// solo entiende ASCII ("Ética" y "ética" serían distintas).
  final String clave;
  final OrigenCategoria origen;
  const Categoria({
    required this.id,
    required this.nombre,
    required this.clave,
    required this.origen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['clave'] = Variable<String>(clave);
    {
      map['origen'] = Variable<String>(
        $CategoriasTable.$converterorigen.toSql(origen),
      );
    }
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      clave: Value(clave),
      origen: Value(origen),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      clave: serializer.fromJson<String>(json['clave']),
      origen: $CategoriasTable.$converterorigen.fromJson(
        serializer.fromJson<String>(json['origen']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'clave': serializer.toJson<String>(clave),
      'origen': serializer.toJson<String>(
        $CategoriasTable.$converterorigen.toJson(origen),
      ),
    };
  }

  Categoria copyWith({
    int? id,
    String? nombre,
    String? clave,
    OrigenCategoria? origen,
  }) => Categoria(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    clave: clave ?? this.clave,
    origen: origen ?? this.origen,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      clave: data.clave.present ? data.clave.value : this.clave,
      origen: data.origen.present ? data.origen.value : this.origen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('clave: $clave, ')
          ..write('origen: $origen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, clave, origen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.clave == this.clave &&
          other.origen == this.origen);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> clave;
  final Value<OrigenCategoria> origen;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.clave = const Value.absent(),
    this.origen = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String clave,
    this.origen = const Value.absent(),
  }) : nombre = Value(nombre),
       clave = Value(clave);
  static Insertable<Categoria> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? clave,
    Expression<String>? origen,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (clave != null) 'clave': clave,
      if (origen != null) 'origen': origen,
    });
  }

  CategoriasCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? clave,
    Value<OrigenCategoria>? origen,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      clave: clave ?? this.clave,
      origen: origen ?? this.origen,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (origen.present) {
      map['origen'] = Variable<String>(
        $CategoriasTable.$converterorigen.toSql(origen.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('clave: $clave, ')
          ..write('origen: $origen')
          ..write(')'))
        .toString();
  }
}

class $LibrosCategoriasTable extends LibrosCategorias
    with TableInfo<$LibrosCategoriasTable, LibroEnCategoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibrosCategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _libroIdMeta = const VerificationMeta(
    'libroId',
  );
  @override
  late final GeneratedColumn<int> libroId = GeneratedColumn<int>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [libroId, categoriaId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'libros_categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibroEnCategoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('libro_id')) {
      context.handle(
        _libroIdMeta,
        libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {libroId, categoriaId};
  @override
  LibroEnCategoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibroEnCategoria(
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}libro_id'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      )!,
    );
  }

  @override
  $LibrosCategoriasTable createAlias(String alias) {
    return $LibrosCategoriasTable(attachedDatabase, alias);
  }
}

class LibroEnCategoria extends DataClass
    implements Insertable<LibroEnCategoria> {
  final int libroId;
  final int categoriaId;
  const LibroEnCategoria({required this.libroId, required this.categoriaId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['libro_id'] = Variable<int>(libroId);
    map['categoria_id'] = Variable<int>(categoriaId);
    return map;
  }

  LibrosCategoriasCompanion toCompanion(bool nullToAbsent) {
    return LibrosCategoriasCompanion(
      libroId: Value(libroId),
      categoriaId: Value(categoriaId),
    );
  }

  factory LibroEnCategoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibroEnCategoria(
      libroId: serializer.fromJson<int>(json['libroId']),
      categoriaId: serializer.fromJson<int>(json['categoriaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'libroId': serializer.toJson<int>(libroId),
      'categoriaId': serializer.toJson<int>(categoriaId),
    };
  }

  LibroEnCategoria copyWith({int? libroId, int? categoriaId}) =>
      LibroEnCategoria(
        libroId: libroId ?? this.libroId,
        categoriaId: categoriaId ?? this.categoriaId,
      );
  LibroEnCategoria copyWithCompanion(LibrosCategoriasCompanion data) {
    return LibroEnCategoria(
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibroEnCategoria(')
          ..write('libroId: $libroId, ')
          ..write('categoriaId: $categoriaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(libroId, categoriaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibroEnCategoria &&
          other.libroId == this.libroId &&
          other.categoriaId == this.categoriaId);
}

class LibrosCategoriasCompanion extends UpdateCompanion<LibroEnCategoria> {
  final Value<int> libroId;
  final Value<int> categoriaId;
  final Value<int> rowid;
  const LibrosCategoriasCompanion({
    this.libroId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibrosCategoriasCompanion.insert({
    required int libroId,
    required int categoriaId,
    this.rowid = const Value.absent(),
  }) : libroId = Value(libroId),
       categoriaId = Value(categoriaId);
  static Insertable<LibroEnCategoria> custom({
    Expression<int>? libroId,
    Expression<int>? categoriaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (libroId != null) 'libro_id': libroId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibrosCategoriasCompanion copyWith({
    Value<int>? libroId,
    Value<int>? categoriaId,
    Value<int>? rowid,
  }) {
    return LibrosCategoriasCompanion(
      libroId: libroId ?? this.libroId,
      categoriaId: categoriaId ?? this.categoriaId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (libroId.present) {
      map['libro_id'] = Variable<int>(libroId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibrosCategoriasCompanion(')
          ..write('libroId: $libroId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColeccionesTable extends Colecciones
    with TableInfo<$ColeccionesTable, Coleccion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColeccionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _creadaEnMeta = const VerificationMeta(
    'creadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadaEn = GeneratedColumn<DateTime>(
    'creada_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, clave, creadaEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'colecciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Coleccion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('creada_en')) {
      context.handle(
        _creadaEnMeta,
        creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Coleccion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Coleccion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      creadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada_en'],
      )!,
    );
  }

  @override
  $ColeccionesTable createAlias(String alias) {
    return $ColeccionesTable(attachedDatabase, alias);
  }
}

class Coleccion extends DataClass implements Insertable<Coleccion> {
  final int id;
  final String nombre;

  /// `claveNombre(nombre)`: hace el nombre único sin distinguir mayúsculas
  /// ("Ciencia" y "ciencia" chocan). Se calcula en Dart porque `lower()` de
  /// SQLite solo entiende ASCII.
  final String clave;
  final DateTime creadaEn;
  const Coleccion({
    required this.id,
    required this.nombre,
    required this.clave,
    required this.creadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['clave'] = Variable<String>(clave);
    map['creada_en'] = Variable<DateTime>(creadaEn);
    return map;
  }

  ColeccionesCompanion toCompanion(bool nullToAbsent) {
    return ColeccionesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      clave: Value(clave),
      creadaEn: Value(creadaEn),
    );
  }

  factory Coleccion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Coleccion(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      clave: serializer.fromJson<String>(json['clave']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'clave': serializer.toJson<String>(clave),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
    };
  }

  Coleccion copyWith({
    int? id,
    String? nombre,
    String? clave,
    DateTime? creadaEn,
  }) => Coleccion(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    clave: clave ?? this.clave,
    creadaEn: creadaEn ?? this.creadaEn,
  );
  Coleccion copyWithCompanion(ColeccionesCompanion data) {
    return Coleccion(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      clave: data.clave.present ? data.clave.value : this.clave,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Coleccion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('clave: $clave, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, clave, creadaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Coleccion &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.clave == this.clave &&
          other.creadaEn == this.creadaEn);
}

class ColeccionesCompanion extends UpdateCompanion<Coleccion> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> clave;
  final Value<DateTime> creadaEn;
  const ColeccionesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.clave = const Value.absent(),
    this.creadaEn = const Value.absent(),
  });
  ColeccionesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String clave,
    this.creadaEn = const Value.absent(),
  }) : nombre = Value(nombre),
       clave = Value(clave);
  static Insertable<Coleccion> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? clave,
    Expression<DateTime>? creadaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (clave != null) 'clave': clave,
      if (creadaEn != null) 'creada_en': creadaEn,
    });
  }

  ColeccionesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? clave,
    Value<DateTime>? creadaEn,
  }) {
    return ColeccionesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      clave: clave ?? this.clave,
      creadaEn: creadaEn ?? this.creadaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<DateTime>(creadaEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColeccionesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('clave: $clave, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }
}

class $LibrosColeccionesTable extends LibrosColecciones
    with TableInfo<$LibrosColeccionesTable, LibroEnColeccion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibrosColeccionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _libroIdMeta = const VerificationMeta(
    'libroId',
  );
  @override
  late final GeneratedColumn<int> libroId = GeneratedColumn<int>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _coleccionIdMeta = const VerificationMeta(
    'coleccionId',
  );
  @override
  late final GeneratedColumn<int> coleccionId = GeneratedColumn<int>(
    'coleccion_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES colecciones (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [libroId, coleccionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'libros_colecciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibroEnColeccion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('libro_id')) {
      context.handle(
        _libroIdMeta,
        libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('coleccion_id')) {
      context.handle(
        _coleccionIdMeta,
        coleccionId.isAcceptableOrUnknown(
          data['coleccion_id']!,
          _coleccionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_coleccionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {libroId, coleccionId};
  @override
  LibroEnColeccion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibroEnColeccion(
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}libro_id'],
      )!,
      coleccionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coleccion_id'],
      )!,
    );
  }

  @override
  $LibrosColeccionesTable createAlias(String alias) {
    return $LibrosColeccionesTable(attachedDatabase, alias);
  }
}

class LibroEnColeccion extends DataClass
    implements Insertable<LibroEnColeccion> {
  final int libroId;
  final int coleccionId;
  const LibroEnColeccion({required this.libroId, required this.coleccionId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['libro_id'] = Variable<int>(libroId);
    map['coleccion_id'] = Variable<int>(coleccionId);
    return map;
  }

  LibrosColeccionesCompanion toCompanion(bool nullToAbsent) {
    return LibrosColeccionesCompanion(
      libroId: Value(libroId),
      coleccionId: Value(coleccionId),
    );
  }

  factory LibroEnColeccion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibroEnColeccion(
      libroId: serializer.fromJson<int>(json['libroId']),
      coleccionId: serializer.fromJson<int>(json['coleccionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'libroId': serializer.toJson<int>(libroId),
      'coleccionId': serializer.toJson<int>(coleccionId),
    };
  }

  LibroEnColeccion copyWith({int? libroId, int? coleccionId}) =>
      LibroEnColeccion(
        libroId: libroId ?? this.libroId,
        coleccionId: coleccionId ?? this.coleccionId,
      );
  LibroEnColeccion copyWithCompanion(LibrosColeccionesCompanion data) {
    return LibroEnColeccion(
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      coleccionId: data.coleccionId.present
          ? data.coleccionId.value
          : this.coleccionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibroEnColeccion(')
          ..write('libroId: $libroId, ')
          ..write('coleccionId: $coleccionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(libroId, coleccionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibroEnColeccion &&
          other.libroId == this.libroId &&
          other.coleccionId == this.coleccionId);
}

class LibrosColeccionesCompanion extends UpdateCompanion<LibroEnColeccion> {
  final Value<int> libroId;
  final Value<int> coleccionId;
  final Value<int> rowid;
  const LibrosColeccionesCompanion({
    this.libroId = const Value.absent(),
    this.coleccionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibrosColeccionesCompanion.insert({
    required int libroId,
    required int coleccionId,
    this.rowid = const Value.absent(),
  }) : libroId = Value(libroId),
       coleccionId = Value(coleccionId);
  static Insertable<LibroEnColeccion> custom({
    Expression<int>? libroId,
    Expression<int>? coleccionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (libroId != null) 'libro_id': libroId,
      if (coleccionId != null) 'coleccion_id': coleccionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibrosColeccionesCompanion copyWith({
    Value<int>? libroId,
    Value<int>? coleccionId,
    Value<int>? rowid,
  }) {
    return LibrosColeccionesCompanion(
      libroId: libroId ?? this.libroId,
      coleccionId: coleccionId ?? this.coleccionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (libroId.present) {
      map['libro_id'] = Variable<int>(libroId.value);
    }
    if (coleccionId.present) {
      map['coleccion_id'] = Variable<int>(coleccionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibrosColeccionesCompanion(')
          ..write('libroId: $libroId, ')
          ..write('coleccionId: $coleccionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeriodosLecturaTable extends PeriodosLectura
    with TableInfo<$PeriodosLecturaTable, PeriodoLectura> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodosLecturaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta(
    'libroId',
  );
  @override
  late final GeneratedColumn<int> libroId = GeneratedColumn<int>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _inicioMeta = const VerificationMeta('inicio');
  @override
  late final GeneratedColumn<DateTime> inicio = GeneratedColumn<DateTime>(
    'inicio',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finMeta = const VerificationMeta('fin');
  @override
  late final GeneratedColumn<DateTime> fin = GeneratedColumn<DateTime>(
    'fin',
    aliasedName,
    true,
    check: () => ComparableExpr(fin).isBiggerOrEqual(inicio),
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _esRelecturaMeta = const VerificationMeta(
    'esRelectura',
  );
  @override
  late final GeneratedColumn<bool> esRelectura = GeneratedColumn<bool>(
    'es_relectura',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_relectura" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    defaultValue: uuidNuevo,
  );
  static const VerificationMeta _actualizadoMsMeta = const VerificationMeta(
    'actualizadoMs',
  );
  @override
  late final GeneratedColumn<int> actualizadoMs = GeneratedColumn<int>(
    'actualizado_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: ahoraMs,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libroId,
    inicio,
    fin,
    esRelectura,
    nota,
    uuid,
    actualizadoMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'periodos_lectura';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeriodoLectura> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('libro_id')) {
      context.handle(
        _libroIdMeta,
        libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('inicio')) {
      context.handle(
        _inicioMeta,
        inicio.isAcceptableOrUnknown(data['inicio']!, _inicioMeta),
      );
    } else if (isInserting) {
      context.missing(_inicioMeta);
    }
    if (data.containsKey('fin')) {
      context.handle(
        _finMeta,
        fin.isAcceptableOrUnknown(data['fin']!, _finMeta),
      );
    }
    if (data.containsKey('es_relectura')) {
      context.handle(
        _esRelecturaMeta,
        esRelectura.isAcceptableOrUnknown(
          data['es_relectura']!,
          _esRelecturaMeta,
        ),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('actualizado_ms')) {
      context.handle(
        _actualizadoMsMeta,
        actualizadoMs.isAcceptableOrUnknown(
          data['actualizado_ms']!,
          _actualizadoMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PeriodoLectura map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeriodoLectura(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}libro_id'],
      )!,
      inicio: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}inicio'],
      )!,
      fin: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fin'],
      ),
      esRelectura: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_relectura'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      actualizadoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_ms'],
      )!,
    );
  }

  @override
  $PeriodosLecturaTable createAlias(String alias) {
    return $PeriodosLecturaTable(attachedDatabase, alias);
  }
}

class PeriodoLectura extends DataClass implements Insertable<PeriodoLectura> {
  final int id;
  final int libroId;
  final DateTime inicio;

  /// Null mientras se está leyendo.
  final DateTime? fin;
  final bool esRelectura;
  final String? nota;

  /// Identidad entre dispositivos (ver [uuidNuevo]).
  final String uuid;

  /// Último cambio, en milisegundos (lo mantiene un disparador).
  final int actualizadoMs;
  const PeriodoLectura({
    required this.id,
    required this.libroId,
    required this.inicio,
    this.fin,
    required this.esRelectura,
    this.nota,
    required this.uuid,
    required this.actualizadoMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['libro_id'] = Variable<int>(libroId);
    map['inicio'] = Variable<DateTime>(inicio);
    if (!nullToAbsent || fin != null) {
      map['fin'] = Variable<DateTime>(fin);
    }
    map['es_relectura'] = Variable<bool>(esRelectura);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['uuid'] = Variable<String>(uuid);
    map['actualizado_ms'] = Variable<int>(actualizadoMs);
    return map;
  }

  PeriodosLecturaCompanion toCompanion(bool nullToAbsent) {
    return PeriodosLecturaCompanion(
      id: Value(id),
      libroId: Value(libroId),
      inicio: Value(inicio),
      fin: fin == null && nullToAbsent ? const Value.absent() : Value(fin),
      esRelectura: Value(esRelectura),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      uuid: Value(uuid),
      actualizadoMs: Value(actualizadoMs),
    );
  }

  factory PeriodoLectura.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeriodoLectura(
      id: serializer.fromJson<int>(json['id']),
      libroId: serializer.fromJson<int>(json['libroId']),
      inicio: serializer.fromJson<DateTime>(json['inicio']),
      fin: serializer.fromJson<DateTime?>(json['fin']),
      esRelectura: serializer.fromJson<bool>(json['esRelectura']),
      nota: serializer.fromJson<String?>(json['nota']),
      uuid: serializer.fromJson<String>(json['uuid']),
      actualizadoMs: serializer.fromJson<int>(json['actualizadoMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libroId': serializer.toJson<int>(libroId),
      'inicio': serializer.toJson<DateTime>(inicio),
      'fin': serializer.toJson<DateTime?>(fin),
      'esRelectura': serializer.toJson<bool>(esRelectura),
      'nota': serializer.toJson<String?>(nota),
      'uuid': serializer.toJson<String>(uuid),
      'actualizadoMs': serializer.toJson<int>(actualizadoMs),
    };
  }

  PeriodoLectura copyWith({
    int? id,
    int? libroId,
    DateTime? inicio,
    Value<DateTime?> fin = const Value.absent(),
    bool? esRelectura,
    Value<String?> nota = const Value.absent(),
    String? uuid,
    int? actualizadoMs,
  }) => PeriodoLectura(
    id: id ?? this.id,
    libroId: libroId ?? this.libroId,
    inicio: inicio ?? this.inicio,
    fin: fin.present ? fin.value : this.fin,
    esRelectura: esRelectura ?? this.esRelectura,
    nota: nota.present ? nota.value : this.nota,
    uuid: uuid ?? this.uuid,
    actualizadoMs: actualizadoMs ?? this.actualizadoMs,
  );
  PeriodoLectura copyWithCompanion(PeriodosLecturaCompanion data) {
    return PeriodoLectura(
      id: data.id.present ? data.id.value : this.id,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      inicio: data.inicio.present ? data.inicio.value : this.inicio,
      fin: data.fin.present ? data.fin.value : this.fin,
      esRelectura: data.esRelectura.present
          ? data.esRelectura.value
          : this.esRelectura,
      nota: data.nota.present ? data.nota.value : this.nota,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      actualizadoMs: data.actualizadoMs.present
          ? data.actualizadoMs.value
          : this.actualizadoMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeriodoLectura(')
          ..write('id: $id, ')
          ..write('libroId: $libroId, ')
          ..write('inicio: $inicio, ')
          ..write('fin: $fin, ')
          ..write('esRelectura: $esRelectura, ')
          ..write('nota: $nota, ')
          ..write('uuid: $uuid, ')
          ..write('actualizadoMs: $actualizadoMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    libroId,
    inicio,
    fin,
    esRelectura,
    nota,
    uuid,
    actualizadoMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeriodoLectura &&
          other.id == this.id &&
          other.libroId == this.libroId &&
          other.inicio == this.inicio &&
          other.fin == this.fin &&
          other.esRelectura == this.esRelectura &&
          other.nota == this.nota &&
          other.uuid == this.uuid &&
          other.actualizadoMs == this.actualizadoMs);
}

class PeriodosLecturaCompanion extends UpdateCompanion<PeriodoLectura> {
  final Value<int> id;
  final Value<int> libroId;
  final Value<DateTime> inicio;
  final Value<DateTime?> fin;
  final Value<bool> esRelectura;
  final Value<String?> nota;
  final Value<String> uuid;
  final Value<int> actualizadoMs;
  const PeriodosLecturaCompanion({
    this.id = const Value.absent(),
    this.libroId = const Value.absent(),
    this.inicio = const Value.absent(),
    this.fin = const Value.absent(),
    this.esRelectura = const Value.absent(),
    this.nota = const Value.absent(),
    this.uuid = const Value.absent(),
    this.actualizadoMs = const Value.absent(),
  });
  PeriodosLecturaCompanion.insert({
    this.id = const Value.absent(),
    required int libroId,
    required DateTime inicio,
    this.fin = const Value.absent(),
    this.esRelectura = const Value.absent(),
    this.nota = const Value.absent(),
    this.uuid = const Value.absent(),
    this.actualizadoMs = const Value.absent(),
  }) : libroId = Value(libroId),
       inicio = Value(inicio);
  static Insertable<PeriodoLectura> custom({
    Expression<int>? id,
    Expression<int>? libroId,
    Expression<DateTime>? inicio,
    Expression<DateTime>? fin,
    Expression<bool>? esRelectura,
    Expression<String>? nota,
    Expression<String>? uuid,
    Expression<int>? actualizadoMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libroId != null) 'libro_id': libroId,
      if (inicio != null) 'inicio': inicio,
      if (fin != null) 'fin': fin,
      if (esRelectura != null) 'es_relectura': esRelectura,
      if (nota != null) 'nota': nota,
      if (uuid != null) 'uuid': uuid,
      if (actualizadoMs != null) 'actualizado_ms': actualizadoMs,
    });
  }

  PeriodosLecturaCompanion copyWith({
    Value<int>? id,
    Value<int>? libroId,
    Value<DateTime>? inicio,
    Value<DateTime?>? fin,
    Value<bool>? esRelectura,
    Value<String?>? nota,
    Value<String>? uuid,
    Value<int>? actualizadoMs,
  }) {
    return PeriodosLecturaCompanion(
      id: id ?? this.id,
      libroId: libroId ?? this.libroId,
      inicio: inicio ?? this.inicio,
      fin: fin ?? this.fin,
      esRelectura: esRelectura ?? this.esRelectura,
      nota: nota ?? this.nota,
      uuid: uuid ?? this.uuid,
      actualizadoMs: actualizadoMs ?? this.actualizadoMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<int>(libroId.value);
    }
    if (inicio.present) {
      map['inicio'] = Variable<DateTime>(inicio.value);
    }
    if (fin.present) {
      map['fin'] = Variable<DateTime>(fin.value);
    }
    if (esRelectura.present) {
      map['es_relectura'] = Variable<bool>(esRelectura.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (actualizadoMs.present) {
      map['actualizado_ms'] = Variable<int>(actualizadoMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodosLecturaCompanion(')
          ..write('id: $id, ')
          ..write('libroId: $libroId, ')
          ..write('inicio: $inicio, ')
          ..write('fin: $fin, ')
          ..write('esRelectura: $esRelectura, ')
          ..write('nota: $nota, ')
          ..write('uuid: $uuid, ')
          ..write('actualizadoMs: $actualizadoMs')
          ..write(')'))
        .toString();
  }
}

class $BorradosTable extends Borrados with TableInfo<$BorradosTable, Borrado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorradosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tablaMeta = const VerificationMeta('tabla');
  @override
  late final GeneratedColumn<String> tabla = GeneratedColumn<String>(
    'tabla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _borradoMsMeta = const VerificationMeta(
    'borradoMs',
  );
  @override
  late final GeneratedColumn<int> borradoMs = GeneratedColumn<int>(
    'borrado_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tabla, clave, borradoMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'borrados';
  @override
  VerificationContext validateIntegrity(
    Insertable<Borrado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tabla')) {
      context.handle(
        _tablaMeta,
        tabla.isAcceptableOrUnknown(data['tabla']!, _tablaMeta),
      );
    } else if (isInserting) {
      context.missing(_tablaMeta);
    }
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('borrado_ms')) {
      context.handle(
        _borradoMsMeta,
        borradoMs.isAcceptableOrUnknown(data['borrado_ms']!, _borradoMsMeta),
      );
    } else if (isInserting) {
      context.missing(_borradoMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tabla, clave};
  @override
  Borrado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Borrado(
      tabla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabla'],
      )!,
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      borradoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}borrado_ms'],
      )!,
    );
  }

  @override
  $BorradosTable createAlias(String alias) {
    return $BorradosTable(attachedDatabase, alias);
  }
}

class Borrado extends DataClass implements Insertable<Borrado> {
  final String tabla;
  final String clave;

  /// Cuándo se borró, en milisegundos.
  final int borradoMs;
  const Borrado({
    required this.tabla,
    required this.clave,
    required this.borradoMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tabla'] = Variable<String>(tabla);
    map['clave'] = Variable<String>(clave);
    map['borrado_ms'] = Variable<int>(borradoMs);
    return map;
  }

  BorradosCompanion toCompanion(bool nullToAbsent) {
    return BorradosCompanion(
      tabla: Value(tabla),
      clave: Value(clave),
      borradoMs: Value(borradoMs),
    );
  }

  factory Borrado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Borrado(
      tabla: serializer.fromJson<String>(json['tabla']),
      clave: serializer.fromJson<String>(json['clave']),
      borradoMs: serializer.fromJson<int>(json['borradoMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tabla': serializer.toJson<String>(tabla),
      'clave': serializer.toJson<String>(clave),
      'borradoMs': serializer.toJson<int>(borradoMs),
    };
  }

  Borrado copyWith({String? tabla, String? clave, int? borradoMs}) => Borrado(
    tabla: tabla ?? this.tabla,
    clave: clave ?? this.clave,
    borradoMs: borradoMs ?? this.borradoMs,
  );
  Borrado copyWithCompanion(BorradosCompanion data) {
    return Borrado(
      tabla: data.tabla.present ? data.tabla.value : this.tabla,
      clave: data.clave.present ? data.clave.value : this.clave,
      borradoMs: data.borradoMs.present ? data.borradoMs.value : this.borradoMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Borrado(')
          ..write('tabla: $tabla, ')
          ..write('clave: $clave, ')
          ..write('borradoMs: $borradoMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tabla, clave, borradoMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Borrado &&
          other.tabla == this.tabla &&
          other.clave == this.clave &&
          other.borradoMs == this.borradoMs);
}

class BorradosCompanion extends UpdateCompanion<Borrado> {
  final Value<String> tabla;
  final Value<String> clave;
  final Value<int> borradoMs;
  final Value<int> rowid;
  const BorradosCompanion({
    this.tabla = const Value.absent(),
    this.clave = const Value.absent(),
    this.borradoMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BorradosCompanion.insert({
    required String tabla,
    required String clave,
    required int borradoMs,
    this.rowid = const Value.absent(),
  }) : tabla = Value(tabla),
       clave = Value(clave),
       borradoMs = Value(borradoMs);
  static Insertable<Borrado> custom({
    Expression<String>? tabla,
    Expression<String>? clave,
    Expression<int>? borradoMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tabla != null) 'tabla': tabla,
      if (clave != null) 'clave': clave,
      if (borradoMs != null) 'borrado_ms': borradoMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BorradosCompanion copyWith({
    Value<String>? tabla,
    Value<String>? clave,
    Value<int>? borradoMs,
    Value<int>? rowid,
  }) {
    return BorradosCompanion(
      tabla: tabla ?? this.tabla,
      clave: clave ?? this.clave,
      borradoMs: borradoMs ?? this.borradoMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tabla.present) {
      map['tabla'] = Variable<String>(tabla.value);
    }
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (borradoMs.present) {
      map['borrado_ms'] = Variable<int>(borradoMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorradosCompanion(')
          ..write('tabla: $tabla, ')
          ..write('clave: $clave, ')
          ..write('borradoMs: $borradoMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnotacionesTable extends Anotaciones
    with TableInfo<$AnotacionesTable, Anotacion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnotacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta(
    'libroId',
  );
  @override
  late final GeneratedColumn<int> libroId = GeneratedColumn<int>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libros (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoAnotacion, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoAnotacion>($AnotacionesTable.$convertertipo);
  static const VerificationMeta _localizadorMeta = const VerificationMeta(
    'localizador',
  );
  @override
  late final GeneratedColumn<String> localizador = GeneratedColumn<String>(
    'localizador',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadaEnMeta = const VerificationMeta(
    'creadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadaEn = GeneratedColumn<DateTime>(
    'creada_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    defaultValue: uuidNuevo,
  );
  static const VerificationMeta _actualizadoMsMeta = const VerificationMeta(
    'actualizadoMs',
  );
  @override
  late final GeneratedColumn<int> actualizadoMs = GeneratedColumn<int>(
    'actualizado_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: ahoraMs,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libroId,
    tipo,
    localizador,
    texto,
    nota,
    color,
    creadaEn,
    uuid,
    actualizadoMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anotaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Anotacion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('libro_id')) {
      context.handle(
        _libroIdMeta,
        libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('localizador')) {
      context.handle(
        _localizadorMeta,
        localizador.isAcceptableOrUnknown(
          data['localizador']!,
          _localizadorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localizadorMeta);
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('creada_en')) {
      context.handle(
        _creadaEnMeta,
        creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta),
      );
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('actualizado_ms')) {
      context.handle(
        _actualizadoMsMeta,
        actualizadoMs.isAcceptableOrUnknown(
          data['actualizado_ms']!,
          _actualizadoMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Anotacion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Anotacion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}libro_id'],
      )!,
      tipo: $AnotacionesTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      localizador: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}localizador'],
      )!,
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
      creadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada_en'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      actualizadoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_ms'],
      )!,
    );
  }

  @override
  $AnotacionesTable createAlias(String alias) {
    return $AnotacionesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoAnotacion, String, String> $convertertipo =
      const EnumNameConverter<TipoAnotacion>(TipoAnotacion.values);
}

class Anotacion extends DataClass implements Insertable<Anotacion> {
  final int id;
  final int libroId;
  final TipoAnotacion tipo;

  /// Localizador del motor: página en PDF, CFI en libros de texto.
  final String localizador;

  /// Texto subrayado, o descripción del lugar en un marcador.
  final String? texto;
  final String? nota;

  /// Color ARGB del subrayado.
  final int? color;
  final DateTime creadaEn;

  /// Identidad entre dispositivos (ver [uuidNuevo]).
  final String uuid;

  /// Último cambio, en milisegundos. Un disparador lo actualiza en cada
  /// UPDATE que no lo fije él mismo.
  final int actualizadoMs;
  const Anotacion({
    required this.id,
    required this.libroId,
    required this.tipo,
    required this.localizador,
    this.texto,
    this.nota,
    this.color,
    required this.creadaEn,
    required this.uuid,
    required this.actualizadoMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['libro_id'] = Variable<int>(libroId);
    {
      map['tipo'] = Variable<String>(
        $AnotacionesTable.$convertertipo.toSql(tipo),
      );
    }
    map['localizador'] = Variable<String>(localizador);
    if (!nullToAbsent || texto != null) {
      map['texto'] = Variable<String>(texto);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    map['creada_en'] = Variable<DateTime>(creadaEn);
    map['uuid'] = Variable<String>(uuid);
    map['actualizado_ms'] = Variable<int>(actualizadoMs);
    return map;
  }

  AnotacionesCompanion toCompanion(bool nullToAbsent) {
    return AnotacionesCompanion(
      id: Value(id),
      libroId: Value(libroId),
      tipo: Value(tipo),
      localizador: Value(localizador),
      texto: texto == null && nullToAbsent
          ? const Value.absent()
          : Value(texto),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      creadaEn: Value(creadaEn),
      uuid: Value(uuid),
      actualizadoMs: Value(actualizadoMs),
    );
  }

  factory Anotacion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Anotacion(
      id: serializer.fromJson<int>(json['id']),
      libroId: serializer.fromJson<int>(json['libroId']),
      tipo: $AnotacionesTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      localizador: serializer.fromJson<String>(json['localizador']),
      texto: serializer.fromJson<String?>(json['texto']),
      nota: serializer.fromJson<String?>(json['nota']),
      color: serializer.fromJson<int?>(json['color']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
      uuid: serializer.fromJson<String>(json['uuid']),
      actualizadoMs: serializer.fromJson<int>(json['actualizadoMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libroId': serializer.toJson<int>(libroId),
      'tipo': serializer.toJson<String>(
        $AnotacionesTable.$convertertipo.toJson(tipo),
      ),
      'localizador': serializer.toJson<String>(localizador),
      'texto': serializer.toJson<String?>(texto),
      'nota': serializer.toJson<String?>(nota),
      'color': serializer.toJson<int?>(color),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
      'uuid': serializer.toJson<String>(uuid),
      'actualizadoMs': serializer.toJson<int>(actualizadoMs),
    };
  }

  Anotacion copyWith({
    int? id,
    int? libroId,
    TipoAnotacion? tipo,
    String? localizador,
    Value<String?> texto = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    Value<int?> color = const Value.absent(),
    DateTime? creadaEn,
    String? uuid,
    int? actualizadoMs,
  }) => Anotacion(
    id: id ?? this.id,
    libroId: libroId ?? this.libroId,
    tipo: tipo ?? this.tipo,
    localizador: localizador ?? this.localizador,
    texto: texto.present ? texto.value : this.texto,
    nota: nota.present ? nota.value : this.nota,
    color: color.present ? color.value : this.color,
    creadaEn: creadaEn ?? this.creadaEn,
    uuid: uuid ?? this.uuid,
    actualizadoMs: actualizadoMs ?? this.actualizadoMs,
  );
  Anotacion copyWithCompanion(AnotacionesCompanion data) {
    return Anotacion(
      id: data.id.present ? data.id.value : this.id,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      localizador: data.localizador.present
          ? data.localizador.value
          : this.localizador,
      texto: data.texto.present ? data.texto.value : this.texto,
      nota: data.nota.present ? data.nota.value : this.nota,
      color: data.color.present ? data.color.value : this.color,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      actualizadoMs: data.actualizadoMs.present
          ? data.actualizadoMs.value
          : this.actualizadoMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Anotacion(')
          ..write('id: $id, ')
          ..write('libroId: $libroId, ')
          ..write('tipo: $tipo, ')
          ..write('localizador: $localizador, ')
          ..write('texto: $texto, ')
          ..write('nota: $nota, ')
          ..write('color: $color, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('uuid: $uuid, ')
          ..write('actualizadoMs: $actualizadoMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    libroId,
    tipo,
    localizador,
    texto,
    nota,
    color,
    creadaEn,
    uuid,
    actualizadoMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Anotacion &&
          other.id == this.id &&
          other.libroId == this.libroId &&
          other.tipo == this.tipo &&
          other.localizador == this.localizador &&
          other.texto == this.texto &&
          other.nota == this.nota &&
          other.color == this.color &&
          other.creadaEn == this.creadaEn &&
          other.uuid == this.uuid &&
          other.actualizadoMs == this.actualizadoMs);
}

class AnotacionesCompanion extends UpdateCompanion<Anotacion> {
  final Value<int> id;
  final Value<int> libroId;
  final Value<TipoAnotacion> tipo;
  final Value<String> localizador;
  final Value<String?> texto;
  final Value<String?> nota;
  final Value<int?> color;
  final Value<DateTime> creadaEn;
  final Value<String> uuid;
  final Value<int> actualizadoMs;
  const AnotacionesCompanion({
    this.id = const Value.absent(),
    this.libroId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.localizador = const Value.absent(),
    this.texto = const Value.absent(),
    this.nota = const Value.absent(),
    this.color = const Value.absent(),
    this.creadaEn = const Value.absent(),
    this.uuid = const Value.absent(),
    this.actualizadoMs = const Value.absent(),
  });
  AnotacionesCompanion.insert({
    this.id = const Value.absent(),
    required int libroId,
    required TipoAnotacion tipo,
    required String localizador,
    this.texto = const Value.absent(),
    this.nota = const Value.absent(),
    this.color = const Value.absent(),
    this.creadaEn = const Value.absent(),
    this.uuid = const Value.absent(),
    this.actualizadoMs = const Value.absent(),
  }) : libroId = Value(libroId),
       tipo = Value(tipo),
       localizador = Value(localizador);
  static Insertable<Anotacion> custom({
    Expression<int>? id,
    Expression<int>? libroId,
    Expression<String>? tipo,
    Expression<String>? localizador,
    Expression<String>? texto,
    Expression<String>? nota,
    Expression<int>? color,
    Expression<DateTime>? creadaEn,
    Expression<String>? uuid,
    Expression<int>? actualizadoMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libroId != null) 'libro_id': libroId,
      if (tipo != null) 'tipo': tipo,
      if (localizador != null) 'localizador': localizador,
      if (texto != null) 'texto': texto,
      if (nota != null) 'nota': nota,
      if (color != null) 'color': color,
      if (creadaEn != null) 'creada_en': creadaEn,
      if (uuid != null) 'uuid': uuid,
      if (actualizadoMs != null) 'actualizado_ms': actualizadoMs,
    });
  }

  AnotacionesCompanion copyWith({
    Value<int>? id,
    Value<int>? libroId,
    Value<TipoAnotacion>? tipo,
    Value<String>? localizador,
    Value<String?>? texto,
    Value<String?>? nota,
    Value<int?>? color,
    Value<DateTime>? creadaEn,
    Value<String>? uuid,
    Value<int>? actualizadoMs,
  }) {
    return AnotacionesCompanion(
      id: id ?? this.id,
      libroId: libroId ?? this.libroId,
      tipo: tipo ?? this.tipo,
      localizador: localizador ?? this.localizador,
      texto: texto ?? this.texto,
      nota: nota ?? this.nota,
      color: color ?? this.color,
      creadaEn: creadaEn ?? this.creadaEn,
      uuid: uuid ?? this.uuid,
      actualizadoMs: actualizadoMs ?? this.actualizadoMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<int>(libroId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $AnotacionesTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (localizador.present) {
      map['localizador'] = Variable<String>(localizador.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<DateTime>(creadaEn.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (actualizadoMs.present) {
      map['actualizado_ms'] = Variable<int>(actualizadoMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnotacionesCompanion(')
          ..write('id: $id, ')
          ..write('libroId: $libroId, ')
          ..write('tipo: $tipo, ')
          ..write('localizador: $localizador, ')
          ..write('texto: $texto, ')
          ..write('nota: $nota, ')
          ..write('color: $color, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('uuid: $uuid, ')
          ..write('actualizadoMs: $actualizadoMs')
          ..write(')'))
        .toString();
  }
}

class $MetasLecturaTable extends MetasLectura
    with TableInfo<$MetasLecturaTable, MetaLectura> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetasLecturaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anioMeta = const VerificationMeta('anio');
  @override
  late final GeneratedColumn<int> anio = GeneratedColumn<int>(
    'anio',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<int> meta = GeneratedColumn<int>(
    'meta',
    aliasedName,
    false,
    check: () => ComparableExpr(meta).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoMsMeta = const VerificationMeta(
    'actualizadoMs',
  );
  @override
  late final GeneratedColumn<int> actualizadoMs = GeneratedColumn<int>(
    'actualizado_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [anio, meta, actualizadoMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metas_lectura';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaLectura> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anio')) {
      context.handle(
        _anioMeta,
        anio.isAcceptableOrUnknown(data['anio']!, _anioMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    } else if (isInserting) {
      context.missing(_metaMeta);
    }
    if (data.containsKey('actualizado_ms')) {
      context.handle(
        _actualizadoMsMeta,
        actualizadoMs.isAcceptableOrUnknown(
          data['actualizado_ms']!,
          _actualizadoMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anio};
  @override
  MetaLectura map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaLectura(
      anio: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anio'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meta'],
      )!,
      actualizadoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_ms'],
      )!,
    );
  }

  @override
  $MetasLecturaTable createAlias(String alias) {
    return $MetasLecturaTable(attachedDatabase, alias);
  }
}

class MetaLectura extends DataClass implements Insertable<MetaLectura> {
  /// Año natural (Dart no admite la ñ en los nombres).
  final int anio;
  final int meta;

  /// Último cambio, en milisegundos. Lo escribe `MetasRepository`.
  final int actualizadoMs;
  const MetaLectura({
    required this.anio,
    required this.meta,
    required this.actualizadoMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anio'] = Variable<int>(anio);
    map['meta'] = Variable<int>(meta);
    map['actualizado_ms'] = Variable<int>(actualizadoMs);
    return map;
  }

  MetasLecturaCompanion toCompanion(bool nullToAbsent) {
    return MetasLecturaCompanion(
      anio: Value(anio),
      meta: Value(meta),
      actualizadoMs: Value(actualizadoMs),
    );
  }

  factory MetaLectura.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaLectura(
      anio: serializer.fromJson<int>(json['anio']),
      meta: serializer.fromJson<int>(json['meta']),
      actualizadoMs: serializer.fromJson<int>(json['actualizadoMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anio': serializer.toJson<int>(anio),
      'meta': serializer.toJson<int>(meta),
      'actualizadoMs': serializer.toJson<int>(actualizadoMs),
    };
  }

  MetaLectura copyWith({int? anio, int? meta, int? actualizadoMs}) =>
      MetaLectura(
        anio: anio ?? this.anio,
        meta: meta ?? this.meta,
        actualizadoMs: actualizadoMs ?? this.actualizadoMs,
      );
  MetaLectura copyWithCompanion(MetasLecturaCompanion data) {
    return MetaLectura(
      anio: data.anio.present ? data.anio.value : this.anio,
      meta: data.meta.present ? data.meta.value : this.meta,
      actualizadoMs: data.actualizadoMs.present
          ? data.actualizadoMs.value
          : this.actualizadoMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaLectura(')
          ..write('anio: $anio, ')
          ..write('meta: $meta, ')
          ..write('actualizadoMs: $actualizadoMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(anio, meta, actualizadoMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaLectura &&
          other.anio == this.anio &&
          other.meta == this.meta &&
          other.actualizadoMs == this.actualizadoMs);
}

class MetasLecturaCompanion extends UpdateCompanion<MetaLectura> {
  final Value<int> anio;
  final Value<int> meta;
  final Value<int> actualizadoMs;
  const MetasLecturaCompanion({
    this.anio = const Value.absent(),
    this.meta = const Value.absent(),
    this.actualizadoMs = const Value.absent(),
  });
  MetasLecturaCompanion.insert({
    this.anio = const Value.absent(),
    required int meta,
    this.actualizadoMs = const Value.absent(),
  }) : meta = Value(meta);
  static Insertable<MetaLectura> custom({
    Expression<int>? anio,
    Expression<int>? meta,
    Expression<int>? actualizadoMs,
  }) {
    return RawValuesInsertable({
      if (anio != null) 'anio': anio,
      if (meta != null) 'meta': meta,
      if (actualizadoMs != null) 'actualizado_ms': actualizadoMs,
    });
  }

  MetasLecturaCompanion copyWith({
    Value<int>? anio,
    Value<int>? meta,
    Value<int>? actualizadoMs,
  }) {
    return MetasLecturaCompanion(
      anio: anio ?? this.anio,
      meta: meta ?? this.meta,
      actualizadoMs: actualizadoMs ?? this.actualizadoMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anio.present) {
      map['anio'] = Variable<int>(anio.value);
    }
    if (meta.present) {
      map['meta'] = Variable<int>(meta.value);
    }
    if (actualizadoMs.present) {
      map['actualizado_ms'] = Variable<int>(actualizadoMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetasLecturaCompanion(')
          ..write('anio: $anio, ')
          ..write('meta: $meta, ')
          ..write('actualizadoMs: $actualizadoMs')
          ..write(')'))
        .toString();
  }
}

class $CarpetasTable extends Carpetas with TableInfo<$CarpetasTable, Carpeta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CarpetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uriMeta = const VerificationMeta('uri');
  @override
  late final GeneratedColumn<String> uri = GeneratedColumn<String>(
    'uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anadidaEnMeta = const VerificationMeta(
    'anadidaEn',
  );
  @override
  late final GeneratedColumn<DateTime> anadidaEn = GeneratedColumn<DateTime>(
    'anadida_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, uri, nombre, anadidaEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'carpetas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Carpeta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uri')) {
      context.handle(
        _uriMeta,
        uri.isAcceptableOrUnknown(data['uri']!, _uriMeta),
      );
    } else if (isInserting) {
      context.missing(_uriMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('anadida_en')) {
      context.handle(
        _anadidaEnMeta,
        anadidaEn.isAcceptableOrUnknown(data['anadida_en']!, _anadidaEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Carpeta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Carpeta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uri'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      anadidaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}anadida_en'],
      )!,
    );
  }

  @override
  $CarpetasTable createAlias(String alias) {
    return $CarpetasTable(attachedDatabase, alias);
  }
}

class Carpeta extends DataClass implements Insertable<Carpeta> {
  final int id;

  /// URI de árbol (content://…) con permiso de lectura persistente.
  final String uri;
  final String nombre;
  final DateTime anadidaEn;
  const Carpeta({
    required this.id,
    required this.uri,
    required this.nombre,
    required this.anadidaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uri'] = Variable<String>(uri);
    map['nombre'] = Variable<String>(nombre);
    map['anadida_en'] = Variable<DateTime>(anadidaEn);
    return map;
  }

  CarpetasCompanion toCompanion(bool nullToAbsent) {
    return CarpetasCompanion(
      id: Value(id),
      uri: Value(uri),
      nombre: Value(nombre),
      anadidaEn: Value(anadidaEn),
    );
  }

  factory Carpeta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Carpeta(
      id: serializer.fromJson<int>(json['id']),
      uri: serializer.fromJson<String>(json['uri']),
      nombre: serializer.fromJson<String>(json['nombre']),
      anadidaEn: serializer.fromJson<DateTime>(json['anadidaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uri': serializer.toJson<String>(uri),
      'nombre': serializer.toJson<String>(nombre),
      'anadidaEn': serializer.toJson<DateTime>(anadidaEn),
    };
  }

  Carpeta copyWith({
    int? id,
    String? uri,
    String? nombre,
    DateTime? anadidaEn,
  }) => Carpeta(
    id: id ?? this.id,
    uri: uri ?? this.uri,
    nombre: nombre ?? this.nombre,
    anadidaEn: anadidaEn ?? this.anadidaEn,
  );
  Carpeta copyWithCompanion(CarpetasCompanion data) {
    return Carpeta(
      id: data.id.present ? data.id.value : this.id,
      uri: data.uri.present ? data.uri.value : this.uri,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      anadidaEn: data.anadidaEn.present ? data.anadidaEn.value : this.anadidaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Carpeta(')
          ..write('id: $id, ')
          ..write('uri: $uri, ')
          ..write('nombre: $nombre, ')
          ..write('anadidaEn: $anadidaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uri, nombre, anadidaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Carpeta &&
          other.id == this.id &&
          other.uri == this.uri &&
          other.nombre == this.nombre &&
          other.anadidaEn == this.anadidaEn);
}

class CarpetasCompanion extends UpdateCompanion<Carpeta> {
  final Value<int> id;
  final Value<String> uri;
  final Value<String> nombre;
  final Value<DateTime> anadidaEn;
  const CarpetasCompanion({
    this.id = const Value.absent(),
    this.uri = const Value.absent(),
    this.nombre = const Value.absent(),
    this.anadidaEn = const Value.absent(),
  });
  CarpetasCompanion.insert({
    this.id = const Value.absent(),
    required String uri,
    required String nombre,
    this.anadidaEn = const Value.absent(),
  }) : uri = Value(uri),
       nombre = Value(nombre);
  static Insertable<Carpeta> custom({
    Expression<int>? id,
    Expression<String>? uri,
    Expression<String>? nombre,
    Expression<DateTime>? anadidaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uri != null) 'uri': uri,
      if (nombre != null) 'nombre': nombre,
      if (anadidaEn != null) 'anadida_en': anadidaEn,
    });
  }

  CarpetasCompanion copyWith({
    Value<int>? id,
    Value<String>? uri,
    Value<String>? nombre,
    Value<DateTime>? anadidaEn,
  }) {
    return CarpetasCompanion(
      id: id ?? this.id,
      uri: uri ?? this.uri,
      nombre: nombre ?? this.nombre,
      anadidaEn: anadidaEn ?? this.anadidaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uri.present) {
      map['uri'] = Variable<String>(uri.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (anadidaEn.present) {
      map['anadida_en'] = Variable<DateTime>(anadidaEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CarpetasCompanion(')
          ..write('id: $id, ')
          ..write('uri: $uri, ')
          ..write('nombre: $nombre, ')
          ..write('anadidaEn: $anadidaEn')
          ..write(')'))
        .toString();
  }
}

class $PreferenciasTable extends Preferencias
    with TableInfo<$PreferenciasTable, Preferencia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferenciasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferencias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preferencia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  Preferencia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preferencia(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $PreferenciasTable createAlias(String alias) {
    return $PreferenciasTable(attachedDatabase, alias);
  }
}

class Preferencia extends DataClass implements Insertable<Preferencia> {
  final String clave;
  final String valor;
  const Preferencia({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  PreferenciasCompanion toCompanion(bool nullToAbsent) {
    return PreferenciasCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory Preferencia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preferencia(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  Preferencia copyWith({String? clave, String? valor}) =>
      Preferencia(clave: clave ?? this.clave, valor: valor ?? this.valor);
  Preferencia copyWithCompanion(PreferenciasCompanion data) {
    return Preferencia(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preferencia(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preferencia &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class PreferenciasCompanion extends UpdateCompanion<Preferencia> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const PreferenciasCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferenciasCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<Preferencia> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferenciasCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return PreferenciasCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferenciasCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SesionesLecturaTable extends SesionesLectura
    with TableInfo<$SesionesLecturaTable, SesionLectura> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SesionesLecturaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta(
    'libroId',
  );
  @override
  late final GeneratedColumn<int> libroId = GeneratedColumn<int>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _inicioMeta = const VerificationMeta('inicio');
  @override
  late final GeneratedColumn<DateTime> inicio = GeneratedColumn<DateTime>(
    'inicio',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _segundosMeta = const VerificationMeta(
    'segundos',
  );
  @override
  late final GeneratedColumn<int> segundos = GeneratedColumn<int>(
    'segundos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unidadesMeta = const VerificationMeta(
    'unidades',
  );
  @override
  late final GeneratedColumn<int> unidades = GeneratedColumn<int>(
    'unidades',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    defaultValue: uuidNuevo,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libroId,
    inicio,
    segundos,
    unidades,
    uuid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sesiones_lectura';
  @override
  VerificationContext validateIntegrity(
    Insertable<SesionLectura> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('libro_id')) {
      context.handle(
        _libroIdMeta,
        libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('inicio')) {
      context.handle(
        _inicioMeta,
        inicio.isAcceptableOrUnknown(data['inicio']!, _inicioMeta),
      );
    } else if (isInserting) {
      context.missing(_inicioMeta);
    }
    if (data.containsKey('segundos')) {
      context.handle(
        _segundosMeta,
        segundos.isAcceptableOrUnknown(data['segundos']!, _segundosMeta),
      );
    } else if (isInserting) {
      context.missing(_segundosMeta);
    }
    if (data.containsKey('unidades')) {
      context.handle(
        _unidadesMeta,
        unidades.isAcceptableOrUnknown(data['unidades']!, _unidadesMeta),
      );
    } else if (isInserting) {
      context.missing(_unidadesMeta);
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SesionLectura map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SesionLectura(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}libro_id'],
      )!,
      inicio: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}inicio'],
      )!,
      segundos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segundos'],
      )!,
      unidades: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unidades'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
    );
  }

  @override
  $SesionesLecturaTable createAlias(String alias) {
    return $SesionesLecturaTable(attachedDatabase, alias);
  }
}

class SesionLectura extends DataClass implements Insertable<SesionLectura> {
  final int id;
  final int libroId;
  final DateTime inicio;

  /// Tiempo con el lector en primer plano.
  final int segundos;

  /// Páginas (o ubicaciones) avanzadas durante la sesión.
  final int unidades;

  /// Identidad entre dispositivos. Una sesión solo crece mientras se lee:
  /// al combinar dos copias se queda la de más segundos.
  final String uuid;
  const SesionLectura({
    required this.id,
    required this.libroId,
    required this.inicio,
    required this.segundos,
    required this.unidades,
    required this.uuid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['libro_id'] = Variable<int>(libroId);
    map['inicio'] = Variable<DateTime>(inicio);
    map['segundos'] = Variable<int>(segundos);
    map['unidades'] = Variable<int>(unidades);
    map['uuid'] = Variable<String>(uuid);
    return map;
  }

  SesionesLecturaCompanion toCompanion(bool nullToAbsent) {
    return SesionesLecturaCompanion(
      id: Value(id),
      libroId: Value(libroId),
      inicio: Value(inicio),
      segundos: Value(segundos),
      unidades: Value(unidades),
      uuid: Value(uuid),
    );
  }

  factory SesionLectura.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SesionLectura(
      id: serializer.fromJson<int>(json['id']),
      libroId: serializer.fromJson<int>(json['libroId']),
      inicio: serializer.fromJson<DateTime>(json['inicio']),
      segundos: serializer.fromJson<int>(json['segundos']),
      unidades: serializer.fromJson<int>(json['unidades']),
      uuid: serializer.fromJson<String>(json['uuid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libroId': serializer.toJson<int>(libroId),
      'inicio': serializer.toJson<DateTime>(inicio),
      'segundos': serializer.toJson<int>(segundos),
      'unidades': serializer.toJson<int>(unidades),
      'uuid': serializer.toJson<String>(uuid),
    };
  }

  SesionLectura copyWith({
    int? id,
    int? libroId,
    DateTime? inicio,
    int? segundos,
    int? unidades,
    String? uuid,
  }) => SesionLectura(
    id: id ?? this.id,
    libroId: libroId ?? this.libroId,
    inicio: inicio ?? this.inicio,
    segundos: segundos ?? this.segundos,
    unidades: unidades ?? this.unidades,
    uuid: uuid ?? this.uuid,
  );
  SesionLectura copyWithCompanion(SesionesLecturaCompanion data) {
    return SesionLectura(
      id: data.id.present ? data.id.value : this.id,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      inicio: data.inicio.present ? data.inicio.value : this.inicio,
      segundos: data.segundos.present ? data.segundos.value : this.segundos,
      unidades: data.unidades.present ? data.unidades.value : this.unidades,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SesionLectura(')
          ..write('id: $id, ')
          ..write('libroId: $libroId, ')
          ..write('inicio: $inicio, ')
          ..write('segundos: $segundos, ')
          ..write('unidades: $unidades, ')
          ..write('uuid: $uuid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, libroId, inicio, segundos, unidades, uuid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SesionLectura &&
          other.id == this.id &&
          other.libroId == this.libroId &&
          other.inicio == this.inicio &&
          other.segundos == this.segundos &&
          other.unidades == this.unidades &&
          other.uuid == this.uuid);
}

class SesionesLecturaCompanion extends UpdateCompanion<SesionLectura> {
  final Value<int> id;
  final Value<int> libroId;
  final Value<DateTime> inicio;
  final Value<int> segundos;
  final Value<int> unidades;
  final Value<String> uuid;
  const SesionesLecturaCompanion({
    this.id = const Value.absent(),
    this.libroId = const Value.absent(),
    this.inicio = const Value.absent(),
    this.segundos = const Value.absent(),
    this.unidades = const Value.absent(),
    this.uuid = const Value.absent(),
  });
  SesionesLecturaCompanion.insert({
    this.id = const Value.absent(),
    required int libroId,
    required DateTime inicio,
    required int segundos,
    required int unidades,
    this.uuid = const Value.absent(),
  }) : libroId = Value(libroId),
       inicio = Value(inicio),
       segundos = Value(segundos),
       unidades = Value(unidades);
  static Insertable<SesionLectura> custom({
    Expression<int>? id,
    Expression<int>? libroId,
    Expression<DateTime>? inicio,
    Expression<int>? segundos,
    Expression<int>? unidades,
    Expression<String>? uuid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libroId != null) 'libro_id': libroId,
      if (inicio != null) 'inicio': inicio,
      if (segundos != null) 'segundos': segundos,
      if (unidades != null) 'unidades': unidades,
      if (uuid != null) 'uuid': uuid,
    });
  }

  SesionesLecturaCompanion copyWith({
    Value<int>? id,
    Value<int>? libroId,
    Value<DateTime>? inicio,
    Value<int>? segundos,
    Value<int>? unidades,
    Value<String>? uuid,
  }) {
    return SesionesLecturaCompanion(
      id: id ?? this.id,
      libroId: libroId ?? this.libroId,
      inicio: inicio ?? this.inicio,
      segundos: segundos ?? this.segundos,
      unidades: unidades ?? this.unidades,
      uuid: uuid ?? this.uuid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<int>(libroId.value);
    }
    if (inicio.present) {
      map['inicio'] = Variable<DateTime>(inicio.value);
    }
    if (segundos.present) {
      map['segundos'] = Variable<int>(segundos.value);
    }
    if (unidades.present) {
      map['unidades'] = Variable<int>(unidades.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SesionesLecturaCompanion(')
          ..write('id: $id, ')
          ..write('libroId: $libroId, ')
          ..write('inicio: $inicio, ')
          ..write('segundos: $segundos, ')
          ..write('unidades: $unidades, ')
          ..write('uuid: $uuid')
          ..write(')'))
        .toString();
  }
}

class $ProgresoLecturaTable extends ProgresoLectura
    with TableInfo<$ProgresoLecturaTable, Progreso> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgresoLecturaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _libroIdMeta = const VerificationMeta(
    'libroId',
  );
  @override
  late final GeneratedColumn<int> libroId = GeneratedColumn<int>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _posicionMeta = const VerificationMeta(
    'posicion',
  );
  @override
  late final GeneratedColumn<String> posicion = GeneratedColumn<String>(
    'posicion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progresoMeta = const VerificationMeta(
    'progreso',
  );
  @override
  late final GeneratedColumn<double> progreso = GeneratedColumn<double>(
    'progreso',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    libroId,
    posicion,
    progreso,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progreso_lectura';
  @override
  VerificationContext validateIntegrity(
    Insertable<Progreso> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('libro_id')) {
      context.handle(
        _libroIdMeta,
        libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta),
      );
    }
    if (data.containsKey('posicion')) {
      context.handle(
        _posicionMeta,
        posicion.isAcceptableOrUnknown(data['posicion']!, _posicionMeta),
      );
    } else if (isInserting) {
      context.missing(_posicionMeta);
    }
    if (data.containsKey('progreso')) {
      context.handle(
        _progresoMeta,
        progreso.isAcceptableOrUnknown(data['progreso']!, _progresoMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {libroId};
  @override
  Progreso map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Progreso(
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}libro_id'],
      )!,
      posicion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posicion'],
      )!,
      progreso: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progreso'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $ProgresoLecturaTable createAlias(String alias) {
    return $ProgresoLecturaTable(attachedDatabase, alias);
  }
}

class Progreso extends DataClass implements Insertable<Progreso> {
  final int libroId;

  /// Localizador del motor de su formato (en PDF, el número de página).
  final String posicion;

  /// Avance de la lectura, de 0 a 1.
  final double progreso;
  final DateTime actualizadoEn;
  const Progreso({
    required this.libroId,
    required this.posicion,
    required this.progreso,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['libro_id'] = Variable<int>(libroId);
    map['posicion'] = Variable<String>(posicion);
    map['progreso'] = Variable<double>(progreso);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    return map;
  }

  ProgresoLecturaCompanion toCompanion(bool nullToAbsent) {
    return ProgresoLecturaCompanion(
      libroId: Value(libroId),
      posicion: Value(posicion),
      progreso: Value(progreso),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory Progreso.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Progreso(
      libroId: serializer.fromJson<int>(json['libroId']),
      posicion: serializer.fromJson<String>(json['posicion']),
      progreso: serializer.fromJson<double>(json['progreso']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'libroId': serializer.toJson<int>(libroId),
      'posicion': serializer.toJson<String>(posicion),
      'progreso': serializer.toJson<double>(progreso),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  Progreso copyWith({
    int? libroId,
    String? posicion,
    double? progreso,
    DateTime? actualizadoEn,
  }) => Progreso(
    libroId: libroId ?? this.libroId,
    posicion: posicion ?? this.posicion,
    progreso: progreso ?? this.progreso,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  Progreso copyWithCompanion(ProgresoLecturaCompanion data) {
    return Progreso(
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      posicion: data.posicion.present ? data.posicion.value : this.posicion,
      progreso: data.progreso.present ? data.progreso.value : this.progreso,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Progreso(')
          ..write('libroId: $libroId, ')
          ..write('posicion: $posicion, ')
          ..write('progreso: $progreso, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(libroId, posicion, progreso, actualizadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Progreso &&
          other.libroId == this.libroId &&
          other.posicion == this.posicion &&
          other.progreso == this.progreso &&
          other.actualizadoEn == this.actualizadoEn);
}

class ProgresoLecturaCompanion extends UpdateCompanion<Progreso> {
  final Value<int> libroId;
  final Value<String> posicion;
  final Value<double> progreso;
  final Value<DateTime> actualizadoEn;
  const ProgresoLecturaCompanion({
    this.libroId = const Value.absent(),
    this.posicion = const Value.absent(),
    this.progreso = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  });
  ProgresoLecturaCompanion.insert({
    this.libroId = const Value.absent(),
    required String posicion,
    this.progreso = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  }) : posicion = Value(posicion);
  static Insertable<Progreso> custom({
    Expression<int>? libroId,
    Expression<String>? posicion,
    Expression<double>? progreso,
    Expression<DateTime>? actualizadoEn,
  }) {
    return RawValuesInsertable({
      if (libroId != null) 'libro_id': libroId,
      if (posicion != null) 'posicion': posicion,
      if (progreso != null) 'progreso': progreso,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
    });
  }

  ProgresoLecturaCompanion copyWith({
    Value<int>? libroId,
    Value<String>? posicion,
    Value<double>? progreso,
    Value<DateTime>? actualizadoEn,
  }) {
    return ProgresoLecturaCompanion(
      libroId: libroId ?? this.libroId,
      posicion: posicion ?? this.posicion,
      progreso: progreso ?? this.progreso,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (libroId.present) {
      map['libro_id'] = Variable<int>(libroId.value);
    }
    if (posicion.present) {
      map['posicion'] = Variable<String>(posicion.value);
    }
    if (progreso.present) {
      map['progreso'] = Variable<double>(progreso.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgresoLecturaCompanion(')
          ..write('libroId: $libroId, ')
          ..write('posicion: $posicion, ')
          ..write('progreso: $progreso, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }
}

class $DatosPendientesTable extends DatosPendientes
    with TableInfo<$DatosPendientesTable, DatoPendiente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DatosPendientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _datosMeta = const VerificationMeta('datos');
  @override
  late final GeneratedColumn<String> datos = GeneratedColumn<String>(
    'datos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recibidoMsMeta = const VerificationMeta(
    'recibidoMs',
  );
  @override
  late final GeneratedColumn<int> recibidoMs = GeneratedColumn<int>(
    'recibido_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [hash, datos, recibidoMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'datos_pendientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DatoPendiente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    if (data.containsKey('datos')) {
      context.handle(
        _datosMeta,
        datos.isAcceptableOrUnknown(data['datos']!, _datosMeta),
      );
    } else if (isInserting) {
      context.missing(_datosMeta);
    }
    if (data.containsKey('recibido_ms')) {
      context.handle(
        _recibidoMsMeta,
        recibidoMs.isAcceptableOrUnknown(data['recibido_ms']!, _recibidoMsMeta),
      );
    } else if (isInserting) {
      context.missing(_recibidoMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hash};
  @override
  DatoPendiente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DatoPendiente(
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      )!,
      datos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}datos'],
      )!,
      recibidoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recibido_ms'],
      )!,
    );
  }

  @override
  $DatosPendientesTable createAlias(String alias) {
    return $DatosPendientesTable(attachedDatabase, alias);
  }
}

class DatoPendiente extends DataClass implements Insertable<DatoPendiente> {
  /// `libros.hash_parcial` del libro.
  final String hash;

  /// Los datos del libro en el formato del respaldo (JSON).
  final String datos;
  final int recibidoMs;
  const DatoPendiente({
    required this.hash,
    required this.datos,
    required this.recibidoMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hash'] = Variable<String>(hash);
    map['datos'] = Variable<String>(datos);
    map['recibido_ms'] = Variable<int>(recibidoMs);
    return map;
  }

  DatosPendientesCompanion toCompanion(bool nullToAbsent) {
    return DatosPendientesCompanion(
      hash: Value(hash),
      datos: Value(datos),
      recibidoMs: Value(recibidoMs),
    );
  }

  factory DatoPendiente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DatoPendiente(
      hash: serializer.fromJson<String>(json['hash']),
      datos: serializer.fromJson<String>(json['datos']),
      recibidoMs: serializer.fromJson<int>(json['recibidoMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hash': serializer.toJson<String>(hash),
      'datos': serializer.toJson<String>(datos),
      'recibidoMs': serializer.toJson<int>(recibidoMs),
    };
  }

  DatoPendiente copyWith({String? hash, String? datos, int? recibidoMs}) =>
      DatoPendiente(
        hash: hash ?? this.hash,
        datos: datos ?? this.datos,
        recibidoMs: recibidoMs ?? this.recibidoMs,
      );
  DatoPendiente copyWithCompanion(DatosPendientesCompanion data) {
    return DatoPendiente(
      hash: data.hash.present ? data.hash.value : this.hash,
      datos: data.datos.present ? data.datos.value : this.datos,
      recibidoMs: data.recibidoMs.present
          ? data.recibidoMs.value
          : this.recibidoMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DatoPendiente(')
          ..write('hash: $hash, ')
          ..write('datos: $datos, ')
          ..write('recibidoMs: $recibidoMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hash, datos, recibidoMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatoPendiente &&
          other.hash == this.hash &&
          other.datos == this.datos &&
          other.recibidoMs == this.recibidoMs);
}

class DatosPendientesCompanion extends UpdateCompanion<DatoPendiente> {
  final Value<String> hash;
  final Value<String> datos;
  final Value<int> recibidoMs;
  final Value<int> rowid;
  const DatosPendientesCompanion({
    this.hash = const Value.absent(),
    this.datos = const Value.absent(),
    this.recibidoMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DatosPendientesCompanion.insert({
    required String hash,
    required String datos,
    required int recibidoMs,
    this.rowid = const Value.absent(),
  }) : hash = Value(hash),
       datos = Value(datos),
       recibidoMs = Value(recibidoMs);
  static Insertable<DatoPendiente> custom({
    Expression<String>? hash,
    Expression<String>? datos,
    Expression<int>? recibidoMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hash != null) 'hash': hash,
      if (datos != null) 'datos': datos,
      if (recibidoMs != null) 'recibido_ms': recibidoMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DatosPendientesCompanion copyWith({
    Value<String>? hash,
    Value<String>? datos,
    Value<int>? recibidoMs,
    Value<int>? rowid,
  }) {
    return DatosPendientesCompanion(
      hash: hash ?? this.hash,
      datos: datos ?? this.datos,
      recibidoMs: recibidoMs ?? this.recibidoMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (datos.present) {
      map['datos'] = Variable<String>(datos.value);
    }
    if (recibidoMs.present) {
      map['recibido_ms'] = Variable<int>(recibidoMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DatosPendientesCompanion(')
          ..write('hash: $hash, ')
          ..write('datos: $datos, ')
          ..write('recibidoMs: $recibidoMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LibrosTable libros = $LibrosTable(this);
  late final Trigger librosMarcaEstado = Trigger(
    'CREATE TRIGGER libros_marca_estado AFTER UPDATE OF estado ON libros WHEN OLD.estado IS NOT NEW.estado AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.estado\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_estado',
  );
  late final Trigger librosMarcaPuntaje = Trigger(
    'CREATE TRIGGER libros_marca_puntaje AFTER UPDATE OF puntaje ON libros WHEN OLD.puntaje IS NOT NEW.puntaje AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.puntaje\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_puntaje',
  );
  late final Trigger librosMarcaFavorito = Trigger(
    'CREATE TRIGGER libros_marca_favorito AFTER UPDATE OF favorito ON libros WHEN OLD.favorito IS NOT NEW.favorito AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.favorito\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_favorito',
  );
  late final Trigger librosMarcaTitulo = Trigger(
    'CREATE TRIGGER libros_marca_titulo AFTER UPDATE OF titulo_personalizado ON libros WHEN OLD.titulo_personalizado IS NOT NEW.titulo_personalizado AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.tituloPersonalizado\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_titulo',
  );
  late final Trigger librosMarcaAutor = Trigger(
    'CREATE TRIGGER libros_marca_autor AFTER UPDATE OF autor_personalizado ON libros WHEN OLD.autor_personalizado IS NOT NEW.autor_personalizado AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.autorPersonalizado\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_autor',
  );
  late final Trigger librosMarcaPortada = Trigger(
    'CREATE TRIGGER libros_marca_portada AFTER UPDATE OF ruta_portada_personalizada ON libros WHEN OLD.ruta_portada_personalizada IS NOT NEW.ruta_portada_personalizada AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.portada\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_portada',
  );
  late final Trigger librosMarcaPaginas = Trigger(
    'CREATE TRIGGER libros_marca_paginas AFTER UPDATE OF numero_paginas ON libros WHEN OLD.numero_paginas IS NOT NEW.numero_paginas AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.numeroPaginas\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_paginas',
  );
  late final Trigger librosMarcaIsbn = Trigger(
    'CREATE TRIGGER libros_marca_isbn AFTER UPDATE OF isbn ON libros WHEN OLD.isbn IS NOT NEW.isbn AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.isbn\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_isbn',
  );
  late final Trigger librosMarcaAjustes = Trigger(
    'CREATE TRIGGER libros_marca_ajustes AFTER UPDATE OF ajustes_propios ON libros WHEN OLD.ajustes_propios IS NOT NEW.ajustes_propios AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.ajustesPropios\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_ajustes',
  );
  late final Trigger librosMarcaQuitado = Trigger(
    'CREATE TRIGGER libros_marca_quitado AFTER UPDATE OF quitado ON libros WHEN OLD.quitado IS NOT NEW.quitado AND OLD.marcas IS NEW.marcas BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.quitado\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.id;END',
    'libros_marca_quitado',
  );
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $LibrosCategoriasTable librosCategorias = $LibrosCategoriasTable(
    this,
  );
  late final Trigger librosCategoriasAlta = Trigger(
    'CREATE TRIGGER libros_categorias_alta AFTER INSERT ON libros_categorias BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.categorias\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.libro_id;END',
    'libros_categorias_alta',
  );
  late final Trigger librosCategoriasBaja = Trigger(
    'CREATE TRIGGER libros_categorias_baja AFTER DELETE ON libros_categorias BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.categorias\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = OLD.libro_id;END',
    'libros_categorias_baja',
  );
  late final $ColeccionesTable colecciones = $ColeccionesTable(this);
  late final $LibrosColeccionesTable librosColecciones =
      $LibrosColeccionesTable(this);
  late final Trigger librosColeccionesAlta = Trigger(
    'CREATE TRIGGER libros_colecciones_alta AFTER INSERT ON libros_colecciones BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.colecciones\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = NEW.libro_id;END',
    'libros_colecciones_alta',
  );
  late final Trigger librosColeccionesBaja = Trigger(
    'CREATE TRIGGER libros_colecciones_baja AFTER DELETE ON libros_colecciones BEGIN UPDATE libros SET marcas = json_set(marcas, \'\$.colecciones\', CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER)) WHERE id = OLD.libro_id;END',
    'libros_colecciones_baja',
  );
  late final $PeriodosLecturaTable periodosLectura = $PeriodosLecturaTable(
    this,
  );
  late final Trigger periodosActualizado = Trigger(
    'CREATE TRIGGER periodos_actualizado AFTER UPDATE ON periodos_lectura WHEN OLD.actualizado_ms IS NEW.actualizado_ms BEGIN UPDATE periodos_lectura SET actualizado_ms = CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER) WHERE id = NEW.id;END',
    'periodos_actualizado',
  );
  late final $BorradosTable borrados = $BorradosTable(this);
  late final Trigger periodosBorrado = Trigger(
    'CREATE TRIGGER periodos_borrado AFTER DELETE ON periodos_lectura WHEN EXISTS (SELECT 1 FROM libros WHERE id = OLD.libro_id) BEGIN INSERT OR REPLACE INTO borrados (tabla, clave, borrado_ms) VALUES (\'periodos\', OLD.uuid, CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER));END',
    'periodos_borrado',
  );
  late final Trigger periodosRepuesto = Trigger(
    'CREATE TRIGGER periodos_repuesto AFTER INSERT ON periodos_lectura BEGIN DELETE FROM borrados WHERE tabla = \'periodos\' AND clave = NEW.uuid;END',
    'periodos_repuesto',
  );
  late final $AnotacionesTable anotaciones = $AnotacionesTable(this);
  late final Trigger anotacionesActualizado = Trigger(
    'CREATE TRIGGER anotaciones_actualizado AFTER UPDATE ON anotaciones WHEN OLD.actualizado_ms IS NEW.actualizado_ms BEGIN UPDATE anotaciones SET actualizado_ms = CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER) WHERE id = NEW.id;END',
    'anotaciones_actualizado',
  );
  late final Trigger anotacionesBorrado = Trigger(
    'CREATE TRIGGER anotaciones_borrado AFTER DELETE ON anotaciones WHEN EXISTS (SELECT 1 FROM libros WHERE id = OLD.libro_id) BEGIN INSERT OR REPLACE INTO borrados (tabla, clave, borrado_ms) VALUES (\'anotaciones\', OLD.uuid, CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER));END',
    'anotaciones_borrado',
  );
  late final Trigger anotacionesRepuesta = Trigger(
    'CREATE TRIGGER anotaciones_repuesta AFTER INSERT ON anotaciones BEGIN DELETE FROM borrados WHERE tabla = \'anotaciones\' AND clave = NEW.uuid;END',
    'anotaciones_repuesta',
  );
  late final Trigger coleccionesBorrado = Trigger(
    'CREATE TRIGGER colecciones_borrado AFTER DELETE ON colecciones BEGIN INSERT OR REPLACE INTO borrados (tabla, clave, borrado_ms) VALUES (\'colecciones\', OLD.clave, CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER));END',
    'colecciones_borrado',
  );
  late final Trigger coleccionesAlta = Trigger(
    'CREATE TRIGGER colecciones_alta AFTER INSERT ON colecciones BEGIN DELETE FROM borrados WHERE tabla = \'colecciones\' AND clave = NEW.clave;END',
    'colecciones_alta',
  );
  late final $MetasLecturaTable metasLectura = $MetasLecturaTable(this);
  late final Trigger metasBorrado = Trigger(
    'CREATE TRIGGER metas_borrado AFTER DELETE ON metas_lectura BEGIN INSERT OR REPLACE INTO borrados (tabla, clave, borrado_ms) VALUES (\'metas\', CAST(OLD.anio AS TEXT), CAST((julianday(\'now\') - 2440587.5)* 86400000 AS INTEGER));END',
    'metas_borrado',
  );
  late final Trigger metasAlta = Trigger(
    'CREATE TRIGGER metas_alta AFTER INSERT ON metas_lectura BEGIN DELETE FROM borrados WHERE tabla = \'metas\' AND clave = CAST(NEW.anio AS TEXT);END',
    'metas_alta',
  );
  late final $CarpetasTable carpetas = $CarpetasTable(this);
  late final $PreferenciasTable preferencias = $PreferenciasTable(this);
  late final $SesionesLecturaTable sesionesLectura = $SesionesLecturaTable(
    this,
  );
  late final $ProgresoLecturaTable progresoLectura = $ProgresoLecturaTable(
    this,
  );
  late final $DatosPendientesTable datosPendientes = $DatosPendientesTable(
    this,
  );
  late final Index librosFormato = Index(
    'libros_formato',
    'CREATE INDEX libros_formato ON libros (formato)',
  );
  late final Index librosEstado = Index(
    'libros_estado',
    'CREATE INDEX libros_estado ON libros (estado)',
  );
  late final Index librosFavorito = Index(
    'libros_favorito',
    'CREATE INDEX libros_favorito ON libros (favorito)',
  );
  late final Index librosAnadidoEn = Index(
    'libros_anadido_en',
    'CREATE INDEX libros_anadido_en ON libros (anadido_en)',
  );
  late final Index librosUltimaLectura = Index(
    'libros_ultima_lectura',
    'CREATE INDEX libros_ultima_lectura ON libros (ultima_lectura)',
  );
  late final Index periodosLecturaLibro = Index(
    'periodos_lectura_libro',
    'CREATE INDEX periodos_lectura_libro ON periodos_lectura (libro_id)',
  );
  late final Index periodosLecturaAbierto = Index(
    'periodos_lectura_abierto',
    'CREATE UNIQUE INDEX periodos_lectura_abierto ON periodos_lectura (libro_id) WHERE fin IS NULL',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    libros,
    librosMarcaEstado,
    librosMarcaPuntaje,
    librosMarcaFavorito,
    librosMarcaTitulo,
    librosMarcaAutor,
    librosMarcaPortada,
    librosMarcaPaginas,
    librosMarcaIsbn,
    librosMarcaAjustes,
    librosMarcaQuitado,
    categorias,
    librosCategorias,
    librosCategoriasAlta,
    librosCategoriasBaja,
    colecciones,
    librosColecciones,
    librosColeccionesAlta,
    librosColeccionesBaja,
    periodosLectura,
    periodosActualizado,
    borrados,
    periodosBorrado,
    periodosRepuesto,
    anotaciones,
    anotacionesActualizado,
    anotacionesBorrado,
    anotacionesRepuesta,
    coleccionesBorrado,
    coleccionesAlta,
    metasLectura,
    metasBorrado,
    metasAlta,
    carpetas,
    preferencias,
    sesionesLectura,
    progresoLectura,
    datosPendientes,
    librosFormato,
    librosEstado,
    librosFavorito,
    librosAnadidoEn,
    librosUltimaLectura,
    periodosLecturaLibro,
    periodosLecturaAbierto,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('libros_categorias', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categorias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('libros_categorias', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros_categorias',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros_categorias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('libros_colecciones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'colecciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('libros_colecciones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros_colecciones',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros_colecciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('libros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('periodos_lectura', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'periodos_lectura',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('periodos_lectura', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'periodos_lectura',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'periodos_lectura',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('anotaciones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'anotaciones',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('anotaciones', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'anotaciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'anotaciones',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'colecciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'colecciones',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'metas_lectura',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'metas_lectura',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('borrados', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sesiones_lectura', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('progreso_lectura', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LibrosTableCreateCompanionBuilder = LibrosCompanion Function({
  Value<int> id,
  required String ruta,
  required String carpeta,
  required String nombreArchivo,
  required FormatoLibro formato,
  required int tamano,
  required int modificadoMs,
  Value<String?> hashParcial,
  required String titulo,
  Value<String?> autor,
  Value<String?> rutaPortada,
  Value<bool> portadaPendiente,
  Value<DateTime> anadidoEn,
  Value<DateTime?> ultimaLectura,
  Value<String?> ajustesPropios,
  Value<EstadoLectura?> estado,
  Value<double?> puntaje,
  Value<String?> tituloPersonalizado,
  Value<String?> autorPersonalizado,
  Value<String?> rutaPortadaPersonalizada,
  Value<int?> numeroPaginas,
  Value<String?> isbn,
  Value<bool> favorito,
  Value<bool> quitado,
  Value<DateTime?> noDisponibleDesde,
  Value<String> marcas,
});
typedef $$LibrosTableUpdateCompanionBuilder = LibrosCompanion Function({
  Value<int> id,
  Value<String> ruta,
  Value<String> carpeta,
  Value<String> nombreArchivo,
  Value<FormatoLibro> formato,
  Value<int> tamano,
  Value<int> modificadoMs,
  Value<String?> hashParcial,
  Value<String> titulo,
  Value<String?> autor,
  Value<String?> rutaPortada,
  Value<bool> portadaPendiente,
  Value<DateTime> anadidoEn,
  Value<DateTime?> ultimaLectura,
  Value<String?> ajustesPropios,
  Value<EstadoLectura?> estado,
  Value<double?> puntaje,
  Value<String?> tituloPersonalizado,
  Value<String?> autorPersonalizado,
  Value<String?> rutaPortadaPersonalizada,
  Value<int?> numeroPaginas,
  Value<String?> isbn,
  Value<bool> favorito,
  Value<bool> quitado,
  Value<DateTime?> noDisponibleDesde,
  Value<String> marcas,
});

final class $$LibrosTableReferences
    extends BaseReferences<_$AppDatabase, $LibrosTable, Libro> {
  $$LibrosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LibrosCategoriasTable, List<LibroEnCategoria>>
  _librosCategoriasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.librosCategorias,
    aliasName: 'libros__id__libros_categorias__libro_id',
  );

  $$LibrosCategoriasTableProcessedTableManager get librosCategoriasRefs {
    final manager = $$LibrosCategoriasTableTableManager(
      $_db,
      $_db.librosCategorias,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _librosCategoriasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LibrosColeccionesTable, List<LibroEnColeccion>>
  _librosColeccionesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.librosColecciones,
        aliasName: 'libros__id__libros_colecciones__libro_id',
      );

  $$LibrosColeccionesTableProcessedTableManager get librosColeccionesRefs {
    final manager = $$LibrosColeccionesTableTableManager(
      $_db,
      $_db.librosColecciones,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _librosColeccionesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PeriodosLecturaTable, List<PeriodoLectura>>
  _periodosLecturaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.periodosLectura,
    aliasName: 'libros__id__periodos_lectura__libro_id',
  );

  $$PeriodosLecturaTableProcessedTableManager get periodosLecturaRefs {
    final manager = $$PeriodosLecturaTableTableManager(
      $_db,
      $_db.periodosLectura,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _periodosLecturaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnotacionesTable, List<Anotacion>>
  _anotacionesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.anotaciones,
    aliasName: 'libros__id__anotaciones__libro_id',
  );

  $$AnotacionesTableProcessedTableManager get anotacionesRefs {
    final manager = $$AnotacionesTableTableManager(
      $_db,
      $_db.anotaciones,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_anotacionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SesionesLecturaTable, List<SesionLectura>>
  _sesionesLecturaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sesionesLectura,
    aliasName: 'libros__id__sesiones_lectura__libro_id',
  );

  $$SesionesLecturaTableProcessedTableManager get sesionesLecturaRefs {
    final manager = $$SesionesLecturaTableTableManager(
      $_db,
      $_db.sesionesLectura,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sesionesLecturaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProgresoLecturaTable, List<Progreso>>
  _progresoLecturaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.progresoLectura,
    aliasName: 'libros__id__progreso_lectura__libro_id',
  );

  $$ProgresoLecturaTableProcessedTableManager get progresoLecturaRefs {
    final manager = $$ProgresoLecturaTableTableManager(
      $_db,
      $_db.progresoLectura,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _progresoLecturaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LibrosTableFilterComposer
    extends Composer<_$AppDatabase, $LibrosTable> {
  $$LibrosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carpeta => $composableBuilder(
    column: $table.carpeta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreArchivo => $composableBuilder(
    column: $table.nombreArchivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FormatoLibro, FormatoLibro, String>
  get formato => $composableBuilder(
    column: $table.formato,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get tamano => $composableBuilder(
    column: $table.tamano,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modificadoMs => $composableBuilder(
    column: $table.modificadoMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hashParcial => $composableBuilder(
    column: $table.hashParcial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autor => $composableBuilder(
    column: $table.autor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rutaPortada => $composableBuilder(
    column: $table.rutaPortada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get portadaPendiente => $composableBuilder(
    column: $table.portadaPendiente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get anadidoEn => $composableBuilder(
    column: $table.anadidoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaLectura => $composableBuilder(
    column: $table.ultimaLectura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ajustesPropios => $composableBuilder(
    column: $table.ajustesPropios,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoLectura?, EstadoLectura, String>
  get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get puntaje => $composableBuilder(
    column: $table.puntaje,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tituloPersonalizado => $composableBuilder(
    column: $table.tituloPersonalizado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autorPersonalizado => $composableBuilder(
    column: $table.autorPersonalizado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rutaPortadaPersonalizada => $composableBuilder(
    column: $table.rutaPortadaPersonalizada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numeroPaginas => $composableBuilder(
    column: $table.numeroPaginas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isbn => $composableBuilder(
    column: $table.isbn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorito => $composableBuilder(
    column: $table.favorito,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quitado => $composableBuilder(
    column: $table.quitado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get noDisponibleDesde => $composableBuilder(
    column: $table.noDisponibleDesde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marcas => $composableBuilder(
    column: $table.marcas,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> librosCategoriasRefs(
    Expression<bool> Function($$LibrosCategoriasTableFilterComposer f) f,
  ) {
    final $$LibrosCategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.librosCategorias,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosCategoriasTableFilterComposer(
            $db: $db,
            $table: $db.librosCategorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> librosColeccionesRefs(
    Expression<bool> Function($$LibrosColeccionesTableFilterComposer f) f,
  ) {
    final $$LibrosColeccionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.librosColecciones,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosColeccionesTableFilterComposer(
            $db: $db,
            $table: $db.librosColecciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> periodosLecturaRefs(
    Expression<bool> Function($$PeriodosLecturaTableFilterComposer f) f,
  ) {
    final $$PeriodosLecturaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.periodosLectura,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodosLecturaTableFilterComposer(
            $db: $db,
            $table: $db.periodosLectura,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> anotacionesRefs(
    Expression<bool> Function($$AnotacionesTableFilterComposer f) f,
  ) {
    final $$AnotacionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anotaciones,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnotacionesTableFilterComposer(
            $db: $db,
            $table: $db.anotaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sesionesLecturaRefs(
    Expression<bool> Function($$SesionesLecturaTableFilterComposer f) f,
  ) {
    final $$SesionesLecturaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sesionesLectura,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SesionesLecturaTableFilterComposer(
            $db: $db,
            $table: $db.sesionesLectura,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> progresoLecturaRefs(
    Expression<bool> Function($$ProgresoLecturaTableFilterComposer f) f,
  ) {
    final $$ProgresoLecturaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progresoLectura,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgresoLecturaTableFilterComposer(
            $db: $db,
            $table: $db.progresoLectura,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibrosTableOrderingComposer
    extends Composer<_$AppDatabase, $LibrosTable> {
  $$LibrosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carpeta => $composableBuilder(
    column: $table.carpeta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreArchivo => $composableBuilder(
    column: $table.nombreArchivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formato => $composableBuilder(
    column: $table.formato,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tamano => $composableBuilder(
    column: $table.tamano,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modificadoMs => $composableBuilder(
    column: $table.modificadoMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hashParcial => $composableBuilder(
    column: $table.hashParcial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autor => $composableBuilder(
    column: $table.autor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rutaPortada => $composableBuilder(
    column: $table.rutaPortada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get portadaPendiente => $composableBuilder(
    column: $table.portadaPendiente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get anadidoEn => $composableBuilder(
    column: $table.anadidoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaLectura => $composableBuilder(
    column: $table.ultimaLectura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ajustesPropios => $composableBuilder(
    column: $table.ajustesPropios,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get puntaje => $composableBuilder(
    column: $table.puntaje,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tituloPersonalizado => $composableBuilder(
    column: $table.tituloPersonalizado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autorPersonalizado => $composableBuilder(
    column: $table.autorPersonalizado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rutaPortadaPersonalizada => $composableBuilder(
    column: $table.rutaPortadaPersonalizada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numeroPaginas => $composableBuilder(
    column: $table.numeroPaginas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isbn => $composableBuilder(
    column: $table.isbn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorito => $composableBuilder(
    column: $table.favorito,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get quitado => $composableBuilder(
    column: $table.quitado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get noDisponibleDesde => $composableBuilder(
    column: $table.noDisponibleDesde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marcas => $composableBuilder(
    column: $table.marcas,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibrosTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibrosTable> {
  $$LibrosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ruta =>
      $composableBuilder(column: $table.ruta, builder: (column) => column);

  GeneratedColumn<String> get carpeta =>
      $composableBuilder(column: $table.carpeta, builder: (column) => column);

  GeneratedColumn<String> get nombreArchivo => $composableBuilder(
    column: $table.nombreArchivo,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<FormatoLibro, String> get formato =>
      $composableBuilder(column: $table.formato, builder: (column) => column);

  GeneratedColumn<int> get tamano =>
      $composableBuilder(column: $table.tamano, builder: (column) => column);

  GeneratedColumn<int> get modificadoMs => $composableBuilder(
    column: $table.modificadoMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hashParcial => $composableBuilder(
    column: $table.hashParcial,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get autor =>
      $composableBuilder(column: $table.autor, builder: (column) => column);

  GeneratedColumn<String> get rutaPortada => $composableBuilder(
    column: $table.rutaPortada,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get portadaPendiente => $composableBuilder(
    column: $table.portadaPendiente,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get anadidoEn =>
      $composableBuilder(column: $table.anadidoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimaLectura => $composableBuilder(
    column: $table.ultimaLectura,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ajustesPropios => $composableBuilder(
    column: $table.ajustesPropios,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EstadoLectura?, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<double> get puntaje =>
      $composableBuilder(column: $table.puntaje, builder: (column) => column);

  GeneratedColumn<String> get tituloPersonalizado => $composableBuilder(
    column: $table.tituloPersonalizado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get autorPersonalizado => $composableBuilder(
    column: $table.autorPersonalizado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rutaPortadaPersonalizada => $composableBuilder(
    column: $table.rutaPortadaPersonalizada,
    builder: (column) => column,
  );

  GeneratedColumn<int> get numeroPaginas => $composableBuilder(
    column: $table.numeroPaginas,
    builder: (column) => column,
  );

  GeneratedColumn<String> get isbn =>
      $composableBuilder(column: $table.isbn, builder: (column) => column);

  GeneratedColumn<bool> get favorito =>
      $composableBuilder(column: $table.favorito, builder: (column) => column);

  GeneratedColumn<bool> get quitado =>
      $composableBuilder(column: $table.quitado, builder: (column) => column);

  GeneratedColumn<DateTime> get noDisponibleDesde => $composableBuilder(
    column: $table.noDisponibleDesde,
    builder: (column) => column,
  );

  GeneratedColumn<String> get marcas =>
      $composableBuilder(column: $table.marcas, builder: (column) => column);

  Expression<T> librosCategoriasRefs<T extends Object>(
    Expression<T> Function($$LibrosCategoriasTableAnnotationComposer a) f,
  ) {
    final $$LibrosCategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.librosCategorias,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosCategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.librosCategorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> librosColeccionesRefs<T extends Object>(
    Expression<T> Function($$LibrosColeccionesTableAnnotationComposer a) f,
  ) {
    final $$LibrosColeccionesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.librosColecciones,
          getReferencedColumn: (t) => t.libroId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LibrosColeccionesTableAnnotationComposer(
                $db: $db,
                $table: $db.librosColecciones,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> periodosLecturaRefs<T extends Object>(
    Expression<T> Function($$PeriodosLecturaTableAnnotationComposer a) f,
  ) {
    final $$PeriodosLecturaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.periodosLectura,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodosLecturaTableAnnotationComposer(
            $db: $db,
            $table: $db.periodosLectura,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> anotacionesRefs<T extends Object>(
    Expression<T> Function($$AnotacionesTableAnnotationComposer a) f,
  ) {
    final $$AnotacionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anotaciones,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnotacionesTableAnnotationComposer(
            $db: $db,
            $table: $db.anotaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sesionesLecturaRefs<T extends Object>(
    Expression<T> Function($$SesionesLecturaTableAnnotationComposer a) f,
  ) {
    final $$SesionesLecturaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sesionesLectura,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SesionesLecturaTableAnnotationComposer(
            $db: $db,
            $table: $db.sesionesLectura,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> progresoLecturaRefs<T extends Object>(
    Expression<T> Function($$ProgresoLecturaTableAnnotationComposer a) f,
  ) {
    final $$ProgresoLecturaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progresoLectura,
      getReferencedColumn: (t) => t.libroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgresoLecturaTableAnnotationComposer(
            $db: $db,
            $table: $db.progresoLectura,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibrosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibrosTable,
          Libro,
          $$LibrosTableFilterComposer,
          $$LibrosTableOrderingComposer,
          $$LibrosTableAnnotationComposer,
          $$LibrosTableCreateCompanionBuilder,
          $$LibrosTableUpdateCompanionBuilder,
          (Libro, $$LibrosTableReferences),
          Libro,
          PrefetchHooks Function({
            bool librosCategoriasRefs,
            bool librosColeccionesRefs,
            bool periodosLecturaRefs,
            bool anotacionesRefs,
            bool sesionesLecturaRefs,
            bool progresoLecturaRefs,
          })
        > {
  $$LibrosTableTableManager(_$AppDatabase db, $LibrosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibrosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibrosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibrosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ruta = const Value.absent(),
                Value<String> carpeta = const Value.absent(),
                Value<String> nombreArchivo = const Value.absent(),
                Value<FormatoLibro> formato = const Value.absent(),
                Value<int> tamano = const Value.absent(),
                Value<int> modificadoMs = const Value.absent(),
                Value<String?> hashParcial = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String?> autor = const Value.absent(),
                Value<String?> rutaPortada = const Value.absent(),
                Value<bool> portadaPendiente = const Value.absent(),
                Value<DateTime> anadidoEn = const Value.absent(),
                Value<DateTime?> ultimaLectura = const Value.absent(),
                Value<String?> ajustesPropios = const Value.absent(),
                Value<EstadoLectura?> estado = const Value.absent(),
                Value<double?> puntaje = const Value.absent(),
                Value<String?> tituloPersonalizado = const Value.absent(),
                Value<String?> autorPersonalizado = const Value.absent(),
                Value<String?> rutaPortadaPersonalizada = const Value.absent(),
                Value<int?> numeroPaginas = const Value.absent(),
                Value<String?> isbn = const Value.absent(),
                Value<bool> favorito = const Value.absent(),
                Value<bool> quitado = const Value.absent(),
                Value<DateTime?> noDisponibleDesde = const Value.absent(),
                Value<String> marcas = const Value.absent(),
              }) => LibrosCompanion(
                id: id,
                ruta: ruta,
                carpeta: carpeta,
                nombreArchivo: nombreArchivo,
                formato: formato,
                tamano: tamano,
                modificadoMs: modificadoMs,
                hashParcial: hashParcial,
                titulo: titulo,
                autor: autor,
                rutaPortada: rutaPortada,
                portadaPendiente: portadaPendiente,
                anadidoEn: anadidoEn,
                ultimaLectura: ultimaLectura,
                ajustesPropios: ajustesPropios,
                estado: estado,
                puntaje: puntaje,
                tituloPersonalizado: tituloPersonalizado,
                autorPersonalizado: autorPersonalizado,
                rutaPortadaPersonalizada: rutaPortadaPersonalizada,
                numeroPaginas: numeroPaginas,
                isbn: isbn,
                favorito: favorito,
                quitado: quitado,
                noDisponibleDesde: noDisponibleDesde,
                marcas: marcas,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ruta,
                required String carpeta,
                required String nombreArchivo,
                required FormatoLibro formato,
                required int tamano,
                required int modificadoMs,
                Value<String?> hashParcial = const Value.absent(),
                required String titulo,
                Value<String?> autor = const Value.absent(),
                Value<String?> rutaPortada = const Value.absent(),
                Value<bool> portadaPendiente = const Value.absent(),
                Value<DateTime> anadidoEn = const Value.absent(),
                Value<DateTime?> ultimaLectura = const Value.absent(),
                Value<String?> ajustesPropios = const Value.absent(),
                Value<EstadoLectura?> estado = const Value.absent(),
                Value<double?> puntaje = const Value.absent(),
                Value<String?> tituloPersonalizado = const Value.absent(),
                Value<String?> autorPersonalizado = const Value.absent(),
                Value<String?> rutaPortadaPersonalizada = const Value.absent(),
                Value<int?> numeroPaginas = const Value.absent(),
                Value<String?> isbn = const Value.absent(),
                Value<bool> favorito = const Value.absent(),
                Value<bool> quitado = const Value.absent(),
                Value<DateTime?> noDisponibleDesde = const Value.absent(),
                Value<String> marcas = const Value.absent(),
              }) => LibrosCompanion.insert(
                id: id,
                ruta: ruta,
                carpeta: carpeta,
                nombreArchivo: nombreArchivo,
                formato: formato,
                tamano: tamano,
                modificadoMs: modificadoMs,
                hashParcial: hashParcial,
                titulo: titulo,
                autor: autor,
                rutaPortada: rutaPortada,
                portadaPendiente: portadaPendiente,
                anadidoEn: anadidoEn,
                ultimaLectura: ultimaLectura,
                ajustesPropios: ajustesPropios,
                estado: estado,
                puntaje: puntaje,
                tituloPersonalizado: tituloPersonalizado,
                autorPersonalizado: autorPersonalizado,
                rutaPortadaPersonalizada: rutaPortadaPersonalizada,
                numeroPaginas: numeroPaginas,
                isbn: isbn,
                favorito: favorito,
                quitado: quitado,
                noDisponibleDesde: noDisponibleDesde,
                marcas: marcas,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibrosTable, Libro>(table),
                  $$LibrosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                librosCategoriasRefs = false,
                librosColeccionesRefs = false,
                periodosLecturaRefs = false,
                anotacionesRefs = false,
                sesionesLecturaRefs = false,
                progresoLecturaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (librosCategoriasRefs) db.librosCategorias,
                    if (librosColeccionesRefs) db.librosColecciones,
                    if (periodosLecturaRefs) db.periodosLectura,
                    if (anotacionesRefs) db.anotaciones,
                    if (sesionesLecturaRefs) db.sesionesLectura,
                    if (progresoLecturaRefs) db.progresoLectura,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (librosCategoriasRefs)
                        await $_getPrefetchedDataByColumns<
                          Libro,
                          $LibrosTable,
                          LibroEnCategoria,
                          $LibrosCategoriasTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences
                              ._librosCategoriasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(
                                db,
                                table,
                                p0,
                              ).librosCategoriasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'libro_id',
                          typedResults: items,
                        ),
                      if (librosColeccionesRefs)
                        await $_getPrefetchedDataByColumns<
                          Libro,
                          $LibrosTable,
                          LibroEnColeccion,
                          $LibrosColeccionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences
                              ._librosColeccionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(
                                db,
                                table,
                                p0,
                              ).librosColeccionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'libro_id',
                          typedResults: items,
                        ),
                      if (periodosLecturaRefs)
                        await $_getPrefetchedDataByColumns<
                          Libro,
                          $LibrosTable,
                          PeriodoLectura,
                          $PeriodosLecturaTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences
                              ._periodosLecturaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(
                                db,
                                table,
                                p0,
                              ).periodosLecturaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'libro_id',
                          typedResults: items,
                        ),
                      if (anotacionesRefs)
                        await $_getPrefetchedDataByColumns<
                          Libro,
                          $LibrosTable,
                          Anotacion,
                          $AnotacionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences
                              ._anotacionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(
                                db,
                                table,
                                p0,
                              ).anotacionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'libro_id',
                          typedResults: items,
                        ),
                      if (sesionesLecturaRefs)
                        await $_getPrefetchedDataByColumns<
                          Libro,
                          $LibrosTable,
                          SesionLectura,
                          $SesionesLecturaTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences
                              ._sesionesLecturaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(
                                db,
                                table,
                                p0,
                              ).sesionesLecturaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'libro_id',
                          typedResults: items,
                        ),
                      if (progresoLecturaRefs)
                        await $_getPrefetchedDataByColumns<
                          Libro,
                          $LibrosTable,
                          Progreso,
                          $ProgresoLecturaTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences
                              ._progresoLecturaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(
                                db,
                                table,
                                p0,
                              ).progresoLecturaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'libro_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LibrosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibrosTable,
      Libro,
      $$LibrosTableFilterComposer,
      $$LibrosTableOrderingComposer,
      $$LibrosTableAnnotationComposer,
      $$LibrosTableCreateCompanionBuilder,
      $$LibrosTableUpdateCompanionBuilder,
      (Libro, $$LibrosTableReferences),
      Libro,
      PrefetchHooks Function({
        bool librosCategoriasRefs,
        bool librosColeccionesRefs,
        bool periodosLecturaRefs,
        bool anotacionesRefs,
        bool sesionesLecturaRefs,
        bool progresoLecturaRefs,
      })
    >;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  required String nombre,
  required String clave,
  Value<OrigenCategoria> origen,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> clave,
  Value<OrigenCategoria> origen,
});

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LibrosCategoriasTable, List<LibroEnCategoria>>
  _librosCategoriasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.librosCategorias,
    aliasName: 'categorias__id__libros_categorias__categoria_id',
  );

  $$LibrosCategoriasTableProcessedTableManager get librosCategoriasRefs {
    final manager = $$LibrosCategoriasTableTableManager(
      $_db,
      $_db.librosCategorias,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _librosCategoriasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OrigenCategoria, OrigenCategoria, String>
  get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> librosCategoriasRefs(
    Expression<bool> Function($$LibrosCategoriasTableFilterComposer f) f,
  ) {
    final $$LibrosCategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.librosCategorias,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosCategoriasTableFilterComposer(
            $db: $db,
            $table: $db.librosCategorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OrigenCategoria, String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);

  Expression<T> librosCategoriasRefs<T extends Object>(
    Expression<T> Function($$LibrosCategoriasTableAnnotationComposer a) f,
  ) {
    final $$LibrosCategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.librosCategorias,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosCategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.librosCategorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({bool librosCategoriasRefs})
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> clave = const Value.absent(),
                Value<OrigenCategoria> origen = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                nombre: nombre,
                clave: clave,
                origen: origen,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String clave,
                Value<OrigenCategoria> origen = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                nombre: nombre,
                clave: clave,
                origen: origen,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({librosCategoriasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (librosCategoriasRefs) db.librosCategorias,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (librosCategoriasRefs)
                    await $_getPrefetchedDataByColumns<
                      Categoria,
                      $CategoriasTable,
                      LibroEnCategoria,
                      $LibrosCategoriasTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriasTableReferences
                          ._librosCategoriasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriasTableReferences(
                            db,
                            table,
                            p0,
                          ).librosCategoriasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'categoria_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({bool librosCategoriasRefs})
    >;
typedef $$LibrosCategoriasTableCreateCompanionBuilder =
    LibrosCategoriasCompanion Function({
      required int libroId,
      required int categoriaId,
      Value<int> rowid,
    });
typedef $$LibrosCategoriasTableUpdateCompanionBuilder =
    LibrosCategoriasCompanion Function({
      Value<int> libroId,
      Value<int> categoriaId,
      Value<int> rowid,
    });

final class $$LibrosCategoriasTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LibrosCategoriasTable,
          LibroEnCategoria
        > {
  $$LibrosCategoriasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('libros_categorias__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<int>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) => db.categorias
      .createAlias('libros_categorias__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LibrosCategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $LibrosCategoriasTable> {
  $$LibrosCategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibrosCategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $LibrosCategoriasTable> {
  $$LibrosCategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibrosCategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibrosCategoriasTable> {
  $$LibrosCategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibrosCategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibrosCategoriasTable,
          LibroEnCategoria,
          $$LibrosCategoriasTableFilterComposer,
          $$LibrosCategoriasTableOrderingComposer,
          $$LibrosCategoriasTableAnnotationComposer,
          $$LibrosCategoriasTableCreateCompanionBuilder,
          $$LibrosCategoriasTableUpdateCompanionBuilder,
          (LibroEnCategoria, $$LibrosCategoriasTableReferences),
          LibroEnCategoria,
          PrefetchHooks Function({bool libroId, bool categoriaId})
        > {
  $$LibrosCategoriasTableTableManager(
    _$AppDatabase db,
    $LibrosCategoriasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibrosCategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibrosCategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibrosCategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> libroId = const Value.absent(),
                Value<int> categoriaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibrosCategoriasCompanion(
                libroId: libroId,
                categoriaId: categoriaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int libroId,
                required int categoriaId,
                Value<int> rowid = const Value.absent(),
              }) => LibrosCategoriasCompanion.insert(
                libroId: libroId,
                categoriaId: categoriaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibrosCategoriasTable, LibroEnCategoria>(table),
                  $$LibrosCategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libroId = false, categoriaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.libroId,
                        referencedTable: $$LibrosCategoriasTableReferences
                            ._libroIdTable(db),
                        referencedColumn: $$LibrosCategoriasTableReferences
                            ._libroIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoriaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoriaId,
                        referencedTable: $$LibrosCategoriasTableReferences
                            ._categoriaIdTable(db),
                        referencedColumn: $$LibrosCategoriasTableReferences
                            ._categoriaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LibrosCategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibrosCategoriasTable,
      LibroEnCategoria,
      $$LibrosCategoriasTableFilterComposer,
      $$LibrosCategoriasTableOrderingComposer,
      $$LibrosCategoriasTableAnnotationComposer,
      $$LibrosCategoriasTableCreateCompanionBuilder,
      $$LibrosCategoriasTableUpdateCompanionBuilder,
      (LibroEnCategoria, $$LibrosCategoriasTableReferences),
      LibroEnCategoria,
      PrefetchHooks Function({bool libroId, bool categoriaId})
    >;
typedef $$ColeccionesTableCreateCompanionBuilder =
    ColeccionesCompanion Function({
      Value<int> id,
      required String nombre,
      required String clave,
      Value<DateTime> creadaEn,
    });
typedef $$ColeccionesTableUpdateCompanionBuilder =
    ColeccionesCompanion Function({
      Value<int> id,
      Value<String> nombre,
      Value<String> clave,
      Value<DateTime> creadaEn,
    });

final class $$ColeccionesTableReferences
    extends BaseReferences<_$AppDatabase, $ColeccionesTable, Coleccion> {
  $$ColeccionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LibrosColeccionesTable, List<LibroEnColeccion>>
  _librosColeccionesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.librosColecciones,
        aliasName: 'colecciones__id__libros_colecciones__coleccion_id',
      );

  $$LibrosColeccionesTableProcessedTableManager get librosColeccionesRefs {
    final manager = $$LibrosColeccionesTableTableManager(
      $_db,
      $_db.librosColecciones,
    ).filter((f) => f.coleccionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _librosColeccionesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ColeccionesTableFilterComposer
    extends Composer<_$AppDatabase, $ColeccionesTable> {
  $$ColeccionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> librosColeccionesRefs(
    Expression<bool> Function($$LibrosColeccionesTableFilterComposer f) f,
  ) {
    final $$LibrosColeccionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.librosColecciones,
      getReferencedColumn: (t) => t.coleccionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosColeccionesTableFilterComposer(
            $db: $db,
            $table: $db.librosColecciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ColeccionesTableOrderingComposer
    extends Composer<_$AppDatabase, $ColeccionesTable> {
  $$ColeccionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ColeccionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColeccionesTable> {
  $$ColeccionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<DateTime> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  Expression<T> librosColeccionesRefs<T extends Object>(
    Expression<T> Function($$LibrosColeccionesTableAnnotationComposer a) f,
  ) {
    final $$LibrosColeccionesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.librosColecciones,
          getReferencedColumn: (t) => t.coleccionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LibrosColeccionesTableAnnotationComposer(
                $db: $db,
                $table: $db.librosColecciones,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ColeccionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColeccionesTable,
          Coleccion,
          $$ColeccionesTableFilterComposer,
          $$ColeccionesTableOrderingComposer,
          $$ColeccionesTableAnnotationComposer,
          $$ColeccionesTableCreateCompanionBuilder,
          $$ColeccionesTableUpdateCompanionBuilder,
          (Coleccion, $$ColeccionesTableReferences),
          Coleccion,
          PrefetchHooks Function({bool librosColeccionesRefs})
        > {
  $$ColeccionesTableTableManager(_$AppDatabase db, $ColeccionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColeccionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColeccionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColeccionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> clave = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
              }) => ColeccionesCompanion(
                id: id,
                nombre: nombre,
                clave: clave,
                creadaEn: creadaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String clave,
                Value<DateTime> creadaEn = const Value.absent(),
              }) => ColeccionesCompanion.insert(
                id: id,
                nombre: nombre,
                clave: clave,
                creadaEn: creadaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ColeccionesTable, Coleccion>(table),
                  $$ColeccionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({librosColeccionesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (librosColeccionesRefs) db.librosColecciones,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (librosColeccionesRefs)
                    await $_getPrefetchedDataByColumns<
                      Coleccion,
                      $ColeccionesTable,
                      LibroEnColeccion,
                      $LibrosColeccionesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ColeccionesTableReferences
                          ._librosColeccionesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ColeccionesTableReferences(
                            db,
                            table,
                            p0,
                          ).librosColeccionesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'coleccion_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ColeccionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColeccionesTable,
      Coleccion,
      $$ColeccionesTableFilterComposer,
      $$ColeccionesTableOrderingComposer,
      $$ColeccionesTableAnnotationComposer,
      $$ColeccionesTableCreateCompanionBuilder,
      $$ColeccionesTableUpdateCompanionBuilder,
      (Coleccion, $$ColeccionesTableReferences),
      Coleccion,
      PrefetchHooks Function({bool librosColeccionesRefs})
    >;
typedef $$LibrosColeccionesTableCreateCompanionBuilder =
    LibrosColeccionesCompanion Function({
      required int libroId,
      required int coleccionId,
      Value<int> rowid,
    });
typedef $$LibrosColeccionesTableUpdateCompanionBuilder =
    LibrosColeccionesCompanion Function({
      Value<int> libroId,
      Value<int> coleccionId,
      Value<int> rowid,
    });

final class $$LibrosColeccionesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LibrosColeccionesTable,
          LibroEnColeccion
        > {
  $$LibrosColeccionesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('libros_colecciones__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<int>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ColeccionesTable _coleccionIdTable(_$AppDatabase db) => db.colecciones
      .createAlias('libros_colecciones__coleccion_id__colecciones__id');

  $$ColeccionesTableProcessedTableManager get coleccionId {
    final $_column = $_itemColumn<int>('coleccion_id')!;

    final manager = $$ColeccionesTableTableManager(
      $_db,
      $_db.colecciones,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_coleccionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LibrosColeccionesTableFilterComposer
    extends Composer<_$AppDatabase, $LibrosColeccionesTable> {
  $$LibrosColeccionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColeccionesTableFilterComposer get coleccionId {
    final $$ColeccionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.coleccionId,
      referencedTable: $db.colecciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColeccionesTableFilterComposer(
            $db: $db,
            $table: $db.colecciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibrosColeccionesTableOrderingComposer
    extends Composer<_$AppDatabase, $LibrosColeccionesTable> {
  $$LibrosColeccionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColeccionesTableOrderingComposer get coleccionId {
    final $$ColeccionesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.coleccionId,
      referencedTable: $db.colecciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColeccionesTableOrderingComposer(
            $db: $db,
            $table: $db.colecciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibrosColeccionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibrosColeccionesTable> {
  $$LibrosColeccionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColeccionesTableAnnotationComposer get coleccionId {
    final $$ColeccionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.coleccionId,
      referencedTable: $db.colecciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColeccionesTableAnnotationComposer(
            $db: $db,
            $table: $db.colecciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibrosColeccionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibrosColeccionesTable,
          LibroEnColeccion,
          $$LibrosColeccionesTableFilterComposer,
          $$LibrosColeccionesTableOrderingComposer,
          $$LibrosColeccionesTableAnnotationComposer,
          $$LibrosColeccionesTableCreateCompanionBuilder,
          $$LibrosColeccionesTableUpdateCompanionBuilder,
          (LibroEnColeccion, $$LibrosColeccionesTableReferences),
          LibroEnColeccion,
          PrefetchHooks Function({bool libroId, bool coleccionId})
        > {
  $$LibrosColeccionesTableTableManager(
    _$AppDatabase db,
    $LibrosColeccionesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibrosColeccionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibrosColeccionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibrosColeccionesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> libroId = const Value.absent(),
                Value<int> coleccionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibrosColeccionesCompanion(
                libroId: libroId,
                coleccionId: coleccionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int libroId,
                required int coleccionId,
                Value<int> rowid = const Value.absent(),
              }) => LibrosColeccionesCompanion.insert(
                libroId: libroId,
                coleccionId: coleccionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibrosColeccionesTable, LibroEnColeccion>(table),
                  $$LibrosColeccionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libroId = false, coleccionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.libroId,
                        referencedTable: $$LibrosColeccionesTableReferences
                            ._libroIdTable(db),
                        referencedColumn: $$LibrosColeccionesTableReferences
                            ._libroIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (coleccionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.coleccionId,
                        referencedTable: $$LibrosColeccionesTableReferences
                            ._coleccionIdTable(db),
                        referencedColumn: $$LibrosColeccionesTableReferences
                            ._coleccionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LibrosColeccionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibrosColeccionesTable,
      LibroEnColeccion,
      $$LibrosColeccionesTableFilterComposer,
      $$LibrosColeccionesTableOrderingComposer,
      $$LibrosColeccionesTableAnnotationComposer,
      $$LibrosColeccionesTableCreateCompanionBuilder,
      $$LibrosColeccionesTableUpdateCompanionBuilder,
      (LibroEnColeccion, $$LibrosColeccionesTableReferences),
      LibroEnColeccion,
      PrefetchHooks Function({bool libroId, bool coleccionId})
    >;
typedef $$PeriodosLecturaTableCreateCompanionBuilder =
    PeriodosLecturaCompanion Function({
      Value<int> id,
      required int libroId,
      required DateTime inicio,
      Value<DateTime?> fin,
      Value<bool> esRelectura,
      Value<String?> nota,
      Value<String> uuid,
      Value<int> actualizadoMs,
    });
typedef $$PeriodosLecturaTableUpdateCompanionBuilder =
    PeriodosLecturaCompanion Function({
      Value<int> id,
      Value<int> libroId,
      Value<DateTime> inicio,
      Value<DateTime?> fin,
      Value<bool> esRelectura,
      Value<String?> nota,
      Value<String> uuid,
      Value<int> actualizadoMs,
    });

final class $$PeriodosLecturaTableReferences
    extends
        BaseReferences<_$AppDatabase, $PeriodosLecturaTable, PeriodoLectura> {
  $$PeriodosLecturaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('periodos_lectura__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<int>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PeriodosLecturaTableFilterComposer
    extends Composer<_$AppDatabase, $PeriodosLecturaTable> {
  $$PeriodosLecturaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fin => $composableBuilder(
    column: $table.fin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esRelectura => $composableBuilder(
    column: $table.esRelectura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodosLecturaTableOrderingComposer
    extends Composer<_$AppDatabase, $PeriodosLecturaTable> {
  $$PeriodosLecturaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fin => $composableBuilder(
    column: $table.fin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esRelectura => $composableBuilder(
    column: $table.esRelectura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodosLecturaTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeriodosLecturaTable> {
  $$PeriodosLecturaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get inicio =>
      $composableBuilder(column: $table.inicio, builder: (column) => column);

  GeneratedColumn<DateTime> get fin =>
      $composableBuilder(column: $table.fin, builder: (column) => column);

  GeneratedColumn<bool> get esRelectura => $composableBuilder(
    column: $table.esRelectura,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => column,
  );

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodosLecturaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeriodosLecturaTable,
          PeriodoLectura,
          $$PeriodosLecturaTableFilterComposer,
          $$PeriodosLecturaTableOrderingComposer,
          $$PeriodosLecturaTableAnnotationComposer,
          $$PeriodosLecturaTableCreateCompanionBuilder,
          $$PeriodosLecturaTableUpdateCompanionBuilder,
          (PeriodoLectura, $$PeriodosLecturaTableReferences),
          PeriodoLectura,
          PrefetchHooks Function({bool libroId})
        > {
  $$PeriodosLecturaTableTableManager(
    _$AppDatabase db,
    $PeriodosLecturaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodosLecturaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodosLecturaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodosLecturaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> libroId = const Value.absent(),
                Value<DateTime> inicio = const Value.absent(),
                Value<DateTime?> fin = const Value.absent(),
                Value<bool> esRelectura = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> actualizadoMs = const Value.absent(),
              }) => PeriodosLecturaCompanion(
                id: id,
                libroId: libroId,
                inicio: inicio,
                fin: fin,
                esRelectura: esRelectura,
                nota: nota,
                uuid: uuid,
                actualizadoMs: actualizadoMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int libroId,
                required DateTime inicio,
                Value<DateTime?> fin = const Value.absent(),
                Value<bool> esRelectura = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> actualizadoMs = const Value.absent(),
              }) => PeriodosLecturaCompanion.insert(
                id: id,
                libroId: libroId,
                inicio: inicio,
                fin: fin,
                esRelectura: esRelectura,
                nota: nota,
                uuid: uuid,
                actualizadoMs: actualizadoMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeriodosLecturaTable, PeriodoLectura>(table),
                  $$PeriodosLecturaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.libroId,
                        referencedTable: $$PeriodosLecturaTableReferences
                            ._libroIdTable(db),
                        referencedColumn: $$PeriodosLecturaTableReferences
                            ._libroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PeriodosLecturaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeriodosLecturaTable,
      PeriodoLectura,
      $$PeriodosLecturaTableFilterComposer,
      $$PeriodosLecturaTableOrderingComposer,
      $$PeriodosLecturaTableAnnotationComposer,
      $$PeriodosLecturaTableCreateCompanionBuilder,
      $$PeriodosLecturaTableUpdateCompanionBuilder,
      (PeriodoLectura, $$PeriodosLecturaTableReferences),
      PeriodoLectura,
      PrefetchHooks Function({bool libroId})
    >;
typedef $$BorradosTableCreateCompanionBuilder = BorradosCompanion Function({
  required String tabla,
  required String clave,
  required int borradoMs,
  Value<int> rowid,
});
typedef $$BorradosTableUpdateCompanionBuilder = BorradosCompanion Function({
  Value<String> tabla,
  Value<String> clave,
  Value<int> borradoMs,
  Value<int> rowid,
});

class $$BorradosTableFilterComposer
    extends Composer<_$AppDatabase, $BorradosTable> {
  $$BorradosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get borradoMs => $composableBuilder(
    column: $table.borradoMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BorradosTableOrderingComposer
    extends Composer<_$AppDatabase, $BorradosTable> {
  $$BorradosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get borradoMs => $composableBuilder(
    column: $table.borradoMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BorradosTableAnnotationComposer
    extends Composer<_$AppDatabase, $BorradosTable> {
  $$BorradosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => column);

  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<int> get borradoMs =>
      $composableBuilder(column: $table.borradoMs, builder: (column) => column);
}

class $$BorradosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BorradosTable,
          Borrado,
          $$BorradosTableFilterComposer,
          $$BorradosTableOrderingComposer,
          $$BorradosTableAnnotationComposer,
          $$BorradosTableCreateCompanionBuilder,
          $$BorradosTableUpdateCompanionBuilder,
          (Borrado, BaseReferences<_$AppDatabase, $BorradosTable, Borrado>),
          Borrado,
          PrefetchHooks Function()
        > {
  $$BorradosTableTableManager(_$AppDatabase db, $BorradosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorradosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorradosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorradosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tabla = const Value.absent(),
                Value<String> clave = const Value.absent(),
                Value<int> borradoMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BorradosCompanion(
                tabla: tabla,
                clave: clave,
                borradoMs: borradoMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tabla,
                required String clave,
                required int borradoMs,
                Value<int> rowid = const Value.absent(),
              }) => BorradosCompanion.insert(
                tabla: tabla,
                clave: clave,
                borradoMs: borradoMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorradosTable, Borrado>(table),
                  BaseReferences<_$AppDatabase, $BorradosTable, Borrado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BorradosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BorradosTable,
      Borrado,
      $$BorradosTableFilterComposer,
      $$BorradosTableOrderingComposer,
      $$BorradosTableAnnotationComposer,
      $$BorradosTableCreateCompanionBuilder,
      $$BorradosTableUpdateCompanionBuilder,
      (Borrado, BaseReferences<_$AppDatabase, $BorradosTable, Borrado>),
      Borrado,
      PrefetchHooks Function()
    >;
typedef $$AnotacionesTableCreateCompanionBuilder =
    AnotacionesCompanion Function({
      Value<int> id,
      required int libroId,
      required TipoAnotacion tipo,
      required String localizador,
      Value<String?> texto,
      Value<String?> nota,
      Value<int?> color,
      Value<DateTime> creadaEn,
      Value<String> uuid,
      Value<int> actualizadoMs,
    });
typedef $$AnotacionesTableUpdateCompanionBuilder =
    AnotacionesCompanion Function({
      Value<int> id,
      Value<int> libroId,
      Value<TipoAnotacion> tipo,
      Value<String> localizador,
      Value<String?> texto,
      Value<String?> nota,
      Value<int?> color,
      Value<DateTime> creadaEn,
      Value<String> uuid,
      Value<int> actualizadoMs,
    });

final class $$AnotacionesTableReferences
    extends BaseReferences<_$AppDatabase, $AnotacionesTable, Anotacion> {
  $$AnotacionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('anotaciones__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<int>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnotacionesTableFilterComposer
    extends Composer<_$AppDatabase, $AnotacionesTable> {
  $$AnotacionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoAnotacion, TipoAnotacion, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get localizador => $composableBuilder(
    column: $table.localizador,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnotacionesTableOrderingComposer
    extends Composer<_$AppDatabase, $AnotacionesTable> {
  $$AnotacionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localizador => $composableBuilder(
    column: $table.localizador,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnotacionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnotacionesTable> {
  $$AnotacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoAnotacion, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get localizador => $composableBuilder(
    column: $table.localizador,
    builder: (column) => column,
  );

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => column,
  );

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnotacionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnotacionesTable,
          Anotacion,
          $$AnotacionesTableFilterComposer,
          $$AnotacionesTableOrderingComposer,
          $$AnotacionesTableAnnotationComposer,
          $$AnotacionesTableCreateCompanionBuilder,
          $$AnotacionesTableUpdateCompanionBuilder,
          (Anotacion, $$AnotacionesTableReferences),
          Anotacion,
          PrefetchHooks Function({bool libroId})
        > {
  $$AnotacionesTableTableManager(_$AppDatabase db, $AnotacionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnotacionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnotacionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnotacionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> libroId = const Value.absent(),
                Value<TipoAnotacion> tipo = const Value.absent(),
                Value<String> localizador = const Value.absent(),
                Value<String?> texto = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> actualizadoMs = const Value.absent(),
              }) => AnotacionesCompanion(
                id: id,
                libroId: libroId,
                tipo: tipo,
                localizador: localizador,
                texto: texto,
                nota: nota,
                color: color,
                creadaEn: creadaEn,
                uuid: uuid,
                actualizadoMs: actualizadoMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int libroId,
                required TipoAnotacion tipo,
                required String localizador,
                Value<String?> texto = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> actualizadoMs = const Value.absent(),
              }) => AnotacionesCompanion.insert(
                id: id,
                libroId: libroId,
                tipo: tipo,
                localizador: localizador,
                texto: texto,
                nota: nota,
                color: color,
                creadaEn: creadaEn,
                uuid: uuid,
                actualizadoMs: actualizadoMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnotacionesTable, Anotacion>(table),
                  $$AnotacionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.libroId,
                        referencedTable: $$AnotacionesTableReferences
                            ._libroIdTable(db),
                        referencedColumn: $$AnotacionesTableReferences
                            ._libroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnotacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnotacionesTable,
      Anotacion,
      $$AnotacionesTableFilterComposer,
      $$AnotacionesTableOrderingComposer,
      $$AnotacionesTableAnnotationComposer,
      $$AnotacionesTableCreateCompanionBuilder,
      $$AnotacionesTableUpdateCompanionBuilder,
      (Anotacion, $$AnotacionesTableReferences),
      Anotacion,
      PrefetchHooks Function({bool libroId})
    >;
typedef $$MetasLecturaTableCreateCompanionBuilder =
    MetasLecturaCompanion Function({
      Value<int> anio,
      required int meta,
      Value<int> actualizadoMs,
    });
typedef $$MetasLecturaTableUpdateCompanionBuilder =
    MetasLecturaCompanion Function({
      Value<int> anio,
      Value<int> meta,
      Value<int> actualizadoMs,
    });

class $$MetasLecturaTableFilterComposer
    extends Composer<_$AppDatabase, $MetasLecturaTable> {
  $$MetasLecturaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get anio => $composableBuilder(
    column: $table.anio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetasLecturaTableOrderingComposer
    extends Composer<_$AppDatabase, $MetasLecturaTable> {
  $$MetasLecturaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get anio => $composableBuilder(
    column: $table.anio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetasLecturaTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetasLecturaTable> {
  $$MetasLecturaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get anio =>
      $composableBuilder(column: $table.anio, builder: (column) => column);

  GeneratedColumn<int> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<int> get actualizadoMs => $composableBuilder(
    column: $table.actualizadoMs,
    builder: (column) => column,
  );
}

class $$MetasLecturaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetasLecturaTable,
          MetaLectura,
          $$MetasLecturaTableFilterComposer,
          $$MetasLecturaTableOrderingComposer,
          $$MetasLecturaTableAnnotationComposer,
          $$MetasLecturaTableCreateCompanionBuilder,
          $$MetasLecturaTableUpdateCompanionBuilder,
          (
            MetaLectura,
            BaseReferences<_$AppDatabase, $MetasLecturaTable, MetaLectura>,
          ),
          MetaLectura,
          PrefetchHooks Function()
        > {
  $$MetasLecturaTableTableManager(_$AppDatabase db, $MetasLecturaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetasLecturaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetasLecturaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetasLecturaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> anio = const Value.absent(),
                Value<int> meta = const Value.absent(),
                Value<int> actualizadoMs = const Value.absent(),
              }) => MetasLecturaCompanion(
                anio: anio,
                meta: meta,
                actualizadoMs: actualizadoMs,
              ),
          createCompanionCallback:
              ({
                Value<int> anio = const Value.absent(),
                required int meta,
                Value<int> actualizadoMs = const Value.absent(),
              }) => MetasLecturaCompanion.insert(
                anio: anio,
                meta: meta,
                actualizadoMs: actualizadoMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetasLecturaTable, MetaLectura>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MetasLecturaTable,
                    MetaLectura
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetasLecturaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetasLecturaTable,
      MetaLectura,
      $$MetasLecturaTableFilterComposer,
      $$MetasLecturaTableOrderingComposer,
      $$MetasLecturaTableAnnotationComposer,
      $$MetasLecturaTableCreateCompanionBuilder,
      $$MetasLecturaTableUpdateCompanionBuilder,
      (
        MetaLectura,
        BaseReferences<_$AppDatabase, $MetasLecturaTable, MetaLectura>,
      ),
      MetaLectura,
      PrefetchHooks Function()
    >;
typedef $$CarpetasTableCreateCompanionBuilder = CarpetasCompanion Function({
  Value<int> id,
  required String uri,
  required String nombre,
  Value<DateTime> anadidaEn,
});
typedef $$CarpetasTableUpdateCompanionBuilder = CarpetasCompanion Function({
  Value<int> id,
  Value<String> uri,
  Value<String> nombre,
  Value<DateTime> anadidaEn,
});

class $$CarpetasTableFilterComposer
    extends Composer<_$AppDatabase, $CarpetasTable> {
  $$CarpetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get anadidaEn => $composableBuilder(
    column: $table.anadidaEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CarpetasTableOrderingComposer
    extends Composer<_$AppDatabase, $CarpetasTable> {
  $$CarpetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get anadidaEn => $composableBuilder(
    column: $table.anadidaEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CarpetasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CarpetasTable> {
  $$CarpetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uri =>
      $composableBuilder(column: $table.uri, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<DateTime> get anadidaEn =>
      $composableBuilder(column: $table.anadidaEn, builder: (column) => column);
}

class $$CarpetasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CarpetasTable,
          Carpeta,
          $$CarpetasTableFilterComposer,
          $$CarpetasTableOrderingComposer,
          $$CarpetasTableAnnotationComposer,
          $$CarpetasTableCreateCompanionBuilder,
          $$CarpetasTableUpdateCompanionBuilder,
          (Carpeta, BaseReferences<_$AppDatabase, $CarpetasTable, Carpeta>),
          Carpeta,
          PrefetchHooks Function()
        > {
  $$CarpetasTableTableManager(_$AppDatabase db, $CarpetasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CarpetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CarpetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CarpetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uri = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<DateTime> anadidaEn = const Value.absent(),
              }) => CarpetasCompanion(
                id: id,
                uri: uri,
                nombre: nombre,
                anadidaEn: anadidaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uri,
                required String nombre,
                Value<DateTime> anadidaEn = const Value.absent(),
              }) => CarpetasCompanion.insert(
                id: id,
                uri: uri,
                nombre: nombre,
                anadidaEn: anadidaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CarpetasTable, Carpeta>(table),
                  BaseReferences<_$AppDatabase, $CarpetasTable, Carpeta>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CarpetasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CarpetasTable,
      Carpeta,
      $$CarpetasTableFilterComposer,
      $$CarpetasTableOrderingComposer,
      $$CarpetasTableAnnotationComposer,
      $$CarpetasTableCreateCompanionBuilder,
      $$CarpetasTableUpdateCompanionBuilder,
      (Carpeta, BaseReferences<_$AppDatabase, $CarpetasTable, Carpeta>),
      Carpeta,
      PrefetchHooks Function()
    >;
typedef $$PreferenciasTableCreateCompanionBuilder =
    PreferenciasCompanion Function({
      required String clave,
      required String valor,
      Value<int> rowid,
    });
typedef $$PreferenciasTableUpdateCompanionBuilder =
    PreferenciasCompanion Function({
      Value<String> clave,
      Value<String> valor,
      Value<int> rowid,
    });

class $$PreferenciasTableFilterComposer
    extends Composer<_$AppDatabase, $PreferenciasTable> {
  $$PreferenciasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferenciasTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferenciasTable> {
  $$PreferenciasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferenciasTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferenciasTable> {
  $$PreferenciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$PreferenciasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferenciasTable,
          Preferencia,
          $$PreferenciasTableFilterComposer,
          $$PreferenciasTableOrderingComposer,
          $$PreferenciasTableAnnotationComposer,
          $$PreferenciasTableCreateCompanionBuilder,
          $$PreferenciasTableUpdateCompanionBuilder,
          (
            Preferencia,
            BaseReferences<_$AppDatabase, $PreferenciasTable, Preferencia>,
          ),
          Preferencia,
          PrefetchHooks Function()
        > {
  $$PreferenciasTableTableManager(_$AppDatabase db, $PreferenciasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferenciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferenciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferenciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PreferenciasCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => PreferenciasCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferenciasTable, Preferencia>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PreferenciasTable,
                    Preferencia
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferenciasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferenciasTable,
      Preferencia,
      $$PreferenciasTableFilterComposer,
      $$PreferenciasTableOrderingComposer,
      $$PreferenciasTableAnnotationComposer,
      $$PreferenciasTableCreateCompanionBuilder,
      $$PreferenciasTableUpdateCompanionBuilder,
      (
        Preferencia,
        BaseReferences<_$AppDatabase, $PreferenciasTable, Preferencia>,
      ),
      Preferencia,
      PrefetchHooks Function()
    >;
typedef $$SesionesLecturaTableCreateCompanionBuilder =
    SesionesLecturaCompanion Function({
      Value<int> id,
      required int libroId,
      required DateTime inicio,
      required int segundos,
      required int unidades,
      Value<String> uuid,
    });
typedef $$SesionesLecturaTableUpdateCompanionBuilder =
    SesionesLecturaCompanion Function({
      Value<int> id,
      Value<int> libroId,
      Value<DateTime> inicio,
      Value<int> segundos,
      Value<int> unidades,
      Value<String> uuid,
    });

final class $$SesionesLecturaTableReferences
    extends
        BaseReferences<_$AppDatabase, $SesionesLecturaTable, SesionLectura> {
  $$SesionesLecturaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('sesiones_lectura__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<int>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SesionesLecturaTableFilterComposer
    extends Composer<_$AppDatabase, $SesionesLecturaTable> {
  $$SesionesLecturaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get segundos => $composableBuilder(
    column: $table.segundos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SesionesLecturaTableOrderingComposer
    extends Composer<_$AppDatabase, $SesionesLecturaTable> {
  $$SesionesLecturaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get segundos => $composableBuilder(
    column: $table.segundos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SesionesLecturaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SesionesLecturaTable> {
  $$SesionesLecturaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get inicio =>
      $composableBuilder(column: $table.inicio, builder: (column) => column);

  GeneratedColumn<int> get segundos =>
      $composableBuilder(column: $table.segundos, builder: (column) => column);

  GeneratedColumn<int> get unidades =>
      $composableBuilder(column: $table.unidades, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SesionesLecturaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SesionesLecturaTable,
          SesionLectura,
          $$SesionesLecturaTableFilterComposer,
          $$SesionesLecturaTableOrderingComposer,
          $$SesionesLecturaTableAnnotationComposer,
          $$SesionesLecturaTableCreateCompanionBuilder,
          $$SesionesLecturaTableUpdateCompanionBuilder,
          (SesionLectura, $$SesionesLecturaTableReferences),
          SesionLectura,
          PrefetchHooks Function({bool libroId})
        > {
  $$SesionesLecturaTableTableManager(
    _$AppDatabase db,
    $SesionesLecturaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SesionesLecturaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SesionesLecturaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SesionesLecturaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> libroId = const Value.absent(),
                Value<DateTime> inicio = const Value.absent(),
                Value<int> segundos = const Value.absent(),
                Value<int> unidades = const Value.absent(),
                Value<String> uuid = const Value.absent(),
              }) => SesionesLecturaCompanion(
                id: id,
                libroId: libroId,
                inicio: inicio,
                segundos: segundos,
                unidades: unidades,
                uuid: uuid,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int libroId,
                required DateTime inicio,
                required int segundos,
                required int unidades,
                Value<String> uuid = const Value.absent(),
              }) => SesionesLecturaCompanion.insert(
                id: id,
                libroId: libroId,
                inicio: inicio,
                segundos: segundos,
                unidades: unidades,
                uuid: uuid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SesionesLecturaTable, SesionLectura>(table),
                  $$SesionesLecturaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.libroId,
                        referencedTable: $$SesionesLecturaTableReferences
                            ._libroIdTable(db),
                        referencedColumn: $$SesionesLecturaTableReferences
                            ._libroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SesionesLecturaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SesionesLecturaTable,
      SesionLectura,
      $$SesionesLecturaTableFilterComposer,
      $$SesionesLecturaTableOrderingComposer,
      $$SesionesLecturaTableAnnotationComposer,
      $$SesionesLecturaTableCreateCompanionBuilder,
      $$SesionesLecturaTableUpdateCompanionBuilder,
      (SesionLectura, $$SesionesLecturaTableReferences),
      SesionLectura,
      PrefetchHooks Function({bool libroId})
    >;
typedef $$ProgresoLecturaTableCreateCompanionBuilder =
    ProgresoLecturaCompanion Function({
      Value<int> libroId,
      required String posicion,
      Value<double> progreso,
      Value<DateTime> actualizadoEn,
    });
typedef $$ProgresoLecturaTableUpdateCompanionBuilder =
    ProgresoLecturaCompanion Function({
      Value<int> libroId,
      Value<String> posicion,
      Value<double> progreso,
      Value<DateTime> actualizadoEn,
    });

final class $$ProgresoLecturaTableReferences
    extends BaseReferences<_$AppDatabase, $ProgresoLecturaTable, Progreso> {
  $$ProgresoLecturaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('progreso_lectura__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<int>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProgresoLecturaTableFilterComposer
    extends Composer<_$AppDatabase, $ProgresoLecturaTable> {
  $$ProgresoLecturaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progreso => $composableBuilder(
    column: $table.progreso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgresoLecturaTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgresoLecturaTable> {
  $$ProgresoLecturaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progreso => $composableBuilder(
    column: $table.progreso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgresoLecturaTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgresoLecturaTable> {
  $$ProgresoLecturaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get posicion =>
      $composableBuilder(column: $table.posicion, builder: (column) => column);

  GeneratedColumn<double> get progreso =>
      $composableBuilder(column: $table.progreso, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgresoLecturaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgresoLecturaTable,
          Progreso,
          $$ProgresoLecturaTableFilterComposer,
          $$ProgresoLecturaTableOrderingComposer,
          $$ProgresoLecturaTableAnnotationComposer,
          $$ProgresoLecturaTableCreateCompanionBuilder,
          $$ProgresoLecturaTableUpdateCompanionBuilder,
          (Progreso, $$ProgresoLecturaTableReferences),
          Progreso,
          PrefetchHooks Function({bool libroId})
        > {
  $$ProgresoLecturaTableTableManager(
    _$AppDatabase db,
    $ProgresoLecturaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgresoLecturaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgresoLecturaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgresoLecturaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> libroId = const Value.absent(),
                Value<String> posicion = const Value.absent(),
                Value<double> progreso = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
              }) => ProgresoLecturaCompanion(
                libroId: libroId,
                posicion: posicion,
                progreso: progreso,
                actualizadoEn: actualizadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> libroId = const Value.absent(),
                required String posicion,
                Value<double> progreso = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
              }) => ProgresoLecturaCompanion.insert(
                libroId: libroId,
                posicion: posicion,
                progreso: progreso,
                actualizadoEn: actualizadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgresoLecturaTable, Progreso>(table),
                  $$ProgresoLecturaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.libroId,
                        referencedTable: $$ProgresoLecturaTableReferences
                            ._libroIdTable(db),
                        referencedColumn: $$ProgresoLecturaTableReferences
                            ._libroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProgresoLecturaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgresoLecturaTable,
      Progreso,
      $$ProgresoLecturaTableFilterComposer,
      $$ProgresoLecturaTableOrderingComposer,
      $$ProgresoLecturaTableAnnotationComposer,
      $$ProgresoLecturaTableCreateCompanionBuilder,
      $$ProgresoLecturaTableUpdateCompanionBuilder,
      (Progreso, $$ProgresoLecturaTableReferences),
      Progreso,
      PrefetchHooks Function({bool libroId})
    >;
typedef $$DatosPendientesTableCreateCompanionBuilder =
    DatosPendientesCompanion Function({
      required String hash,
      required String datos,
      required int recibidoMs,
      Value<int> rowid,
    });
typedef $$DatosPendientesTableUpdateCompanionBuilder =
    DatosPendientesCompanion Function({
      Value<String> hash,
      Value<String> datos,
      Value<int> recibidoMs,
      Value<int> rowid,
    });

class $$DatosPendientesTableFilterComposer
    extends Composer<_$AppDatabase, $DatosPendientesTable> {
  $$DatosPendientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recibidoMs => $composableBuilder(
    column: $table.recibidoMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DatosPendientesTableOrderingComposer
    extends Composer<_$AppDatabase, $DatosPendientesTable> {
  $$DatosPendientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recibidoMs => $composableBuilder(
    column: $table.recibidoMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DatosPendientesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DatosPendientesTable> {
  $$DatosPendientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<String> get datos =>
      $composableBuilder(column: $table.datos, builder: (column) => column);

  GeneratedColumn<int> get recibidoMs => $composableBuilder(
    column: $table.recibidoMs,
    builder: (column) => column,
  );
}

class $$DatosPendientesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DatosPendientesTable,
          DatoPendiente,
          $$DatosPendientesTableFilterComposer,
          $$DatosPendientesTableOrderingComposer,
          $$DatosPendientesTableAnnotationComposer,
          $$DatosPendientesTableCreateCompanionBuilder,
          $$DatosPendientesTableUpdateCompanionBuilder,
          (
            DatoPendiente,
            BaseReferences<_$AppDatabase, $DatosPendientesTable, DatoPendiente>,
          ),
          DatoPendiente,
          PrefetchHooks Function()
        > {
  $$DatosPendientesTableTableManager(
    _$AppDatabase db,
    $DatosPendientesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DatosPendientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DatosPendientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DatosPendientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hash = const Value.absent(),
                Value<String> datos = const Value.absent(),
                Value<int> recibidoMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DatosPendientesCompanion(
                hash: hash,
                datos: datos,
                recibidoMs: recibidoMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String hash,
                required String datos,
                required int recibidoMs,
                Value<int> rowid = const Value.absent(),
              }) => DatosPendientesCompanion.insert(
                hash: hash,
                datos: datos,
                recibidoMs: recibidoMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DatosPendientesTable, DatoPendiente>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DatosPendientesTable,
                    DatoPendiente
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DatosPendientesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DatosPendientesTable,
      DatoPendiente,
      $$DatosPendientesTableFilterComposer,
      $$DatosPendientesTableOrderingComposer,
      $$DatosPendientesTableAnnotationComposer,
      $$DatosPendientesTableCreateCompanionBuilder,
      $$DatosPendientesTableUpdateCompanionBuilder,
      (
        DatoPendiente,
        BaseReferences<_$AppDatabase, $DatosPendientesTable, DatoPendiente>,
      ),
      DatoPendiente,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LibrosTableTableManager get libros =>
      $$LibrosTableTableManager(_db, _db.libros);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$LibrosCategoriasTableTableManager get librosCategorias =>
      $$LibrosCategoriasTableTableManager(_db, _db.librosCategorias);
  $$ColeccionesTableTableManager get colecciones =>
      $$ColeccionesTableTableManager(_db, _db.colecciones);
  $$LibrosColeccionesTableTableManager get librosColecciones =>
      $$LibrosColeccionesTableTableManager(_db, _db.librosColecciones);
  $$PeriodosLecturaTableTableManager get periodosLectura =>
      $$PeriodosLecturaTableTableManager(_db, _db.periodosLectura);
  $$BorradosTableTableManager get borrados =>
      $$BorradosTableTableManager(_db, _db.borrados);
  $$AnotacionesTableTableManager get anotaciones =>
      $$AnotacionesTableTableManager(_db, _db.anotaciones);
  $$MetasLecturaTableTableManager get metasLectura =>
      $$MetasLecturaTableTableManager(_db, _db.metasLectura);
  $$CarpetasTableTableManager get carpetas =>
      $$CarpetasTableTableManager(_db, _db.carpetas);
  $$PreferenciasTableTableManager get preferencias =>
      $$PreferenciasTableTableManager(_db, _db.preferencias);
  $$SesionesLecturaTableTableManager get sesionesLectura =>
      $$SesionesLecturaTableTableManager(_db, _db.sesionesLectura);
  $$ProgresoLecturaTableTableManager get progresoLectura =>
      $$ProgresoLecturaTableTableManager(_db, _db.progresoLectura);
  $$DatosPendientesTableTableManager get datosPendientes =>
      $$DatosPendientesTableTableManager(_db, _db.datosPendientes);
}
