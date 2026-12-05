import 'dart:io';

import 'package:airline_app/reservation.dart';
import 'package:airline_app/reservation_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks reservation storage using a temporary SQLite file.
void main() {
  test('Reservations persist, update, and delete across database reopen', () async {
    final directory = await Directory.systemTemp.createTemp(
      'airline_reservation_test_',
    );
    final file = File('${directory.path}/reservations.sqlite');
    var database = ReservationDatabase.forTesting(NativeDatabase(file));

    try {
      expect(await database.getAllReservations(), isEmpty);

      final id = await database.addReservation(
        Reservation(
          customerId: 1,
          flightReference: 'test-flight-1',
          name: 'My summer vacation',
          reservationDate: DateTime(2027, 7, 10),
        ),
      );
      expect(id, greaterThan(0));

      // A new connection must be able to read the previously saved record.
      await database.close();
      database = ReservationDatabase.forTesting(NativeDatabase(file));

      final saved = (await database.getAllReservations()).single;
      expect(saved.id, id);
      expect(saved.customerId, 1);
      expect(saved.flightReference, 'test-flight-1');
      expect(saved.name, 'My summer vacation');
      expect(saved.reservationDate, DateTime(2027, 7, 10));

      final updatedCount = await database.updateReservation(
        id,
        Reservation(
          id: id,
          customerId: 2,
          flightReference: 'test-flight-2',
          name: 'Family trip',
          reservationDate: DateTime(2027, 8, 12),
        ),
      );
      expect(updatedCount, 1);

      await database.close();
      database = ReservationDatabase.forTesting(NativeDatabase(file));

      final updated = (await database.getAllReservations()).single;
      expect(updated.id, id);
      expect(updated.customerId, 2);
      expect(updated.flightReference, 'test-flight-2');
      expect(updated.name, 'Family trip');
      expect(updated.reservationDate, DateTime(2027, 8, 12));

      expect(await database.deleteReservation(id), 1);

      await database.close();
      database = ReservationDatabase.forTesting(NativeDatabase(file));
      expect(await database.getAllReservations(), isEmpty);
    } finally {
      try {
        await database.close();
      } finally {
        await directory.delete(recursive: true);
      }
    }
  });
}
