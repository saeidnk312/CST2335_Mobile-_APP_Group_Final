import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'flight.dart';

part 'flight_database.g.dart';

/// Defines the flight records stored in the database.
@UseRowClass(Flight)
class Flights extends Table {
  /// The unique ID assigned to each flight.
  IntColumn get id => integer().autoIncrement()();

  /// The flight number, such as AC 456.
  TextColumn get flightNumber => text()();

  /// The city where the flight departs from.
  TextColumn get departureCity => text()();

  /// The city where the flight arrives.
  TextColumn get destinationCity => text()();

  /// The departure time, stored as text such as 14:30.
  TextColumn get departureTime => text()();

  /// The arrival time, stored as text such as 17:05.
  TextColumn get arrivalTime => text()();
}

/// Stores flights and provides methods to manage them.
@DriftDatabase(tables: [Flights])
class FlightDatabase extends _$FlightDatabase {
  /// Opens the persistent flight database.
  FlightDatabase() : super(driftDatabase(name: 'airline_flights'));

  /// Uses a supplied connection to test storage without opening app data.
  FlightDatabase.forTesting(super.executor);

  /// The current version of the database structure.
  @override
  int get schemaVersion => 1;

  /// Returns all flights ordered by departure city, then departure time.
  Future<List<Flight>> getAllFlights() {
    return (select(flights)
      ..orderBy([
            (table) => OrderingTerm.asc(table.departureCity),
            (table) => OrderingTerm.asc(table.departureTime),
            (table) => OrderingTerm.asc(table.id),
      ]))
        .get();
  }

  /// Returns the flight with the given ID, or null if it does not exist.
  Future<Flight?> getFlight(int id) {
    return (select(flights)..where((table) => table.id.equals(id)))
        .getSingleOrNull();
  }

  /// Adds a flight and returns its new database ID.
  Future<int> addFlight(Flight flight) {
    validateFlight(flight);
    return into(flights).insert(
      FlightsCompanion.insert(
        flightNumber: flight.flightNumber.trim(),
        departureCity: flight.departureCity.trim(),
        destinationCity: flight.destinationCity.trim(),
        departureTime: flight.departureTime.trim(),
        arrivalTime: flight.arrivalTime.trim(),
      ),
    );
  }

  /// Updates the flight with the given ID and returns the row count.
  Future<int> updateFlight(int id, Flight flight) {
    validateFlight(flight);
    return (update(flights)..where((table) => table.id.equals(id))).write(
      FlightsCompanion(
        flightNumber: Value(flight.flightNumber.trim()),
        departureCity: Value(flight.departureCity.trim()),
        destinationCity: Value(flight.destinationCity.trim()),
        departureTime: Value(flight.departureTime.trim()),
        arrivalTime: Value(flight.arrivalTime.trim()),
      ),
    );
  }

  /// Deletes the flight with the given ID and returns the row count.
  Future<int> deleteFlight(int id) {
    return (delete(flights)..where((table) => table.id.equals(id))).go();
  }

  /// Checks that every field has a value before saving a flight.
  ///
  /// Throws an [ArgumentError] if any field is empty.
  void validateFlight(Flight flight) {
    if (flight.flightNumber.trim().isEmpty ||
        flight.departureCity.trim().isEmpty ||
        flight.destinationCity.trim().isEmpty ||
        flight.departureTime.trim().isEmpty ||
        flight.arrivalTime.trim().isEmpty) {
      throw ArgumentError('All flight fields are required.');
    }
  }
}