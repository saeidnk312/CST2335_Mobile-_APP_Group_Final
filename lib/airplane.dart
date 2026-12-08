/// Stores the information for one airplane owned by the airline.
class Airplane {
  /// The unique database ID of the airplane.
  final int? id;

  /// The type or model of the airplane.
  final String type;

  /// The maximum number of passengers.
  final int passengerCapacity;

  /// The maximum speed of the airplane in kilometres per hour.
  final double maxSpeed;

  /// The maximum flight range in kilometres.
  final double range;

  /// Creates an airplane with the required information.
  const Airplane({
    this.id,
    required this.type,
    required this.passengerCapacity,
    required this.maxSpeed,
    required this.range,
  });
}
