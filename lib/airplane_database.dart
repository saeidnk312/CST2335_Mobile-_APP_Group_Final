import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'airplane.dart';

part 'airplane_database.g.dart';

/// Defines the airplane records stored in the database.
@UseRowClass(Airplane)
class Airplanes extends Table {
  /// The unique ID assigned to each airplane.
  IntColumn get id => integer().autoIncrement()();

  /// The type or model of the airplane.
  TextColumn get type => text()();

  /// The maximum number of passengers.
  IntColumn get passengerCapacity => integer()();

  /// The maximum speed in kilometres per hour.
  RealColumn get maxSpeed => real()();

  /// The maximum flight range in kilometres.
  RealColumn get range => real()();
}

/// Stores airplanes and provides methods to manage them.
@DriftDatabase(tables: [Airplanes])
class AirplaneDatabase extends _$AirplaneDatabase {
  /// Opens the persistent airplane database.
  AirplaneDatabase() : super(driftDatabase(name: 'airline_airplanes'));

  /// The current version of the database structure.
  @override
  int get schemaVersion => 1;

  /// Returns all airplanes ordered by type.
  Future<List<Airplane>> getAllAirplanes() {
    return (select(
      airplanes,
    )..orderBy([(table) => OrderingTerm.asc(table.type)])).get();
  }

  /// Adds an airplane and returns its new database ID.
  Future<int> addAirplane(Airplane airplane) {
    return into(airplanes).insert(
      AirplanesCompanion.insert(
        type: airplane.type,
        passengerCapacity: airplane.passengerCapacity,
        maxSpeed: airplane.maxSpeed,
        range: airplane.range,
      ),
    );
  }

  /// Updates the airplane with the given ID.
  Future<int> updateAirplane(int id, Airplane airplane) {
    return (update(airplanes)..where((table) => table.id.equals(id))).write(
      AirplanesCompanion(
        type: Value(airplane.type),
        passengerCapacity: Value(airplane.passengerCapacity),
        maxSpeed: Value(airplane.maxSpeed),
        range: Value(airplane.range),
      ),
    );
  }

  /// Deletes the airplane with the given ID.
  Future<int> deleteAirplane(int id) {
    return (delete(airplanes)..where((table) => table.id.equals(id))).go();
  }
}
