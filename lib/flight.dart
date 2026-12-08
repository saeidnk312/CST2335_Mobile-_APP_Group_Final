/// Stores the information for one flight offered by the airline.
///
/// A flight connects two cities at a fixed departure and arrival time,
/// and is assumed to run every day.
class Flight {
  /// The database ID, or null before the flight is saved.
  final int? id;

  /// The flight number, such as AC 456.
  final String flightNumber;

  /// The city where the flight departs from.
  final String departureCity;

  /// The city where the flight arrives.
  final String destinationCity;

  /// The departure time, stored as text such as 14:30.
  final String departureTime;

  /// The arrival time, stored as text such as 17:05.
  final String arrivalTime;

  /// Creates a flight with the required information.
  const Flight({
    this.id,
    required this.flightNumber,
    required this.departureCity,
    required this.destinationCity,
    required this.departureTime,
    required this.arrivalTime,
  });

  /// Returns the route, such as Toronto → Vancouver.
  String get route => '$departureCity → $destinationCity';

  /// Returns a copy of this flight with the given values replaced.
  ///
  /// Used when the user edits a flight or copies the previous one.
  Flight copyWith({
    int? id,
    String? flightNumber,
    String? departureCity,
    String? destinationCity,
    String? departureTime,
    String? arrivalTime,
  }) {
    return Flight(
      id: id ?? this.id,
      flightNumber: flightNumber ?? this.flightNumber,
      departureCity: departureCity ?? this.departureCity,
      destinationCity: destinationCity ?? this.destinationCity,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
    );
  }
}