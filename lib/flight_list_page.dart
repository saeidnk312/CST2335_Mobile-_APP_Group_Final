import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_translate/flutter_easy_translate.dart';

import 'flight.dart';
import 'flight_database.dart';

/// Matches a 24-hour time such as 09:15 or 17:05.
final RegExp timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// Stores the fields of the last successfully created flight.
class FlightPreferences {
  /// Stores all flight fields together without a database ID.
  static const String storageKey = 'flights.last_created.v1';

  /// Encrypts values before storing them in preferences.
  final EncryptedSharedPreferences preferences = EncryptedSharedPreferences();

  /// Saves the last created flight's fields for a future new form.
  Future<void> saveFlight(Flight flight) async {
    final saved = await preferences.setString(
      storageKey,
      jsonEncode({
        'flightNumber': flight.flightNumber,
        'departureCity': flight.departureCity,
        'destinationCity': flight.destinationCity,
        'departureTime': flight.departureTime,
        'arrivalTime': flight.arrivalTime,
      }),
    );
    if (!saved) {
      throw StateError('Could not save flight preferences.');
    }
  }

  /// Loads copied fields without an ID so they cannot update an old row.
  ///
  /// Returns null when no flight has been created yet.
  Future<Flight?> loadFlight() async {
    final saved = await preferences.getString(storageKey);
    if (saved.isEmpty) return null;

    final data = jsonDecode(saved);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved flight.');
    }
    for (final field in [
      'flightNumber',
      'departureCity',
      'destinationCity',
      'departureTime',
      'arrivalTime',
    ]) {
      if (data[field] is! String || (data[field] as String).trim().isEmpty) {
        throw const FormatException('Invalid saved flight fields.');
      }
    }
    return Flight(
      flightNumber: data['flightNumber'] as String,
      departureCity: data['departureCity'] as String,
      destinationCity: data['destinationCity'] as String,
      departureTime: data['departureTime'] as String,
      arrivalTime: data['arrivalTime'] as String,
    );
  }
}

/// Shows translated instructions for the flight list and flight forms.
Future<void> showFlightInstructions(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(translate('flights.help_title')),
      content: SingleChildScrollView(
        child: Text(translate('flights.help_body')),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(translate('common.close')),
        ),
      ],
    ),
  );
}

/// Displays flights with a layout that adapts to the screen width.
///
/// On narrow screens, selecting a flight opens its details on a new page.
/// On wide screens, the details appear beside the list.
class FlightListPage extends StatefulWidget {
  /// Creates the flight list page.
  const FlightListPage({super.key});

  @override
  State<FlightListPage> createState() => _FlightListPageState();
}

/// Loads flights and manages the selected flight.
class _FlightListPageState extends State<FlightListPage> {
  /// Provides access to saved flights.
  final FlightDatabase database = FlightDatabase();

  /// Reads the last created flight's saved form values.
  final FlightPreferences flightPreferences = FlightPreferences();

  /// Contains the flights displayed in the list.
  List<Flight> flights = [];

  /// The flight displayed in the wide-screen details panel.
  Flight? selectedFlight;

  /// Indicates whether the initial list is loading.
  bool loading = true;

  /// Prevents repeated taps while preparing a new form.
  bool openingFlightForm = false;

  @override
  void initState() {
    super.initState();
    loadFlights();
  }

  /// Loads flight records from the database.
  Future<void> loadFlights() async {
    try {
      final savedFlights = await database.getAllFlights();
      if (!mounted) return;
      setState(() {
        flights = savedFlights;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage('flights.load_failed');
    }
  }

  /// Translates a message key and displays it in a Snackbar.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(translate(message))),
    );
  }

  /// Clears the selection, shows a message, and reloads the list.
  Future<void> handleChange(String message) async {
    if (!mounted) return;
    setState(() => selectedFlight = null);
    showMessage(message);
    await loadFlights();
  }

  /// Offers a blank form or fields copied from the last created flight.
  Future<void> startNewFlight() async {
    if (openingFlightForm) return;
    setState(() => openingFlightForm = true);

    try {
      Flight? previousFlight;
      try {
        previousFlight = await flightPreferences.loadFlight();
      } catch (error) {
        if (!mounted) return;
        showMessage('flights.copy_load_failed');
      }
      if (!mounted) return;

      Flight? initialFlight;
      if (previousFlight != null) {
        final copyPrevious = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(translate('flights.add')),
            content: Text(translate('flights.copy_prompt')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(translate('flights.start_blank')),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(translate('flights.copy_previous')),
              ),
            ],
          ),
        );
        if (!mounted || copyPrevious == null) return;
        if (copyPrevious) initialFlight = previousFlight;
      }

      await openFlightPage(initialFlight: initialFlight);
    } finally {
      if (mounted) setState(() => openingFlightForm = false);
    }
  }

  /// Opens a full-screen form for adding or editing a flight.
  ///
  /// [flight] is the saved flight to edit, or null to add a new one.
  /// [initialFlight] pre-fills a new form with copied values.
  Future<void> openFlightPage({Flight? flight, Flight? initialFlight}) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (pageContext) => Scaffold(
          appBar: AppBar(
            title: Text(
              flight == null
                  ? translate('flights.add')
                  : translate('flights.details'),
            ),
            actions: [
              IconButton(
                tooltip: translate('common.help'),
                onPressed: () => showFlightInstructions(pageContext),
                icon: const Icon(Icons.help_outline),
              ),
            ],
          ),
          body: FlightEditor(
            database: database,
            flight: flight,
            initialFlight: initialFlight,
            onSaved: (message) => Navigator.of(pageContext).pop(message),
          ),
        ),
      ),
    );

    if (message == null || !mounted) return;
    await handleChange(message);
  }

  /// Builds the flight list for the current screen size.
  Widget buildFlightList(bool wideScreen) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (flights.isEmpty) {
      return Center(child: Text(translate('flights.empty')));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: flights.length,
      itemBuilder: (context, index) {
        final flight = flights[index];
        return ListTile(
          selected: selectedFlight?.id == flight.id,
          leading: const Icon(Icons.flight_takeoff),
          title: Text('${flight.flightNumber}  ${flight.route}'),
          subtitle: Text('${flight.departureTime} – ${flight.arrivalTime}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            if (wideScreen) {
              setState(() => selectedFlight = flight);
            } else {
              openFlightPage(flight: flight);
            }
          },
        );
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
    return Scaffold(
      appBar: AppBar(
        title: Text(translate('home.flights')),
        actions: [
          IconButton(
            tooltip: translate('common.help'),
            onPressed: () => showFlightInstructions(context),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wideScreen = constraints.maxWidth >= 700;
          final list = buildFlightList(wideScreen);
          if (!wideScreen) return list;

          return Row(
            children: [
              Expanded(flex: 2, child: list),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 3,
                child: selectedFlight == null
                    ? Center(child: Text(translate('flights.select')))
                    : FlightEditor(
                  key: ValueKey(selectedFlight!.id),
                  database: database,
                  flight: selectedFlight,
                  onSaved: handleChange,
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openingFlightForm ? null : startNewFlight,
        icon: const Icon(Icons.add),
        label: Text(translate('flights.add')),
      ),
    );
  }
}

/// Provides the same flight form on narrow and wide screens.
///
/// Shows a Save button for a new flight, and Update and Delete buttons
/// for an existing flight.
class FlightEditor extends StatefulWidget {
  /// Provides access to flight database operations.
  final FlightDatabase database;

  /// The flight being edited, or null for a new flight.
  final Flight? flight;

  /// Supplies copied fields for a new flight without enabling update mode.
  final Flight? initialFlight;

  /// Reports the translation key for a successful save or deletion.
  final ValueChanged<String> onSaved;

  /// Creates a flight editor.
  const FlightEditor({
    super.key,
    required this.database,
    required this.onSaved,
    this.flight,
    this.initialFlight,
  });

  @override
  State<FlightEditor> createState() => _FlightEditorState();
}

/// Validates flight information and performs database operations.
class _FlightEditorState extends State<FlightEditor> {
  /// Stores the fields after a successful new flight insert.
  final FlightPreferences flightPreferences = FlightPreferences();

  /// Identifies the form used for validation.
  final formKey = GlobalKey<FormState>();

  /// Holds the flight number.
  final flightNumberController = TextEditingController();

  /// Holds the departure city.
  final departureCityController = TextEditingController();

  /// Holds the destination city.
  final destinationCityController = TextEditingController();

  /// Holds the departure time in HH:MM format.
  final departureTimeController = TextEditingController();

  /// Holds the arrival time in HH:MM format.
  final arrivalTimeController = TextEditingController();

  /// Prevents repeated actions during a database operation.
  bool busy = false;

  /// Contains the translation key for an operation error.
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    final flight = widget.flight ?? widget.initialFlight;
    if (flight != null) {
      flightNumberController.text = flight.flightNumber;
      departureCityController.text = flight.departureCity;
      destinationCityController.text = flight.destinationCity;
      departureTimeController.text = flight.departureTime;
      arrivalTimeController.text = flight.arrivalTime;
    }
  }

  /// Requires a non-empty value.
  String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return translate('flights.required');
    }
    return null;
  }

  /// Requires a destination that differs from the departure city.
  String? validateDestination(String? value) {
    final required = validateRequired(value);
    if (required != null) return required;
    if (value!.trim().toLowerCase() ==
        departureCityController.text.trim().toLowerCase()) {
      return translate('flights.same_city');
    }
    return null;
  }

  /// Requires a 24-hour time such as 14:30.
  String? validateTime(String? value) {
    final required = validateRequired(value);
    if (required != null) return required;
    if (!timePattern.hasMatch(value!.trim())) {
      return translate('flights.time_format_error');
    }
    return null;
  }

  /// Lets the user pick a time and writes it into [controller] as HH:MM.
  Future<void> pickTime(TextEditingController controller) async {
    final parts = controller.text.split(':');
    final initial = timePattern.hasMatch(controller.text)
        ? TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]))
        : TimeOfDay.now();

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;

    final hour = picked.hour.toString().padLeft(2, '0');
    final minute = picked.minute.toString().padLeft(2, '0');
    setState(() => controller.text = '$hour:$minute');
  }

  /// Adds a new flight or updates the selected flight.
  Future<void> saveFlight() async {
    if (busy || !formKey.currentState!.validate()) return;

    setState(() {
      busy = true;
      errorMessage = null;
    });

    final flight = Flight(
      id: widget.flight?.id,
      flightNumber: flightNumberController.text.trim(),
      departureCity: departureCityController.text.trim(),
      destinationCity: destinationCityController.text.trim(),
      departureTime: departureTimeController.text.trim(),
      arrivalTime: arrivalTimeController.text.trim(),
    );

    // Finish the database operation before saving optional form preferences.
    try {
      if (widget.flight == null) {
        await widget.database.addFlight(flight);
      } else {
        final count =
        await widget.database.updateFlight(widget.flight!.id!, flight);
        if (count != 1) throw StateError('Flight was not found.');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'flights.save_failed';
      });
      return;
    }

    String message = 'flights.updated';
    if (widget.flight == null) {
      message = 'flights.added';
      try {
        await flightPreferences.saveFlight(flight);
      } catch (error) {
        message = 'flights.added_copy_failed';
      }
    }

    if (!mounted) return;
    widget.onSaved(message);
  }

  /// Asks for confirmation in an AlertDialog, then deletes the flight.
  Future<void> deleteFlight() async {
    final flight = widget.flight;
    if (busy || flight == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(translate('flights.delete_title')),
        content: Text(
          translate(
            'flights.delete_prompt',
            args: {'name': '${flight.flightNumber} ${flight.route}'},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(translate('common.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(translate('common.delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      busy = true;
      errorMessage = null;
    });

    try {
      final count = await widget.database.deleteFlight(flight.id!);
      if (count != 1) throw StateError('Flight was not found.');
      if (!mounted) return;
      widget.onSaved('flights.deleted');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'flights.delete_failed';
      });
    }
  }

  @override
  void dispose() {
    flightNumberController.dispose();
    departureCityController.dispose();
    destinationCityController.dispose();
    departureTimeController.dispose();
    arrivalTimeController.dispose();
    super.dispose();
  }

  /// Builds one outlined text field with a translated label.
  Widget buildField(
      TextEditingController controller,
      String labelKey,
      FormFieldValidator<String> validator, {
        String? hintKey,
        VoidCallback? onPickTime,
      }) {
    return TextFormField(
      controller: controller,
      enabled: !busy,
      decoration: InputDecoration(
        labelText: translate(labelKey),
        hintText: hintKey == null ? null : translate(hintKey),
        border: const OutlineInputBorder(),
        suffixIcon: onPickTime == null
            ? null
            : IconButton(
          tooltip: translate('flights.pick_time'),
          icon: const Icon(Icons.schedule),
          onPressed: busy ? null : onPickTime,
        ),
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.flight == null;

    return PopScope(
      canPop: !busy,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isNew
                        ? translate('flights.new')
                        : '${widget.flight!.flightNumber}  ${widget.flight!.route}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  buildField(
                    flightNumberController,
                    'flights.flight_number',
                    validateRequired,
                    hintKey: 'flights.flight_number_hint',
                  ),
                  const SizedBox(height: 16),
                  buildField(
                    departureCityController,
                    'flights.departure_city',
                    validateRequired,
                  ),
                  const SizedBox(height: 16),
                  buildField(
                    destinationCityController,
                    'flights.destination_city',
                    validateDestination,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: buildField(
                          departureTimeController,
                          'flights.departure_time',
                          validateTime,
                          hintKey: 'flights.time_hint',
                          onPickTime: () => pickTime(departureTimeController),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: buildField(
                          arrivalTimeController,
                          'flights.arrival_time',
                          validateTime,
                          hintKey: 'flights.time_hint',
                          onPickTime: () => pickTime(arrivalTimeController),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton(
                        onPressed: busy ? null : saveFlight,
                        child: Text(
                          isNew
                              ? translate('common.save')
                              : translate('common.update'),
                        ),
                      ),
                      if (!isNew)
                        OutlinedButton(
                          onPressed: busy ? null : deleteFlight,
                          child: Text(translate('common.delete')),
                        ),
                    ],
                  ),
                  if (busy) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                  ],
                  if (errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      translate(errorMessage!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}