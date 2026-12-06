/// Supplies the flight information needed by the reservation screens.
///
/// The flight module will map its own records to this class during integration.
class ReservationFlightOption {
  /// A stable reference to the existing flight record.
  final String reference;

  /// The city where the flight starts.
  final String departureCity;

  /// The city where the flight ends.
  final String destinationCity;

  /// The departure time provided by the flight module.
  final String departureTime;

  /// The arrival time provided by the flight module.
  final String arrivalTime;

  /// Creates an option from an existing flight, without creating a flight.
  const ReservationFlightOption({
    required this.reference,
    required this.departureCity,
    required this.destinationCity,
    required this.departureTime,
    required this.arrivalTime,
  });

  /// Identifies the route and time when selecting a flight.
  String get label =>
      '$departureCity → $destinationCity ($departureTime – $arrivalTime)';
}
