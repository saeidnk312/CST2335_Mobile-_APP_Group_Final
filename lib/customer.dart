/// Stores the information for one airline customer.
class Customer {
  /// The unique database ID of this customer.
  final int? id;

  /// The customer's first name.
  final String firstName;

  /// The customer's last name.
  final String lastName;

  /// The customer's address.
  final String address;

  /// The customer's date of birth.
  final DateTime birthday;

  /// Creates a customer with the required information.
  const Customer({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.address,
    required this.birthday,
  });

  /// Returns the customer's full name.
  String get fullName => '$firstName $lastName';
}