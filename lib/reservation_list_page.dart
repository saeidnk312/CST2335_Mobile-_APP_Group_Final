import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_translate/flutter_easy_translate.dart';

import 'customer.dart';
import 'customer_database.dart';
import 'reservation.dart';
import 'reservation_database.dart';
import 'reservation_flight_option.dart';

/// Formats a travel day without displaying a time.
String reservationDateText(DateTime date) {
  return date.toIso8601String().substring(0, 10);
}

/// Shows translated instructions for using the reservation screens.
Future<void> showReservationInstructions(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(translate('reservations.help_title')),
      content: SingleChildScrollView(
        child: Text(translate('reservations.help_body')),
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

/// Keeps the last created reservation's form values for later copying.
class ReservationPreferences {
  /// Separates reservation preferences from customer preferences.
  static const String storageKey = 'reservations.last_created.v1';

  /// Encrypts and decrypts stored reservation form values.
  final EncryptedSharedPreferences preferences = EncryptedSharedPreferences();

  /// Saves fields after a successful database insert, without the row ID.
  Future<void> saveReservation(Reservation reservation) async {
    final saved = await preferences.setString(
      storageKey,
      jsonEncode({
        'customerId': reservation.customerId,
        'flightReference': reservation.flightReference,
        'name': reservation.name,
        'reservationDate': reservationDateText(reservation.reservationDate),
      }),
    );
    if (!saved) throw StateError('Could not save reservation preferences.');
  }

  /// Loads form values without an ID so copying always creates a new row.
  Future<Reservation?> loadReservation() async {
    final saved = await preferences.getString(storageKey);
    if (saved.isEmpty) return null;

    final data = jsonDecode(saved);
    if (data is! Map<String, dynamic> ||
        data['customerId'] is! int ||
        (data['customerId'] as int) <= 0 ||
        data['flightReference'] is! String ||
        data['name'] is! String ||
        data['reservationDate'] is! String) {
      throw const FormatException('Invalid saved reservation.');
    }
    final name = (data['name'] as String).trim();
    final reference = (data['flightReference'] as String).trim();
    final dateText = data['reservationDate'] as String;
    final date = DateTime.tryParse(dateText);
    if (name.isEmpty ||
        reference.isEmpty ||
        date == null ||
        reservationDateText(date) != dateText ||
        date.year < 1900 ||
        date.year > 2100) {
      throw const FormatException('Invalid saved reservation fields.');
    }
    return Reservation(
      customerId: data['customerId'] as int,
      flightReference: reference,
      name: name,
      reservationDate: date,
    );
  }
}

/// Displays reservations and uses existing customers and supplied flights.
class ReservationListPage extends StatefulWidget {
  /// Contains real flights supplied by the flight module during integration.
  final List<ReservationFlightOption> flights;

  /// Creates the page; an empty flight list prevents new bookings.
  const ReservationListPage({super.key, this.flights = const []});

  @override
  State<ReservationListPage> createState() => _ReservationListPageState();
}

/// Loads reservation records and handles list selection and new forms.
class _ReservationListPageState extends State<ReservationListPage> {
  /// Provides reservation storage.
  final ReservationDatabase database = ReservationDatabase();

  /// Reads the same customer database used by the Customers section.
  final CustomerDatabase customerDatabase = CustomerDatabase();

  /// Loads values saved after the last new reservation.
  final ReservationPreferences preferences = ReservationPreferences();

  /// Contains reservations returned by the database.
  List<Reservation> reservations = [];

  /// Contains existing customers available for booking and display.
  List<Customer> customers = [];

  /// Identifies the reservation selected on a wide screen.
  Reservation? selectedReservation;

  /// Indicates that reservation and customer records are being loaded.
  bool loading = true;

  /// Prevents repeated taps while opening a new reservation form.
  bool openingForm = false;

  /// Contains a translation key if loading fails.
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  /// Reloads reservations and customer names from their existing databases.
  Future<void> loadReservations() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final savedReservations = await database.getAllReservations();
      final savedCustomers = await customerDatabase.getAllCustomers();
      if (!mounted) return;
      setState(() {
        reservations = savedReservations;
        customers = savedCustomers;
        selectedReservation = null;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        loading = false;
        loadError = 'reservations.load_failed';
      });
      showMessage('reservations.load_failed');
    }
  }

  /// Displays the translated result of an operation.
  void showMessage(String key) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(translate(key))),
    );
  }

  /// Returns the current customer name or a missing-customer message.
  String customerName(int id) {
    for (final customer in customers) {
      if (customer.id == id) return customer.fullName;
    }
    return translate('reservations.customer_unavailable');
  }

  /// Finds the flight information supplied for the saved flight reference.
  ReservationFlightOption? findFlight(String reference) {
    for (final flight in widget.flights) {
      if (flight.reference == reference) return flight;
    }
    return null;
  }

  /// Refreshes the list and reports a successful save or deletion.
  Future<void> handleChange(String messageKey) async {
    if (!mounted) return;
    showMessage(messageKey);
    await loadReservations();
  }

  /// Offers an empty form or values copied from the last new reservation.
  Future<void> startNewReservation() async {
    if (openingForm || loading || loadError != null) return;
    setState(() => openingForm = true);
    try {
      Reservation? previous;
      try {
        previous = await preferences.loadReservation();
      } catch (error) {
        if (!mounted) return;
        showMessage('reservations.copy_load_failed');
      }
      if (!mounted) return;

      Reservation? initialReservation;
      if (previous != null) {
        final copy = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(translate('reservations.add')),
            content: Text(translate('reservations.copy_prompt')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(translate('reservations.start_blank')),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(translate('reservations.copy_previous')),
              ),
            ],
          ),
        );
        if (!mounted || copy == null) return;
        if (copy) initialReservation = previous;
      }

      final message = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (pageContext) => Scaffold(
            appBar: AppBar(
              title: Text(translate('reservations.add')),
              actions: [
                IconButton(
                  tooltip: translate('common.help'),
                  onPressed: () => showReservationInstructions(pageContext),
                  icon: const Icon(Icons.help_outline),
                ),
              ],
            ),
            body: ReservationEditor(
              database: database,
              customerDatabase: customerDatabase,
              customers: customers,
              flights: widget.flights,
              initialReservation: initialReservation,
              onSaved: (key) => Navigator.of(pageContext).pop(key),
            ),
          ),
        ),
      );
      if (message != null && mounted) await handleChange(message);
    } finally {
      if (mounted) setState(() => openingForm = false);
    }
  }

  /// Opens a full-screen details page on a narrow screen.
  Future<void> openDetails(Reservation reservation) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (pageContext) => Scaffold(
          appBar: AppBar(
            title: Text(translate('reservations.details')),
            actions: [
              IconButton(
                tooltip: translate('common.help'),
                onPressed: () => showReservationInstructions(pageContext),
                icon: const Icon(Icons.help_outline),
              ),
            ],
          ),
          body: ReservationDetails(
            reservation: reservation,
            customerName: customerName(reservation.customerId),
            flight: findFlight(reservation.flightReference),
            database: database,
            onDeleted: (key) => Navigator.of(pageContext).pop(key),
          ),
        ),
      ),
    );
    if (message != null && mounted) await handleChange(message);
  }

  /// Builds list rows and handles the loading, empty, and error states.
  Widget buildReservationList(bool wideScreen) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(translate(loadError!)),
            TextButton(
              onPressed: loadReservations,
              child: Text(translate('reservations.retry')),
            ),
          ],
        ),
      );
    }
    if (reservations.isEmpty) {
      return Center(child: Text(translate('reservations.empty')));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: reservations.length,
      itemBuilder: (context, index) {
        final reservation = reservations[index];
        return ListTile(
          selected: selectedReservation?.id == reservation.id,
          leading: const Icon(Icons.book_online),
          title: Text(reservation.name),
          subtitle: Text(
            '${customerName(reservation.customerId)}\n'
            '${reservationDateText(reservation.reservationDate)}',
          ),
          isThreeLine: true,
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            if (wideScreen) {
              setState(() => selectedReservation = reservation);
            } else {
              openDetails(reservation);
            }
          },
        );
      },
    );
  }

  @override
  void dispose() {
    database.close();
    customerDatabase.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(translate('home.reservations')),
        actions: [
          IconButton(
            tooltip: translate('reservations.refresh'),
            onPressed: loading ? null : loadReservations,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: translate('common.help'),
            onPressed: () => showReservationInstructions(context),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wideScreen = constraints.maxWidth >= 700;
          final list = buildReservationList(wideScreen);
          if (!wideScreen || loading || loadError != null) return list;

          final selected = selectedReservation;
          return Row(
            children: [
              Expanded(flex: 2, child: list),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 3,
                child: selected == null
                    ? Center(child: Text(translate('reservations.select')))
                    : ReservationDetails(
                        key: ValueKey(selected.id),
                        reservation: selected,
                        customerName: customerName(selected.customerId),
                        flight: findFlight(selected.flightReference),
                        database: database,
                        onDeleted: handleChange,
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openingForm || loading || loadError != null
            ? null
            : startNewReservation,
        icon: const Icon(Icons.add),
        label: Text(translate('reservations.add')),
      ),
    );
  }
}

/// Creates a booking using existing customers and real flight options.
class ReservationEditor extends StatefulWidget {
  /// Provides reservation storage.
  final ReservationDatabase database;

  /// Rechecks the selected customer before saving.
  final CustomerDatabase customerDatabase;

  /// Contains customers loaded from the existing customer database.
  final List<Customer> customers;

  /// Contains flights supplied by the flight module.
  final List<ReservationFlightOption> flights;

  /// Supplies copied fields without making this an edit of an existing row.
  final Reservation? initialReservation;

  /// Reports a translation key after a successful insert.
  final ValueChanged<String> onSaved;

  /// Creates the new reservation form.
  const ReservationEditor({
    super.key,
    required this.database,
    required this.customerDatabase,
    required this.customers,
    required this.flights,
    required this.onSaved,
    this.initialReservation,
  });

  @override
  State<ReservationEditor> createState() => _ReservationEditorState();
}

/// Validates selections and stores a new reservation.
class _ReservationEditorState extends State<ReservationEditor> {
  /// Identifies the form used for validation.
  final formKey = GlobalKey<FormState>();

  /// Holds the reservation name typed by the user.
  final nameController = TextEditingController();

  /// Displays the selected travel date.
  final dateController = TextEditingController();

  /// Saves the last created reservation for future copying.
  final ReservationPreferences preferences = ReservationPreferences();

  /// Identifies the selected existing customer.
  int? selectedCustomerId;

  /// Identifies the selected flight supplied by the flight module.
  String? selectedFlightReference;

  /// Contains the selected calendar day.
  DateTime? selectedDate;

  /// Prevents repeated saves and navigation while a save is running.
  bool busy = false;

  /// Contains the translation key for a save error.
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    final previous = widget.initialReservation;
    if (previous == null) return;
    nameController.text = previous.name;
    selectedDate = previous.reservationDate;
    dateController.text = reservationDateText(previous.reservationDate);
    if (widget.customers.any((item) => item.id == previous.customerId)) {
      selectedCustomerId = previous.customerId;
    }
    if (widget.flights.any((item) => item.reference == previous.flightReference)) {
      selectedFlightReference = previous.flightReference;
    }
  }

  /// Opens a calendar using the language selected for the app.
  Future<void> chooseDate() async {
    if (busy) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      selectedDate = picked;
      dateController.text = reservationDateText(picked);
    });
  }

  /// Validates the form, saves the row, and then stores copy preferences.
  Future<void> saveReservation() async {
    if (busy || widget.flights.isEmpty || widget.customers.isEmpty) return;
    if (!formKey.currentState!.validate()) return;
    setState(() {
      busy = true;
      errorMessage = null;
    });

    final reservation = Reservation(
      customerId: selectedCustomerId!,
      flightReference: selectedFlightReference!,
      name: nameController.text.trim(),
      reservationDate: selectedDate!,
    );
    try {
      final currentCustomers = await widget.customerDatabase.getAllCustomers();
      if (!mounted) return;
      if (!currentCustomers.any((item) => item.id == reservation.customerId)) {
        setState(() {
          busy = false;
          errorMessage = 'reservations.customer_unavailable';
        });
        return;
      }
      await widget.database.addReservation(reservation);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'reservations.save_failed';
      });
      return;
    }

    String message = 'reservations.added';
    try {
      await preferences.saveReservation(reservation);
    } catch (error) {
      message = 'reservations.added_copy_failed';
    }
    if (mounted) widget.onSaved(message);
  }

  @override
  void dispose() {
    nameController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !busy,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    translate('reservations.new'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: nameController,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: translate('reservations.name'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? translate('reservations.required')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: selectedCustomerId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: translate('reservations.customer'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final customer in widget.customers)
                        if (customer.id != null)
                          DropdownMenuItem<int>(
                            value: customer.id!,
                            child: Text(customer.fullName),
                          ),
                    ],
                    onChanged: busy || widget.customers.isEmpty
                        ? null
                        : (value) => setState(() => selectedCustomerId = value),
                    validator: (value) => value == null
                        ? translate('reservations.required')
                        : null,
                  ),
                  if (widget.customers.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(translate('reservations.no_customers')),
                  ],
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedFlightReference,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: translate('reservations.flight'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final flight in widget.flights)
                        DropdownMenuItem<String>(
                          value: flight.reference,
                          child: Text(flight.label, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: busy || widget.flights.isEmpty
                        ? null
                        : (value) => setState(() => selectedFlightReference = value),
                    validator: (value) => value == null
                        ? translate('reservations.required')
                        : null,
                  ),
                  if (widget.flights.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(translate('reservations.no_flights')),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: dateController,
                    readOnly: true,
                    enabled: !busy,
                    onTap: chooseDate,
                    decoration: InputDecoration(
                      labelText: translate('reservations.date'),
                      hintText: translate('customers.date_hint'),
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_month),
                    ),
                    validator: (value) => selectedDate == null
                        ? translate('reservations.required')
                        : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: busy || widget.customers.isEmpty || widget.flights.isEmpty
                        ? null
                        : saveReservation,
                    child: Text(translate('common.save')),
                  ),
                  if (busy) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                  ],
                  if (errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      translate(errorMessage!),
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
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

/// Displays a reservation and requests confirmation before deleting it.
class ReservationDetails extends StatefulWidget {
  /// Contains the selected database record.
  final Reservation reservation;

  /// Contains the current name from the existing customer database.
  final String customerName;

  /// Contains the matching flight when it is supplied by the flight module.
  final ReservationFlightOption? flight;

  /// Provides access to reservation deletion.
  final ReservationDatabase database;

  /// Reports the translation key after successful deletion.
  final ValueChanged<String> onDeleted;

  /// Creates the details panel used on both narrow and wide screens.
  const ReservationDetails({
    super.key,
    required this.reservation,
    required this.customerName,
    required this.flight,
    required this.database,
    required this.onDeleted,
  });

  @override
  State<ReservationDetails> createState() => _ReservationDetailsState();
}

/// Performs reservation deletion and displays failures in the details panel.
class _ReservationDetailsState extends State<ReservationDetails> {
  /// Prevents repeated deletion and navigation during the database operation.
  bool busy = false;

  /// Contains the translation key for a deletion failure.
  String? errorMessage;

  /// Deletes the selected row only after the user confirms.
  Future<void> deleteReservation() async {
    if (busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(translate('reservations.delete_title')),
        content: Text(translate(
          'reservations.delete_prompt',
          args: {'name': widget.reservation.name},
        )),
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
      final count = await widget.database.deleteReservation(widget.reservation.id!);
      if (count != 1) throw StateError('Reservation was not found.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'reservations.delete_failed';
      });
      return;
    }
    if (mounted) widget.onDeleted('reservations.deleted');
  }

  /// Builds one aligned label and value in the details panel.
  Widget detailField(String labelKey, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(translate(labelKey), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final flight = widget.flight;
    return PopScope(
      canPop: !busy,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.reservation.name,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 24),
                detailField('reservations.customer', widget.customerName),
                detailField('reservations.date',
                    reservationDateText(widget.reservation.reservationDate)),
                if (flight == null)
                  detailField('reservations.flight',
                      translate('reservations.flight_unavailable'))
                else ...[
                  detailField('reservations.departure_city', flight.departureCity),
                  detailField('reservations.destination_city', flight.destinationCity),
                  detailField('reservations.departure_time', flight.departureTime),
                  detailField('reservations.arrival_time', flight.arrivalTime),
                ],
                OutlinedButton(
                  onPressed: busy ? null : deleteReservation,
                  child: Text(translate('common.delete')),
                ),
                if (busy) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                if (errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(translate(errorMessage!),
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
