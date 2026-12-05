/// Stores a customer's booking for one flight on a selected day.
class Reservation {
  /// The database ID, or null before the reservation is inserted.
  final int? id;

  /// The ID of a customer in the existing customer database.
  final int customerId;

  /// Identifies the selected flight once the flight module is connected.
  ///
  /// This is our stored reference, not a field assumed on another model.
  final String flightReference;

  /// The name chosen by the user, such as My summer vacation.
  final String name;

  /// The calendar day of the flight.
  final DateTime reservationDate;

  /// Creates a reservation without copying customer or flight records.
  const Reservation({
    this.id,
    required this.customerId,
    required this.flightReference,
    required this.name,
    required this.reservationDate,
  });
}
