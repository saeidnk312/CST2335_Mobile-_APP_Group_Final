import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'customer.dart';

part 'customer_database.g.dart';

/// Defines the customer records stored in the database.
@UseRowClass(Customer)
class Customers extends Table {
  /// The unique ID assigned to each customer.
  IntColumn get id => integer().autoIncrement()();

  /// The customer's first name.
  TextColumn get firstName => text()();

  /// The customer's last name.
  TextColumn get lastName => text()();

  /// The customer's address.
  TextColumn get address => text()();

  /// The customer's date of birth.
  DateTimeColumn get birthday => dateTime()();
}

/// Stores customers and provides methods to manage them.
@DriftDatabase(tables: [Customers])
class CustomerDatabase extends _$CustomerDatabase {
  /// Opens the persistent customer database.
  CustomerDatabase()
      : super(driftDatabase(name: 'airline_customers'));

  /// The current version of the database structure.
  @override
  int get schemaVersion => 1;

  /// Returns all customers ordered by last name and first name.
  Future<List<Customer>> getAllCustomers() {
    return (select(customers)
      ..orderBy([
            (table) => OrderingTerm.asc(table.lastName),
            (table) => OrderingTerm.asc(table.firstName),
      ]))
        .get();
  }

  /// Adds a customer and returns the new database ID.
  Future<int> addCustomer(Customer customer) {
    return into(customers).insert(
      CustomersCompanion.insert(
        firstName: customer.firstName,
        lastName: customer.lastName,
        address: customer.address,
        birthday: customer.birthday,
      ),
    );
  }

  /// Updates the customer with the given ID.
  Future<int> updateCustomer(int id, Customer customer) {
    return (update(customers)..where((table) => table.id.equals(id)))
        .write(
      CustomersCompanion(
        firstName: Value(customer.firstName),
        lastName: Value(customer.lastName),
        address: Value(customer.address),
        birthday: Value(customer.birthday),
      ),
    );
  }

  /// Deletes the customer with the given ID.
  Future<int> deleteCustomer(int id) {
    return (delete(customers)..where((table) => table.id.equals(id)))
        .go();
  }
}
