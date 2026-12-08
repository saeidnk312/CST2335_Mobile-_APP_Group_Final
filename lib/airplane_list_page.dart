import 'package:flutter/material.dart';

import 'airplane.dart';
import 'airplane_database.dart';

/// Displays the airplanes stored in the airline database.
class AirplaneListPage extends StatefulWidget {
  /// Creates the airplane list page.
  const AirplaneListPage({super.key});

  @override
  State<AirplaneListPage> createState() => _AirplaneListPageState();
}

/// Manages the airplane list and database operations.
class _AirplaneListPageState extends State<AirplaneListPage> {
  final AirplaneDatabase database = AirplaneDatabase();

  List<Airplane> airplanes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadAirplanes();
  }

  /// Loads all saved airplanes from the database.
  Future<void> loadAirplanes() async {
    try {
      final savedAirplanes = await database.getAllAirplanes();

      if (!mounted) return;

      setState(() {
        airplanes = savedAirplanes;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => loading = false);
      showMessage('Unable to load airplanes.');
    }
  }

  /// Displays a notification to the user.
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Opens a form for adding a new airplane.
  Future<void> addAirplane() async {
    final formKey = GlobalKey<FormState>();

    String type = '';
    int passengers = 0;
    double speed = 0;
    double range = 0;

    final airplane = await showDialog<Airplane>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Airplane'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Airplane Type',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter airplane type';
                      }
                      return null;
                    },
                    onSaved: (value) => type = value!.trim(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Number of Passengers',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final number = int.tryParse(value ?? '');
                      if (number == null || number <= 0) {
                        return 'Enter a positive whole number';
                      }
                      return null;
                    },
                    onSaved: (value) => passengers = int.parse(value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Maximum Speed (km/h)',
                      border: OutlineInputBorder(),
                    ),
                    validator: validatePositiveNumber,
                    onSaved: (value) => speed = double.parse(value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Range (km)',
                      border: OutlineInputBorder(),
                    ),
                    validator: validatePositiveNumber,
                    onSaved: (value) => range = double.parse(value!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                formKey.currentState!.save();

                Navigator.of(dialogContext).pop(
                  Airplane(
                    type: type,
                    passengerCapacity: passengers,
                    maxSpeed: speed,
                    range: range,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (airplane == null || !mounted) return;

    try {
      await database.addAirplane(airplane);

      if (!mounted) return;

      showMessage('Airplane added successfully.');
      await loadAirplanes();
    } catch (error) {
      if (!mounted) return;
      showMessage('Unable to save airplane.');
    }
  }

  /// Validates positive numeric values.
  String? validatePositiveNumber(String? value) {
    final number = double.tryParse(value ?? '');

    if (number == null || !number.isFinite || number <= 0) {
      return 'Enter a positive number';
    }

    return null;
  }

  @override
  void dispose() {
    database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Airplanes')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : airplanes.isEmpty
          ? const Center(child: Text('No airplanes added yet.'))
          : ListView.builder(
              itemCount: airplanes.length,
              itemBuilder: (context, index) {
                final airplane = airplanes[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.airplanemode_active),
                    title: Text(airplane.type),
                    subtitle: Text(
                      'Passengers: '
                      '${airplane.passengerCapacity}\n'
                      'Speed: ${airplane.maxSpeed} km/h\n'
                      'Range: ${airplane.range} km',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addAirplane,
        icon: const Icon(Icons.add),
        label: const Text('Add Airplane'),
      ),
    );
  }
}
