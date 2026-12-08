// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airplane_database.dart';

// ignore_for_file: type=lint
class $AirplanesTable extends Airplanes
    with TableInfo<$AirplanesTable, Airplane> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AirplanesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passengerCapacityMeta = const VerificationMeta(
    'passengerCapacity',
  );
  @override
  late final GeneratedColumn<int> passengerCapacity = GeneratedColumn<int>(
    'passenger_capacity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxSpeedMeta = const VerificationMeta(
    'maxSpeed',
  );
  @override
  late final GeneratedColumn<double> maxSpeed = GeneratedColumn<double>(
    'max_speed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeMeta = const VerificationMeta('range');
  @override
  late final GeneratedColumn<double> range = GeneratedColumn<double>(
    'range',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    passengerCapacity,
    maxSpeed,
    range,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'airplanes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Airplane> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('passenger_capacity')) {
      context.handle(
        _passengerCapacityMeta,
        passengerCapacity.isAcceptableOrUnknown(
          data['passenger_capacity']!,
          _passengerCapacityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passengerCapacityMeta);
    }
    if (data.containsKey('max_speed')) {
      context.handle(
        _maxSpeedMeta,
        maxSpeed.isAcceptableOrUnknown(data['max_speed']!, _maxSpeedMeta),
      );
    } else if (isInserting) {
      context.missing(_maxSpeedMeta);
    }
    if (data.containsKey('range')) {
      context.handle(
        _rangeMeta,
        range.isAcceptableOrUnknown(data['range']!, _rangeMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Airplane map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Airplane(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      passengerCapacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}passenger_capacity'],
      )!,
      maxSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_speed'],
      )!,
      range: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}range'],
      )!,
    );
  }

  @override
  $AirplanesTable createAlias(String alias) {
    return $AirplanesTable(attachedDatabase, alias);
  }
}

class AirplanesCompanion extends UpdateCompanion<Airplane> {
  final Value<int> id;
  final Value<String> type;
  final Value<int> passengerCapacity;
  final Value<double> maxSpeed;
  final Value<double> range;
  const AirplanesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.passengerCapacity = const Value.absent(),
    this.maxSpeed = const Value.absent(),
    this.range = const Value.absent(),
  });
  AirplanesCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required int passengerCapacity,
    required double maxSpeed,
    required double range,
  }) : type = Value(type),
       passengerCapacity = Value(passengerCapacity),
       maxSpeed = Value(maxSpeed),
       range = Value(range);
  static Insertable<Airplane> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<int>? passengerCapacity,
    Expression<double>? maxSpeed,
    Expression<double>? range,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (passengerCapacity != null) 'passenger_capacity': passengerCapacity,
      if (maxSpeed != null) 'max_speed': maxSpeed,
      if (range != null) 'range': range,
    });
  }

  AirplanesCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<int>? passengerCapacity,
    Value<double>? maxSpeed,
    Value<double>? range,
  }) {
    return AirplanesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      passengerCapacity: passengerCapacity ?? this.passengerCapacity,
      maxSpeed: maxSpeed ?? this.maxSpeed,
      range: range ?? this.range,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (passengerCapacity.present) {
      map['passenger_capacity'] = Variable<int>(passengerCapacity.value);
    }
    if (maxSpeed.present) {
      map['max_speed'] = Variable<double>(maxSpeed.value);
    }
    if (range.present) {
      map['range'] = Variable<double>(range.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AirplanesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('passengerCapacity: $passengerCapacity, ')
          ..write('maxSpeed: $maxSpeed, ')
          ..write('range: $range')
          ..write(')'))
        .toString();
  }
}

abstract class _$AirplaneDatabase extends GeneratedDatabase {
  _$AirplaneDatabase(QueryExecutor e) : super(e);
  $AirplaneDatabaseManager get managers => $AirplaneDatabaseManager(this);
  late final $AirplanesTable airplanes = $AirplanesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [airplanes];
}

typedef $$AirplanesTableCreateCompanionBuilder = AirplanesCompanion Function({
  Value<int> id,
  required String type,
  required int passengerCapacity,
  required double maxSpeed,
  required double range,
});
typedef $$AirplanesTableUpdateCompanionBuilder = AirplanesCompanion Function({
  Value<int> id,
  Value<String> type,
  Value<int> passengerCapacity,
  Value<double> maxSpeed,
  Value<double> range,
});

class $$AirplanesTableFilterComposer
    extends Composer<_$AirplaneDatabase, $AirplanesTable> {
  $$AirplanesTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passengerCapacity => $composableBuilder(
    column: $table.passengerCapacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSpeed => $composableBuilder(
    column: $table.maxSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get range => $composableBuilder(
    column: $table.range,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AirplanesTableOrderingComposer
    extends Composer<_$AirplaneDatabase, $AirplanesTable> {
  $$AirplanesTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passengerCapacity => $composableBuilder(
    column: $table.passengerCapacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSpeed => $composableBuilder(
    column: $table.maxSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get range => $composableBuilder(
    column: $table.range,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AirplanesTableAnnotationComposer
    extends Composer<_$AirplaneDatabase, $AirplanesTable> {
  $$AirplanesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get passengerCapacity => $composableBuilder(
    column: $table.passengerCapacity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxSpeed =>
      $composableBuilder(column: $table.maxSpeed, builder: (column) => column);

  GeneratedColumn<double> get range =>
      $composableBuilder(column: $table.range, builder: (column) => column);
}

class $$AirplanesTableTableManager
    extends
        RootTableManager<
          _$AirplaneDatabase,
          $AirplanesTable,
          Airplane,
          $$AirplanesTableFilterComposer,
          $$AirplanesTableOrderingComposer,
          $$AirplanesTableAnnotationComposer,
          $$AirplanesTableCreateCompanionBuilder,
          $$AirplanesTableUpdateCompanionBuilder,
          (
            Airplane,
            BaseReferences<_$AirplaneDatabase, $AirplanesTable, Airplane>,
          ),
          Airplane,
          PrefetchHooks Function()
        > {
  $$AirplanesTableTableManager(_$AirplaneDatabase db, $AirplanesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AirplanesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AirplanesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AirplanesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> passengerCapacity = const Value.absent(),
                Value<double> maxSpeed = const Value.absent(),
                Value<double> range = const Value.absent(),
              }) => AirplanesCompanion(
                id: id,
                type: type,
                passengerCapacity: passengerCapacity,
                maxSpeed: maxSpeed,
                range: range,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required int passengerCapacity,
                required double maxSpeed,
                required double range,
              }) => AirplanesCompanion.insert(
                id: id,
                type: type,
                passengerCapacity: passengerCapacity,
                maxSpeed: maxSpeed,
                range: range,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AirplanesTable, Airplane>(table),
                  BaseReferences<_$AirplaneDatabase, $AirplanesTable, Airplane>(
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

typedef $$AirplanesTableProcessedTableManager =
    ProcessedTableManager<
      _$AirplaneDatabase,
      $AirplanesTable,
      Airplane,
      $$AirplanesTableFilterComposer,
      $$AirplanesTableOrderingComposer,
      $$AirplanesTableAnnotationComposer,
      $$AirplanesTableCreateCompanionBuilder,
      $$AirplanesTableUpdateCompanionBuilder,
      (Airplane, BaseReferences<_$AirplaneDatabase, $AirplanesTable, Airplane>),
      Airplane,
      PrefetchHooks Function()
    >;

class $AirplaneDatabaseManager {
  final _$AirplaneDatabase _db;
  $AirplaneDatabaseManager(this._db);
  $$AirplanesTableTableManager get airplanes =>
      $$AirplanesTableTableManager(_db, _db.airplanes);
}
