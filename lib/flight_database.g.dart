// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flight_database.dart';

// ignore_for_file: type=lint
class $FlightsTable extends Flights with TableInfo<$FlightsTable, Flight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlightsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _flightNumberMeta = const VerificationMeta(
    'flightNumber',
  );
  @override
  late final GeneratedColumn<String> flightNumber = GeneratedColumn<String>(
    'flight_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _departureCityMeta = const VerificationMeta(
    'departureCity',
  );
  @override
  late final GeneratedColumn<String> departureCity = GeneratedColumn<String>(
    'departure_city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationCityMeta = const VerificationMeta(
    'destinationCity',
  );
  @override
  late final GeneratedColumn<String> destinationCity = GeneratedColumn<String>(
    'destination_city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _departureTimeMeta = const VerificationMeta(
    'departureTime',
  );
  @override
  late final GeneratedColumn<String> departureTime = GeneratedColumn<String>(
    'departure_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arrivalTimeMeta = const VerificationMeta(
    'arrivalTime',
  );
  @override
  late final GeneratedColumn<String> arrivalTime = GeneratedColumn<String>(
    'arrival_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    flightNumber,
    departureCity,
    destinationCity,
    departureTime,
    arrivalTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flights';
  @override
  VerificationContext validateIntegrity(
    Insertable<Flight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('flight_number')) {
      context.handle(
        _flightNumberMeta,
        flightNumber.isAcceptableOrUnknown(
          data['flight_number']!,
          _flightNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_flightNumberMeta);
    }
    if (data.containsKey('departure_city')) {
      context.handle(
        _departureCityMeta,
        departureCity.isAcceptableOrUnknown(
          data['departure_city']!,
          _departureCityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_departureCityMeta);
    }
    if (data.containsKey('destination_city')) {
      context.handle(
        _destinationCityMeta,
        destinationCity.isAcceptableOrUnknown(
          data['destination_city']!,
          _destinationCityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationCityMeta);
    }
    if (data.containsKey('departure_time')) {
      context.handle(
        _departureTimeMeta,
        departureTime.isAcceptableOrUnknown(
          data['departure_time']!,
          _departureTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_departureTimeMeta);
    }
    if (data.containsKey('arrival_time')) {
      context.handle(
        _arrivalTimeMeta,
        arrivalTime.isAcceptableOrUnknown(
          data['arrival_time']!,
          _arrivalTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_arrivalTimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Flight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Flight(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      flightNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flight_number'],
      )!,
      departureCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}departure_city'],
      )!,
      destinationCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_city'],
      )!,
      departureTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}departure_time'],
      )!,
      arrivalTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arrival_time'],
      )!,
    );
  }

  @override
  $FlightsTable createAlias(String alias) {
    return $FlightsTable(attachedDatabase, alias);
  }
}

class FlightsCompanion extends UpdateCompanion<Flight> {
  final Value<int> id;
  final Value<String> flightNumber;
  final Value<String> departureCity;
  final Value<String> destinationCity;
  final Value<String> departureTime;
  final Value<String> arrivalTime;
  const FlightsCompanion({
    this.id = const Value.absent(),
    this.flightNumber = const Value.absent(),
    this.departureCity = const Value.absent(),
    this.destinationCity = const Value.absent(),
    this.departureTime = const Value.absent(),
    this.arrivalTime = const Value.absent(),
  });
  FlightsCompanion.insert({
    this.id = const Value.absent(),
    required String flightNumber,
    required String departureCity,
    required String destinationCity,
    required String departureTime,
    required String arrivalTime,
  }) : flightNumber = Value(flightNumber),
       departureCity = Value(departureCity),
       destinationCity = Value(destinationCity),
       departureTime = Value(departureTime),
       arrivalTime = Value(arrivalTime);
  static Insertable<Flight> custom({
    Expression<int>? id,
    Expression<String>? flightNumber,
    Expression<String>? departureCity,
    Expression<String>? destinationCity,
    Expression<String>? departureTime,
    Expression<String>? arrivalTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (flightNumber != null) 'flight_number': flightNumber,
      if (departureCity != null) 'departure_city': departureCity,
      if (destinationCity != null) 'destination_city': destinationCity,
      if (departureTime != null) 'departure_time': departureTime,
      if (arrivalTime != null) 'arrival_time': arrivalTime,
    });
  }

  FlightsCompanion copyWith({
    Value<int>? id,
    Value<String>? flightNumber,
    Value<String>? departureCity,
    Value<String>? destinationCity,
    Value<String>? departureTime,
    Value<String>? arrivalTime,
  }) {
    return FlightsCompanion(
      id: id ?? this.id,
      flightNumber: flightNumber ?? this.flightNumber,
      departureCity: departureCity ?? this.departureCity,
      destinationCity: destinationCity ?? this.destinationCity,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (flightNumber.present) {
      map['flight_number'] = Variable<String>(flightNumber.value);
    }
    if (departureCity.present) {
      map['departure_city'] = Variable<String>(departureCity.value);
    }
    if (destinationCity.present) {
      map['destination_city'] = Variable<String>(destinationCity.value);
    }
    if (departureTime.present) {
      map['departure_time'] = Variable<String>(departureTime.value);
    }
    if (arrivalTime.present) {
      map['arrival_time'] = Variable<String>(arrivalTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlightsCompanion(')
          ..write('id: $id, ')
          ..write('flightNumber: $flightNumber, ')
          ..write('departureCity: $departureCity, ')
          ..write('destinationCity: $destinationCity, ')
          ..write('departureTime: $departureTime, ')
          ..write('arrivalTime: $arrivalTime')
          ..write(')'))
        .toString();
  }
}

abstract class _$FlightDatabase extends GeneratedDatabase {
  _$FlightDatabase(QueryExecutor e) : super(e);
  $FlightDatabaseManager get managers => $FlightDatabaseManager(this);
  late final $FlightsTable flights = $FlightsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [flights];
}

typedef $$FlightsTableCreateCompanionBuilder = FlightsCompanion Function({
  Value<int> id,
  required String flightNumber,
  required String departureCity,
  required String destinationCity,
  required String departureTime,
  required String arrivalTime,
});
typedef $$FlightsTableUpdateCompanionBuilder = FlightsCompanion Function({
  Value<int> id,
  Value<String> flightNumber,
  Value<String> departureCity,
  Value<String> destinationCity,
  Value<String> departureTime,
  Value<String> arrivalTime,
});

class $$FlightsTableFilterComposer
    extends Composer<_$FlightDatabase, $FlightsTable> {
  $$FlightsTableFilterComposer({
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

  ColumnFilters<String> get flightNumber => $composableBuilder(
    column: $table.flightNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departureCity => $composableBuilder(
    column: $table.departureCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationCity => $composableBuilder(
    column: $table.destinationCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departureTime => $composableBuilder(
    column: $table.departureTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FlightsTableOrderingComposer
    extends Composer<_$FlightDatabase, $FlightsTable> {
  $$FlightsTableOrderingComposer({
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

  ColumnOrderings<String> get flightNumber => $composableBuilder(
    column: $table.flightNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departureCity => $composableBuilder(
    column: $table.departureCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationCity => $composableBuilder(
    column: $table.destinationCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departureTime => $composableBuilder(
    column: $table.departureTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FlightsTableAnnotationComposer
    extends Composer<_$FlightDatabase, $FlightsTable> {
  $$FlightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get flightNumber => $composableBuilder(
    column: $table.flightNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get departureCity => $composableBuilder(
    column: $table.departureCity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationCity => $composableBuilder(
    column: $table.destinationCity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get departureTime => $composableBuilder(
    column: $table.departureTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => column,
  );
}

class $$FlightsTableTableManager
    extends
        RootTableManager<
          _$FlightDatabase,
          $FlightsTable,
          Flight,
          $$FlightsTableFilterComposer,
          $$FlightsTableOrderingComposer,
          $$FlightsTableAnnotationComposer,
          $$FlightsTableCreateCompanionBuilder,
          $$FlightsTableUpdateCompanionBuilder,
          (Flight, BaseReferences<_$FlightDatabase, $FlightsTable, Flight>),
          Flight,
          PrefetchHooks Function()
        > {
  $$FlightsTableTableManager(_$FlightDatabase db, $FlightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> flightNumber = const Value.absent(),
                Value<String> departureCity = const Value.absent(),
                Value<String> destinationCity = const Value.absent(),
                Value<String> departureTime = const Value.absent(),
                Value<String> arrivalTime = const Value.absent(),
              }) => FlightsCompanion(
                id: id,
                flightNumber: flightNumber,
                departureCity: departureCity,
                destinationCity: destinationCity,
                departureTime: departureTime,
                arrivalTime: arrivalTime,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String flightNumber,
                required String departureCity,
                required String destinationCity,
                required String departureTime,
                required String arrivalTime,
              }) => FlightsCompanion.insert(
                id: id,
                flightNumber: flightNumber,
                departureCity: departureCity,
                destinationCity: destinationCity,
                departureTime: departureTime,
                arrivalTime: arrivalTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FlightsTable, Flight>(table),
                  BaseReferences<_$FlightDatabase, $FlightsTable, Flight>(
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

typedef $$FlightsTableProcessedTableManager =
    ProcessedTableManager<
      _$FlightDatabase,
      $FlightsTable,
      Flight,
      $$FlightsTableFilterComposer,
      $$FlightsTableOrderingComposer,
      $$FlightsTableAnnotationComposer,
      $$FlightsTableCreateCompanionBuilder,
      $$FlightsTableUpdateCompanionBuilder,
      (Flight, BaseReferences<_$FlightDatabase, $FlightsTable, Flight>),
      Flight,
      PrefetchHooks Function()
    >;

class $FlightDatabaseManager {
  final _$FlightDatabase _db;
  $FlightDatabaseManager(this._db);
  $$FlightsTableTableManager get flights =>
      $$FlightsTableTableManager(_db, _db.flights);
}
