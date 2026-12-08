import 'package:flutter/material.dart';
import 'package:flutter_easy_translate/flutter_easy_translate.dart';

import 'airplane.dart';
import 'airplane_database.dart';
import 'airplane_preferences.dart';

/// Displays and manages the list of airplanes.
class AirplaneListPage extends StatefulWidget {
  const AirplaneListPage({super.key});

  @override
  State<AirplaneListPage> createState() => _AirplaneListPageState();
}

class _AirplaneListPageState extends State<AirplaneListPage> {
  final AirplaneDatabase database = AirplaneDatabase();
  final AirplanePreferences preferences = AirplanePreferences();

  List<Airplane> airplanes = [];
  Airplane? selectedAirplane;

  bool loading = true;
  bool adding = false;
  int editorVersion = 0;

  @override
  void initState() {
    super.initState();
    loadAirplanes();
  }

  /// Retrieves all airplanes from persistent storage.
  Future<void> loadAirplanes() async {
    try {
      final records = await database.getAllAirplanes();

      if (!mounted) return;

      setState(() {
        airplanes = records;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => loading = false);
      showMessage(translate('airplanes.load_failed'));
    }
  }

  /// Displays a Snackbar notification.
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Saves a new or existing airplane.
  Future<bool> saveAirplane(Airplane airplane) async {
    try {
      final id = airplane.id;

      if (id == null) {
        await database.addAirplane(airplane);

        try {
          await preferences.saveLastAirplane(airplane);
        } catch (error) {
          debugPrint('Unable to save airplane preferences: $error');
        }
      } else {
        final count = await database.updateAirplane(id, airplane);

        if (count == 0) {
          if (mounted) {
            showMessage(translate('airplanes.not_found'));
          }

          return false;
        }
      }

      if (!mounted) return false;

      setState(() {
        selectedAirplane = null;
        adding = false;
      });

      await loadAirplanes();

      if (!mounted) return false;

      showMessage(
        id == null
            ? translate('airplanes.added')
            : translate('airplanes.updated'),
      );

      return true;
    } catch (error) {
      if (mounted) {
        showMessage(translate('airplanes.save_failed'));
      }

      return false;
    }
  }

  /// Confirms and deletes an airplane.
  Future<bool> deleteAirplane(
    Airplane airplane,
    BuildContext dialogContext,
  ) async {
    final id = airplane.id;

    if (id == null) return false;

    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (context) => AlertDialog(
        title: Text(translate('airplanes.delete_title')),
        content: Text(
          translate('airplanes.delete_prompt', args: {'name': airplane.type}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(translate('common.cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(translate('common.delete')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return false;

    try {
      final count = await database.deleteAirplane(id);

      if (!mounted) return false;

      if (count == 0) {
        showMessage(translate('airplanes.not_found'));
        return false;
      }

      setState(() {
        selectedAirplane = null;
        adding = false;
      });

      await loadAirplanes();

      if (!mounted) return false;

      showMessage(translate('airplanes.deleted'));

      return true;
    } catch (error) {
      if (mounted) {
        showMessage(translate('airplanes.delete_failed'));
      }

      return false;
    }
  }

  /// Offers to reuse the details of the last added airplane.
  Future<void> addNewAirplane(bool wide) async {
    final previous = await preferences.getLastAirplane();

    if (!mounted) return;

    if (previous == null) {
      openEditor(null, wide);
      return;
    }

    final copyPrevious = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(translate('airplanes.copy_title')),
        content: Text(
          '${translate('airplanes.copy_prompt')}\n\n'
          '${translate('airplanes.type_short')}: ${previous.type}\n'
          '${translate('airplanes.passengers')}: ${previous.passengerCapacity}\n'
          '${translate('airplanes.speed')}: ${previous.maxSpeed} km/h\n'
          '${translate('airplanes.range_short')}: ${previous.range} km',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(translate('airplanes.start_blank')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(translate('airplanes.copy_previous')),
          ),
        ],
      ),
    );

    if (!mounted || copyPrevious == null) return;

    openEditor(copyPrevious ? previous : null, wide);
  }

  /// Displays instructions for using the airplane management page.
  void showHelp(BuildContext helpContext) {
    showDialog<void>(
      context: helpContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(translate('airplanes.help_title')),
        content: SingleChildScrollView(
          child: Text(translate('airplanes.help_body')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(translate('common.close')),
          ),
        ],
      ),
    );
  }

  /// Opens the editor beside the list or on a separate page.
  void openEditor(Airplane? airplane, bool wide) {
    final isEditing = airplane?.id != null;

    if (wide) {
      setState(() {
        selectedAirplane = airplane;
        adding = !isEditing;
        editorVersion++;
      });
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (pageContext) => Scaffold(
            appBar: AppBar(
              actions: [
                IconButton(
                  tooltip: translate('common.help'),
                  icon: const Icon(Icons.help_outline),
                  onPressed: () => showHelp(pageContext),
                ),
              ],
              title: Text(
                isEditing
                    ? translate('airplanes.details')
                    : translate('airplanes.add'),
              ),
            ),
            body: AirplaneEditor(
              airplane: airplane,
              onSave: (record) async {
                final success = await saveAirplane(record);

                if (success && pageContext.mounted) {
                  Navigator.pop(pageContext);
                }
              },
              onDelete: airplane != null && airplane.id != null
                  ? () async {
                      final success = await deleteAirplane(
                        airplane,
                        pageContext,
                      );

                      if (success && pageContext.mounted) {
                        Navigator.pop(pageContext);
                      }
                    }
                  : null,
              onCancel: () => Navigator.pop(pageContext),
            ),
          ),
        ),
      );
    }
  }

  /// Builds the airplane list.
  Widget buildAirplaneList(bool wide) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (airplanes.isEmpty) {
      return Center(child: Text(translate('airplanes.empty')));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: airplanes.length,
      itemBuilder: (context, index) {
        final airplane = airplanes[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            selected: selectedAirplane?.id == airplane.id,
            leading: const Icon(Icons.airplanemode_active),
            title: Text(airplane.type),
            subtitle: Text(
              '${translate('airplanes.passengers')}: ${airplane.passengerCapacity}\n'
              '${translate('airplanes.speed')}: ${airplane.maxSpeed} km/h\n'
              '${translate('airplanes.range_short')}: ${airplane.range} km',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openEditor(airplane, wide),
          ),
        );
      },
    );
  }

  /// Builds the details panel for larger screens.
  Widget buildDetailsPanel() {
    if (selectedAirplane == null && !adding) {
      return Center(
        child: Text(translate('airplanes.select'), textAlign: TextAlign.center),
      );
    }

    final airplane = selectedAirplane;

    return AirplaneEditor(
      key: ValueKey(editorVersion),
      airplane: airplane,
      onSave: (record) async {
        await saveAirplane(record);
      },
      onDelete: airplane != null && airplane.id != null
          ? () async {
              await deleteAirplane(airplane, context);
            }
          : null,
      onCancel: () {
        setState(() {
          selectedAirplane = null;
          adding = false;
        });
      },
    );
  }

  @override
  void dispose() {
    database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: translate('common.help'),
                icon: const Icon(Icons.help_outline),
                onPressed: () => showHelp(context),
              ),
            ],
            title: Text(translate('home.airplanes')),
          ),
          body: wide
              ? Row(
                  children: [
                    Expanded(flex: 2, child: buildAirplaneList(true)),
                    const VerticalDivider(width: 1),
                    Expanded(flex: 3, child: buildDetailsPanel()),
                  ],
                )
              : buildAirplaneList(false),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => addNewAirplane(wide),
            icon: const Icon(Icons.add),
            label: Text(translate('airplanes.add')),
          ),
          floatingActionButtonLocation: wide
              ? FloatingActionButtonLocation.startFloat
              : FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }
}

/// Reusable form for creating and editing airplanes.
class AirplaneEditor extends StatefulWidget {
  final Airplane? airplane;
  final Future<void> Function(Airplane) onSave;
  final Future<void> Function()? onDelete;
  final VoidCallback onCancel;

  const AirplaneEditor({
    super.key,
    this.airplane,
    required this.onSave,
    this.onDelete,
    required this.onCancel,
  });

  @override
  State<AirplaneEditor> createState() => _AirplaneEditorState();
}

class _AirplaneEditorState extends State<AirplaneEditor> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController typeController;
  late final TextEditingController passengersController;
  late final TextEditingController speedController;
  late final TextEditingController rangeController;

  bool busy = false;

  @override
  void initState() {
    super.initState();

    final airplane = widget.airplane;

    typeController = TextEditingController(text: airplane?.type ?? '');

    passengersController = TextEditingController(
      text: airplane?.passengerCapacity.toString() ?? '',
    );

    speedController = TextEditingController(
      text: airplane?.maxSpeed.toString() ?? '',
    );

    rangeController = TextEditingController(
      text: airplane?.range.toString() ?? '',
    );
  }

  /// Validates a positive decimal number.
  String? validatePositiveNumber(String? value) {
    final number = double.tryParse(value ?? '');

    if (number == null || !number.isFinite || number <= 0) {
      return translate('airplanes.positive');
    }

    return null;
  }

  /// Validates and submits the form.
  Future<void> save() async {
    if (busy || !formKey.currentState!.validate()) return;

    setState(() => busy = true);

    try {
      await widget.onSave(
        Airplane(
          id: widget.airplane?.id,
          type: typeController.text.trim(),
          passengerCapacity: int.parse(passengersController.text),
          maxSpeed: double.parse(speedController.text),
          range: double.parse(rangeController.text),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  /// Requests deletion of the current airplane.
  Future<void> remove() async {
    if (busy || widget.onDelete == null) return;

    setState(() => busy = true);

    try {
      await widget.onDelete!();
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  void dispose() {
    typeController.dispose();
    passengersController.dispose();
    speedController.dispose();
    rangeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.airplane?.id != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editing
                  ? translate('airplanes.details')
                  : translate('airplanes.add'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 24),

            TextFormField(
              controller: typeController,
              decoration: InputDecoration(
                labelText: translate('airplanes.type'),
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return translate('airplanes.required');
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: passengersController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: translate('airplanes.capacity'),
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                final number = int.tryParse(value ?? '');

                if (number == null || number <= 0) {
                  return translate('airplanes.whole');
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: speedController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: translate('airplanes.max_speed'),
                border: const OutlineInputBorder(),
              ),
              validator: validatePositiveNumber,
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: rangeController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: translate('airplanes.range'),
                border: const OutlineInputBorder(),
              ),
              validator: validatePositiveNumber,
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: busy ? null : save,
              icon: const Icon(Icons.save),
              label: Text(
                editing ? translate('common.update') : translate('common.save'),
              ),
            ),

            if (editing) ...[
              const SizedBox(height: 12),

              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: busy ? null : remove,
                icon: const Icon(Icons.delete),
                label: Text(translate('common.delete')),
              ),
            ],

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: busy ? null : widget.onCancel,
              child: Text(translate('common.cancel')),
            ),

            if (busy) ...[
              const SizedBox(height: 16),

              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
