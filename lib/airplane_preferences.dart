import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';

import 'airplane.dart';

/// Stores the last created airplane using encrypted preferences.
class AirplanePreferences {
  final EncryptedSharedPreferences _preferences = EncryptedSharedPreferences();

  static const String _key = 'airplanes.last_created.v1';

  /// Saves the details of the most recently added airplane.
  Future<void> saveLastAirplane(Airplane airplane) async {
    final data = jsonEncode({
      'type': airplane.type,
      'passengerCapacity': airplane.passengerCapacity,
      'maxSpeed': airplane.maxSpeed,
      'range': airplane.range,
    });

    await _preferences.setString(_key, data);
  }

  /// Retrieves the previously saved airplane details.
  Future<Airplane?> getLastAirplane() async {
    try {
      final saved = await _preferences.getString(_key);

      if (saved.isEmpty) return null;

      final data = jsonDecode(saved) as Map<String, dynamic>;

      return Airplane(
        type: data['type'] as String,
        passengerCapacity: data['passengerCapacity'] as int,
        maxSpeed: (data['maxSpeed'] as num).toDouble(),
        range: (data['range'] as num).toDouble(),
      );
    } catch (error) {
      return null;
    }
  }
}
