import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'reservation.dart';

part 'reservation_database.g.dart';

/// Defines the reservation records saved by this part of the application.
@UseRowClass(Reservation)
class Reservations extends Table {
  /// The unique ID assigned to each reservation.
  IntColumn get id => integer().autoIncrement()();

  /// Refers to a customer in the separate customer database.
  ///
  /// Customer existence must be checked when the booking form is connected.
  IntColumn get customerId => integer()();

  /// Stores the selected flight's reference as text.
  TextColumn get flightReference => text()();

  /// Stores the name entered for the reservation.
  TextColumn get name => text()();

  /// Stores the calendar day on which the customer will travel.
  DateTimeColumn get reservationDate => dateTime()();
}

/// Stores reservations and provides database operations for their screen.
@DriftDatabase(tables: [Reservations])
class ReservationDatabase extends _$ReservationDatabase {
  /// Opens the persistent reservation database.
  ReservationDatabase()
      : super(driftDatabase(name: 'airline_reservations'));

  /// Uses a supplied connection to test storage without opening app data.
  ReservationDatabase.forTesting(QueryExecutor executor) : super(executor);

  /// The current version of the reservation database structure.
  @override
  int get schemaVersion => 1;

  /// Returns reservations ordered by travel date, name, and database ID.
  Future<List<Reservation>> getAllReservations() {
    return (select(reservations)
      ..orderBy([
            (table) => OrderingTerm.asc(table.reservationDate),
            (table) => OrderingTerm.asc(table.name),
            (table) => OrderingTerm.asc(table.id),
      ]))
        .get();
  }

  /// Adds a reservation and returns its new database ID.
  Future<int> addReservation(Reservation reservation) {
    validateReservation(reservation);
    return into(reservations).insert(
      ReservationsCompanion.insert(
        customerId: reservation.customerId,
        flightReference: reservation.flightReference.trim(),
        name: reservation.name.trim(),
        reservationDate: travelDay(reservation.reservationDate),
      ),
    );
  }

  /// Updates the reservation with the given ID and returns the row count.
  Future<int> updateReservation(int id, Reservation reservation) {
    validateReservation(reservation);
    return (update(reservations)..where((table) => table.id.equals(id)))
        .write(
      ReservationsCompanion(
        customerId: Value(reservation.customerId),
        flightReference: Value(reservation.flightReference.trim()),
        name: Value(reservation.name.trim()),
        reservationDate: Value(travelDay(reservation.reservationDate)),
      ),
    );
  }

  /// Deletes a reservation by ID and returns the affected row count.
  Future<int> deleteReservation(int id) {
    return (delete(reservations)..where((table) => table.id.equals(id)))
        .go();
  }

  /// Checks required values before sending a reservation to the database.
  ///
  /// The booking screen must also check that the selected records exist.
  void validateReservation(Reservation reservation) {
    if (reservation.customerId <= 0 ||
        reservation.flightReference.trim().isEmpty ||
        reservation.name.trim().isEmpty) {
      throw ArgumentError('A customer, flight, and reservation name are required.');
    }
  }

  /// Removes the time portion so the stored value represents a travel day.
  DateTime travelDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
