// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reservation_database.dart';

// ignore_for_file: type=lint
class $ReservationsTable extends Reservations
    with TableInfo<$ReservationsTable, Reservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReservationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flightReferenceMeta = const VerificationMeta(
    'flightReference',
  );
  @override
  late final GeneratedColumn<String> flightReference = GeneratedColumn<String>(
    'flight_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reservationDateMeta = const VerificationMeta(
    'reservationDate',
  );
  @override
  late final GeneratedColumn<DateTime> reservationDate =
      GeneratedColumn<DateTime>(
        'reservation_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    flightReference,
    name,
    reservationDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reservations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('flight_reference')) {
      context.handle(
        _flightReferenceMeta,
        flightReference.isAcceptableOrUnknown(
          data['flight_reference']!,
          _flightReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_flightReferenceMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('reservation_date')) {
      context.handle(
        _reservationDateMeta,
        reservationDate.isAcceptableOrUnknown(
          data['reservation_date']!,
          _reservationDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reservationDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reservation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_id'],
      )!,
      flightReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flight_reference'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      reservationDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reservation_date'],
      )!,
    );
  }

  @override
  $ReservationsTable createAlias(String alias) {
    return $ReservationsTable(attachedDatabase, alias);
  }
}

class ReservationsCompanion extends UpdateCompanion<Reservation> {
  final Value<int> id;
  final Value<int> customerId;
  final Value<String> flightReference;
  final Value<String> name;
  final Value<DateTime> reservationDate;
  const ReservationsCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.flightReference = const Value.absent(),
    this.name = const Value.absent(),
    this.reservationDate = const Value.absent(),
  });
  ReservationsCompanion.insert({
    this.id = const Value.absent(),
    required int customerId,
    required String flightReference,
    required String name,
    required DateTime reservationDate,
  }) : customerId = Value(customerId),
       flightReference = Value(flightReference),
       name = Value(name),
       reservationDate = Value(reservationDate);
  static Insertable<Reservation> custom({
    Expression<int>? id,
    Expression<int>? customerId,
    Expression<String>? flightReference,
    Expression<String>? name,
    Expression<DateTime>? reservationDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (flightReference != null) 'flight_reference': flightReference,
      if (name != null) 'name': name,
      if (reservationDate != null) 'reservation_date': reservationDate,
    });
  }

  ReservationsCompanion copyWith({
    Value<int>? id,
    Value<int>? customerId,
    Value<String>? flightReference,
    Value<String>? name,
    Value<DateTime>? reservationDate,
  }) {
    return ReservationsCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      flightReference: flightReference ?? this.flightReference,
      name: name ?? this.name,
      reservationDate: reservationDate ?? this.reservationDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<int>(customerId.value);
    }
    if (flightReference.present) {
      map['flight_reference'] = Variable<String>(flightReference.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (reservationDate.present) {
      map['reservation_date'] = Variable<DateTime>(reservationDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservationsCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('flightReference: $flightReference, ')
          ..write('name: $name, ')
          ..write('reservationDate: $reservationDate')
          ..write(')'))
        .toString();
  }
}

abstract class _$ReservationDatabase extends GeneratedDatabase {
  _$ReservationDatabase(QueryExecutor e) : super(e);
  $ReservationDatabaseManager get managers => $ReservationDatabaseManager(this);
  late final $ReservationsTable reservations = $ReservationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [reservations];
}

typedef $$ReservationsTableCreateCompanionBuilder =
    ReservationsCompanion Function({
      Value<int> id,
      required int customerId,
      required String flightReference,
      required String name,
      required DateTime reservationDate,
    });
typedef $$ReservationsTableUpdateCompanionBuilder =
    ReservationsCompanion Function({
      Value<int> id,
      Value<int> customerId,
      Value<String> flightReference,
      Value<String> name,
      Value<DateTime> reservationDate,
    });

class $$ReservationsTableFilterComposer
    extends Composer<_$ReservationDatabase, $ReservationsTable> {
  $$ReservationsTableFilterComposer({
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

  ColumnFilters<int> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flightReference => $composableBuilder(
    column: $table.flightReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reservationDate => $composableBuilder(
    column: $table.reservationDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReservationsTableOrderingComposer
    extends Composer<_$ReservationDatabase, $ReservationsTable> {
  $$ReservationsTableOrderingComposer({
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

  ColumnOrderings<int> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flightReference => $composableBuilder(
    column: $table.flightReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reservationDate => $composableBuilder(
    column: $table.reservationDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReservationsTableAnnotationComposer
    extends Composer<_$ReservationDatabase, $ReservationsTable> {
  $$ReservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flightReference => $composableBuilder(
    column: $table.flightReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get reservationDate => $composableBuilder(
    column: $table.reservationDate,
    builder: (column) => column,
  );
}

class $$ReservationsTableTableManager
    extends
        RootTableManager<
          _$ReservationDatabase,
          $ReservationsTable,
          Reservation,
          $$ReservationsTableFilterComposer,
          $$ReservationsTableOrderingComposer,
          $$ReservationsTableAnnotationComposer,
          $$ReservationsTableCreateCompanionBuilder,
          $$ReservationsTableUpdateCompanionBuilder,
          (
            Reservation,
            BaseReferences<
              _$ReservationDatabase,
              $ReservationsTable,
              Reservation
            >,
          ),
          Reservation,
          PrefetchHooks Function()
        > {
  $$ReservationsTableTableManager(
    _$ReservationDatabase db,
    $ReservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> customerId = const Value.absent(),
                Value<String> flightReference = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> reservationDate = const Value.absent(),
              }) => ReservationsCompanion(
                id: id,
                customerId: customerId,
                flightReference: flightReference,
                name: name,
                reservationDate: reservationDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int customerId,
                required String flightReference,
                required String name,
                required DateTime reservationDate,
              }) => ReservationsCompanion.insert(
                id: id,
                customerId: customerId,
                flightReference: flightReference,
                name: name,
                reservationDate: reservationDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReservationsTable, Reservation>(table),
                  BaseReferences<
                    _$ReservationDatabase,
                    $ReservationsTable,
                    Reservation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$ReservationDatabase,
      $ReservationsTable,
      Reservation,
      $$ReservationsTableFilterComposer,
      $$ReservationsTableOrderingComposer,
      $$ReservationsTableAnnotationComposer,
      $$ReservationsTableCreateCompanionBuilder,
      $$ReservationsTableUpdateCompanionBuilder,
      (
        Reservation,
        BaseReferences<_$ReservationDatabase, $ReservationsTable, Reservation>,
      ),
      Reservation,
      PrefetchHooks Function()
    >;

class $ReservationDatabaseManager {
  final _$ReservationDatabase _db;
  $ReservationDatabaseManager(this._db);
  $$ReservationsTableTableManager get reservations =>
      $$ReservationsTableTableManager(_db, _db.reservations);
}
