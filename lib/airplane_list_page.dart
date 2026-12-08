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

  /// Displays a Snackbar notification.
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Opens a form to add or update an airplane.
  Future<void> showAirplaneForm({Airplane? existing}) async {
    final formKey = GlobalKey<FormState>();
    final isEditing = existing != null;

    String type = existing?.type ?? '';
    int passengers = existing?.passengerCapacity ?? 0;
    double speed = existing?.maxSpeed ?? 0;
    double range = existing?.range ?? 0;

    final airplane = await showDialog<Airplane>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEditing ? 'Update Airplane' : 'Add Airplane'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: existing?.type ?? '',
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
                    initialValue: existing?.passengerCapacity.toString() ?? '',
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
                    initialValue: existing?.maxSpeed.toString() ?? '',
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
                    initialValue: existing?.range.toString() ?? '',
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
                    id: existing?.id,
                    type: type,
                    passengerCapacity: passengers,
                    maxSpeed: speed,
                    range: range,
                  ),
                );
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        );
      },
    );

    if (airplane == null || !mounted) return;

    try {
      if (existing != null) {
        final id = existing.id;

        if (id == null) {
          showMessage('Invalid airplane ID.');
          return;
        }

        final updated = await database.updateAirplane(id, airplane);

        if (!mounted) return;

        showMessage(
          updated > 0
              ? 'Airplane updated successfully.'
              : 'Airplane not found.',
        );
      } else {
        await database.addAirplane(airplane);

        if (!mounted) return;

        showMessage('Airplane added successfully.');
      }

      await loadAirplanes();
    } catch (error) {
      if (!mounted) return;

      showMessage('Unable to save airplane.');
    }
  }

  /// Confirms and deletes the selected airplane.
  Future<void> deleteAirplane(Airplane airplane) async {
    final id = airplane.id;

    if (id == null) {
      showMessage('Invalid airplane ID.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Airplane'),
          content: Text('Are you sure you want to delete ${airplane.type}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      final deleted = await database.deleteAirplane(id);

      if (!mounted) return;

      showMessage(
        deleted > 0 ? 'Airplane deleted successfully.' : 'Airplane not found.',
      );

      await loadAirplanes();
    } catch (error) {
      if (!mounted) return;

      showMessage('Unable to delete airplane.');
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
              padding: const EdgeInsets.only(bottom: 90),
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
                    onTap: () => showAirplaneForm(existing: airplane),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit airplane',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => showAirplaneForm(existing: airplane),
                        ),
                        IconButton(
                          tooltip: 'Delete airplane',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteAirplane(airplane),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAirplaneForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Airplane'),
      ),
    );
  }
}
