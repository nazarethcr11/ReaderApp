// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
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
  static const VerificationMeta _posicionMeta = const VerificationMeta(
    'posicion',
  );
  @override
  late final GeneratedColumn<String> posicion = GeneratedColumn<String>(
    'posicion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<EstadoLectura, String> estado =
      GeneratedColumn<String>(
        'estado',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(EstadoLectura.porLeer.name),
      ).withConverter<EstadoLectura>($LibrosTable.$converterestado);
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
    posicion,
    progreso,
    estado,
    favorito,
    quitado,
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
    if (data.containsKey('posicion')) {
      context.handle(
        _posicionMeta,
        posicion.isAcceptableOrUnknown(data['posicion']!, _posicionMeta),
      );
    }
    if (data.containsKey('progreso')) {
      context.handle(
        _progresoMeta,
        progreso.isAcceptableOrUnknown(data['progreso']!, _progresoMeta),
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
      posicion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posicion'],
      ),
      progreso: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progreso'],
      )!,
      estado: $LibrosTable.$converterestado.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estado'],
        )!,
      ),
      favorito: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorito'],
      )!,
      quitado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quitado'],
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
  final DateTime? ultimaLectura;

  /// Última posición de lectura, como localizador del motor de su formato
  /// (en PDF, el número de página). Null si nunca se ha abierto.
  final String? posicion;

  /// Avance de la lectura, de 0 a 1.
  final double progreso;
  final EstadoLectura estado;
  final bool favorito;

  /// El usuario lo quitó de la biblioteca sin borrar el archivo. La fila se
  /// conserva para que el siguiente escaneo no lo vuelva a añadir.
  final bool quitado;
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
    this.posicion,
    required this.progreso,
    required this.estado,
    required this.favorito,
    required this.quitado,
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
    if (!nullToAbsent || posicion != null) {
      map['posicion'] = Variable<String>(posicion);
    }
    map['progreso'] = Variable<double>(progreso);
    {
      map['estado'] = Variable<String>(
        $LibrosTable.$converterestado.toSql(estado),
      );
    }
    map['favorito'] = Variable<bool>(favorito);
    map['quitado'] = Variable<bool>(quitado);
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
      posicion: posicion == null && nullToAbsent
          ? const Value.absent()
          : Value(posicion),
      progreso: Value(progreso),
      estado: Value(estado),
      favorito: Value(favorito),
      quitado: Value(quitado),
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
      posicion: serializer.fromJson<String?>(json['posicion']),
      progreso: serializer.fromJson<double>(json['progreso']),
      estado: $LibrosTable.$converterestado.fromJson(
        serializer.fromJson<String>(json['estado']),
      ),
      favorito: serializer.fromJson<bool>(json['favorito']),
      quitado: serializer.fromJson<bool>(json['quitado']),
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
      'posicion': serializer.toJson<String?>(posicion),
      'progreso': serializer.toJson<double>(progreso),
      'estado': serializer.toJson<String>(
        $LibrosTable.$converterestado.toJson(estado),
      ),
      'favorito': serializer.toJson<bool>(favorito),
      'quitado': serializer.toJson<bool>(quitado),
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
    Value<String?> posicion = const Value.absent(),
    double? progreso,
    EstadoLectura? estado,
    bool? favorito,
    bool? quitado,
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
    posicion: posicion.present ? posicion.value : this.posicion,
    progreso: progreso ?? this.progreso,
    estado: estado ?? this.estado,
    favorito: favorito ?? this.favorito,
    quitado: quitado ?? this.quitado,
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
      posicion: data.posicion.present ? data.posicion.value : this.posicion,
      progreso: data.progreso.present ? data.progreso.value : this.progreso,
      estado: data.estado.present ? data.estado.value : this.estado,
      favorito: data.favorito.present ? data.favorito.value : this.favorito,
      quitado: data.quitado.present ? data.quitado.value : this.quitado,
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
          ..write('posicion: $posicion, ')
          ..write('progreso: $progreso, ')
          ..write('estado: $estado, ')
          ..write('favorito: $favorito, ')
          ..write('quitado: $quitado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
    posicion,
    progreso,
    estado,
    favorito,
    quitado,
  );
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
          other.posicion == this.posicion &&
          other.progreso == this.progreso &&
          other.estado == this.estado &&
          other.favorito == this.favorito &&
          other.quitado == this.quitado);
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
  final Value<String?> posicion;
  final Value<double> progreso;
  final Value<EstadoLectura> estado;
  final Value<bool> favorito;
  final Value<bool> quitado;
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
    this.posicion = const Value.absent(),
    this.progreso = const Value.absent(),
    this.estado = const Value.absent(),
    this.favorito = const Value.absent(),
    this.quitado = const Value.absent(),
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
    this.posicion = const Value.absent(),
    this.progreso = const Value.absent(),
    this.estado = const Value.absent(),
    this.favorito = const Value.absent(),
    this.quitado = const Value.absent(),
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
    Expression<String>? posicion,
    Expression<double>? progreso,
    Expression<String>? estado,
    Expression<bool>? favorito,
    Expression<bool>? quitado,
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
      if (posicion != null) 'posicion': posicion,
      if (progreso != null) 'progreso': progreso,
      if (estado != null) 'estado': estado,
      if (favorito != null) 'favorito': favorito,
      if (quitado != null) 'quitado': quitado,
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
    Value<String?>? posicion,
    Value<double>? progreso,
    Value<EstadoLectura>? estado,
    Value<bool>? favorito,
    Value<bool>? quitado,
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
      posicion: posicion ?? this.posicion,
      progreso: progreso ?? this.progreso,
      estado: estado ?? this.estado,
      favorito: favorito ?? this.favorito,
      quitado: quitado ?? this.quitado,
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
    if (posicion.present) {
      map['posicion'] = Variable<String>(posicion.value);
    }
    if (progreso.present) {
      map['progreso'] = Variable<double>(progreso.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(
        $LibrosTable.$converterestado.toSql(estado.value),
      );
    }
    if (favorito.present) {
      map['favorito'] = Variable<bool>(favorito.value);
    }
    if (quitado.present) {
      map['quitado'] = Variable<bool>(quitado.value);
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
          ..write('posicion: $posicion, ')
          ..write('progreso: $progreso, ')
          ..write('estado: $estado, ')
          ..write('favorito: $favorito, ')
          ..write('quitado: $quitado')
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
  List<GeneratedColumn> get $columns => [id, nombre, creadaEn];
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
  final DateTime creadaEn;
  const Coleccion({
    required this.id,
    required this.nombre,
    required this.creadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['creada_en'] = Variable<DateTime>(creadaEn);
    return map;
  }

  ColeccionesCompanion toCompanion(bool nullToAbsent) {
    return ColeccionesCompanion(
      id: Value(id),
      nombre: Value(nombre),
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
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
    };
  }

  Coleccion copyWith({int? id, String? nombre, DateTime? creadaEn}) =>
      Coleccion(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        creadaEn: creadaEn ?? this.creadaEn,
      );
  Coleccion copyWithCompanion(ColeccionesCompanion data) {
    return Coleccion(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Coleccion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, creadaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Coleccion &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.creadaEn == this.creadaEn);
}

class ColeccionesCompanion extends UpdateCompanion<Coleccion> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<DateTime> creadaEn;
  const ColeccionesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.creadaEn = const Value.absent(),
  });
  ColeccionesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.creadaEn = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Coleccion> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<DateTime>? creadaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (creadaEn != null) 'creada_en': creadaEn,
    });
  }

  ColeccionesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<DateTime>? creadaEn,
  }) {
    return ColeccionesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CarpetasTable carpetas = $CarpetasTable(this);
  late final $PreferenciasTable preferencias = $PreferenciasTable(this);
  late final $LibrosTable libros = $LibrosTable(this);
  late final $ColeccionesTable colecciones = $ColeccionesTable(this);
  late final $LibrosColeccionesTable librosColecciones =
      $LibrosColeccionesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    carpetas,
    preferencias,
    libros,
    colecciones,
    librosColecciones,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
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
  ]);
}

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
  Value<String?> posicion,
  Value<double> progreso,
  Value<EstadoLectura> estado,
  Value<bool> favorito,
  Value<bool> quitado,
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
  Value<String?> posicion,
  Value<double> progreso,
  Value<EstadoLectura> estado,
  Value<bool> favorito,
  Value<bool> quitado,
});

final class $$LibrosTableReferences
    extends BaseReferences<_$AppDatabase, $LibrosTable, Libro> {
  $$LibrosTableReferences(super.$_db, super.$_table, super.$_typedResult);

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

  ColumnFilters<String> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progreso => $composableBuilder(
    column: $table.progreso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoLectura, EstadoLectura, String>
  get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get favorito => $composableBuilder(
    column: $table.favorito,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quitado => $composableBuilder(
    column: $table.quitado,
    builder: (column) => ColumnFilters(column),
  );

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

  ColumnOrderings<String> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progreso => $composableBuilder(
    column: $table.progreso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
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

  GeneratedColumn<String> get posicion =>
      $composableBuilder(column: $table.posicion, builder: (column) => column);

  GeneratedColumn<double> get progreso =>
      $composableBuilder(column: $table.progreso, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstadoLectura, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<bool> get favorito =>
      $composableBuilder(column: $table.favorito, builder: (column) => column);

  GeneratedColumn<bool> get quitado =>
      $composableBuilder(column: $table.quitado, builder: (column) => column);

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
          PrefetchHooks Function({bool librosColeccionesRefs})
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
                Value<String?> posicion = const Value.absent(),
                Value<double> progreso = const Value.absent(),
                Value<EstadoLectura> estado = const Value.absent(),
                Value<bool> favorito = const Value.absent(),
                Value<bool> quitado = const Value.absent(),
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
                posicion: posicion,
                progreso: progreso,
                estado: estado,
                favorito: favorito,
                quitado: quitado,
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
                Value<String?> posicion = const Value.absent(),
                Value<double> progreso = const Value.absent(),
                Value<EstadoLectura> estado = const Value.absent(),
                Value<bool> favorito = const Value.absent(),
                Value<bool> quitado = const Value.absent(),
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
                posicion: posicion,
                progreso: progreso,
                estado: estado,
                favorito: favorito,
                quitado: quitado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibrosTable, Libro>(table),
                  $$LibrosTableReferences(db, table, e),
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
                      Libro,
                      $LibrosTable,
                      LibroEnColeccion,
                      $LibrosColeccionesTable
                    >(
                      currentTable: table,
                      referencedTable: $$LibrosTableReferences
                          ._librosColeccionesRefsTable(db),
                      managerFromTypedResult: (p0) => $$LibrosTableReferences(
                        db,
                        table,
                        p0,
                      ).librosColeccionesRefs,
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
      PrefetchHooks Function({bool librosColeccionesRefs})
    >;
typedef $$ColeccionesTableCreateCompanionBuilder =
    ColeccionesCompanion Function({
      Value<int> id,
      required String nombre,
      Value<DateTime> creadaEn,
    });
typedef $$ColeccionesTableUpdateCompanionBuilder =
    ColeccionesCompanion Function({
      Value<int> id,
      Value<String> nombre,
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
                Value<DateTime> creadaEn = const Value.absent(),
              }) => ColeccionesCompanion(
                id: id,
                nombre: nombre,
                creadaEn: creadaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<DateTime> creadaEn = const Value.absent(),
              }) => ColeccionesCompanion.insert(
                id: id,
                nombre: nombre,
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CarpetasTableTableManager get carpetas =>
      $$CarpetasTableTableManager(_db, _db.carpetas);
  $$PreferenciasTableTableManager get preferencias =>
      $$PreferenciasTableTableManager(_db, _db.preferencias);
  $$LibrosTableTableManager get libros =>
      $$LibrosTableTableManager(_db, _db.libros);
  $$ColeccionesTableTableManager get colecciones =>
      $$ColeccionesTableTableManager(_db, _db.colecciones);
  $$LibrosColeccionesTableTableManager get librosColecciones =>
      $$LibrosColeccionesTableTableManager(_db, _db.librosColecciones);
}
