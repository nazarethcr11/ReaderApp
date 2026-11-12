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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CarpetasTable carpetas = $CarpetasTable(this);
  late final $PreferenciasTable preferencias = $PreferenciasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [carpetas, preferencias];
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CarpetasTableTableManager get carpetas =>
      $$CarpetasTableTableManager(_db, _db.carpetas);
  $$PreferenciasTableTableManager get preferencias =>
      $$PreferenciasTableTableManager(_db, _db.preferencias);
}
