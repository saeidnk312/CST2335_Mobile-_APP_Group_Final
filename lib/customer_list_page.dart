import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';

import 'customer.dart';
import 'customer_database.dart';

/// Stores the fields of the last successfully created customer.
class CustomerPreferences {
  /// Stores all customer fields together without a database ID.
  static const String storageKey = 'customers.last_created.v1';

  /// Encrypts values before storing them in preferences.
  final EncryptedSharedPreferences preferences = EncryptedSharedPreferences();

  /// Saves the last created customer's fields for a future new form.
  Future<void> saveCustomer(Customer customer) async {
    final saved = await preferences.setString(
      storageKey,
      jsonEncode({
        'firstName': customer.firstName,
        'lastName': customer.lastName,
        'address': customer.address,
        'birthday': customer.birthday.toIso8601String().substring(0, 10),
      }),
    );
    if (!saved) {
      throw StateError('Could not save customer preferences.');
    }
  }

  /// Loads copied fields without an ID so they cannot update an old row.
  Future<Customer?> loadCustomer() async {
    final saved = await preferences.getString(storageKey);
    if (saved.isEmpty) return null;

    final data = jsonDecode(saved);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved customer.');
    }
    for (final field in ['firstName', 'lastName', 'address', 'birthday']) {
      if (data[field] is! String || (data[field] as String).trim().isEmpty) {
        throw const FormatException('Invalid saved customer fields.');
      }
    }
    final birthdayText = data['birthday'] as String;
    final birthday = DateTime.tryParse(birthdayText);
    if (birthday == null ||
        birthday.toIso8601String().substring(0, 10) != birthdayText ||
        birthday.isAfter(DateTime.now())) {
      throw const FormatException('Invalid saved birthday.');
    }
    return Customer(
      firstName: data['firstName'] as String,
      lastName: data['lastName'] as String,
      address: data['address'] as String,
      birthday: birthday,
    );
  }
}

/// Shows instructions for the customer list and customer forms.
Future<void> showCustomerInstructions(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Customer instructions'),
      content: const SingleChildScrollView(
        child: Text(
          'Add customer: Open a form to create a new customer. '
              'After creating a customer, you can choose Start blank or '
              'Copy previous when adding the next customer.\n\n'
              'Copy previous: Fill a new form with the last created customer '
              'details. Saving creates a separate customer.\n\n'
              'Required fields: Enter a first name, last name, address, and '
              'birthday. Use YYYY-MM-DD for the birthday. Future dates '
              'are not allowed.\n\n'
              'View and edit: Select a customer from the list. Details appear '
              'beside the list on wide screens and on a separate page on '
              'narrow screens. Change the fields and press Update.\n\n'
              'Delete: Select a customer, press Delete, and confirm.\n\n'
              'Customers remain saved after closing the app. The last created '
              'customer details are also saved in encrypted preferences '
              'for copying after reopening the app.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

/// Displays customers with a layout that adapts to the screen width.
class CustomerListPage extends StatefulWidget {
  /// Creates the customer list page.
  const CustomerListPage({super.key});

  @override
  State<CustomerListPage> createState() => _CustomerListPageState();
}

/// Loads customers and manages the selected customer.
class _CustomerListPageState extends State<CustomerListPage> {
  /// Provides access to saved customers.
  final CustomerDatabase database = CustomerDatabase();

  /// Reads the last created customer's saved form values.
  final CustomerPreferences customerPreferences = CustomerPreferences();

  /// Prevents repeated taps while preparing a new form.
  bool openingCustomerForm = false;

  /// Contains the customers displayed in the list.
  List<Customer> customers = [];

  /// The customer displayed in the wide-screen details panel.
  Customer? selectedCustomer;

  /// Indicates whether the initial list is loading.
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  /// Loads customer records from the database.
  Future<void> loadCustomers() async {
    try {
      final savedCustomers = await database.getAllCustomers();
      if (!mounted) return;

      setState(() {
        customers = savedCustomers;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage('Could not load customers.');
    }
  }

  /// Displays a notification.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Refreshes the list after a successful change.
  Future<void> handleChange(String message) async {
    if (!mounted) return;

    setState(() => selectedCustomer = null);
    showMessage(message);
    await loadCustomers();
  }

  /// Offers an empty form or fields copied from the last created customer.
  Future<void> startNewCustomer() async {
    if (openingCustomerForm) return;
    setState(() => openingCustomerForm = true);

    try {
      Customer? previousCustomer;
      try {
        previousCustomer = await customerPreferences.loadCustomer();
      } catch (error) {
        if (!mounted) return;
        showMessage('Could not load previous details. Opening a blank form.');
      }
      if (!mounted) return;

      Customer? initialCustomer;
      if (previousCustomer != null) {
        final copyPrevious = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Add customer'),
            content: const Text(
              'Copy the last created customer details or start with a blank form?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Start blank'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Copy previous'),
              ),
            ],
          ),
        );
        if (!mounted || copyPrevious == null) return;
        if (copyPrevious) initialCustomer = previousCustomer;
      }

      await openCustomerPage(initialCustomer: initialCustomer);
    } finally {
      if (mounted) setState(() => openingCustomerForm = false);
    }
  }

  /// Opens a full-screen form for adding or editing a customer.
  Future<void> openCustomerPage({
    Customer? customer,
    Customer? initialCustomer,
  }) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (pageContext) => Scaffold(
          appBar: AppBar(
            title: Text(
              customer == null ? 'Add customer' : 'Customer details',
            ),
            actions: [
              IconButton(
                tooltip: 'Help',
                onPressed: () => showCustomerInstructions(pageContext),
                icon: const Icon(Icons.help_outline),
              ),
            ],
          ),
          body: CustomerEditor(
            database: database,
            customer: customer,
            initialCustomer: initialCustomer,
            onSaved: (message) {
              Navigator.of(pageContext).pop(message);
            },
          ),
        ),
      ),
    );

    if (message == null || !mounted) return;
    await handleChange(message);
  }

  /// Builds the customer list for the current screen size.
  Widget buildCustomerList(bool wideScreen) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (customers.isEmpty) {
      return const Center(child: Text('No customers yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final customer = customers[index];

        return ListTile(
          selected: selectedCustomer?.id == customer.id,
          leading: const Icon(Icons.person),
          title: Text(customer.fullName),
          subtitle: Text(customer.address),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            if (wideScreen) {
              setState(() => selectedCustomer = customer);
            } else {
              openCustomerPage(customer: customer);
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
        title: const Text('Customers'),
        actions: [
          IconButton(
            tooltip: 'Help',
            onPressed: () => showCustomerInstructions(context),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wideScreen = constraints.maxWidth >= 700;
          final list = buildCustomerList(wideScreen);

          if (!wideScreen) {
            return list;
          }

          return Row(
            children: [
              Expanded(
                flex: 2,
                child: list,
              ),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 3,
                child: selectedCustomer == null
                    ? const Center(
                  child: Text('Select a customer to view details.'),
                )
                    : CustomerEditor(
                  key: ValueKey(selectedCustomer!.id),
                  database: database,
                  customer: selectedCustomer,
                  onSaved: handleChange,
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openingCustomerForm ? null : startNewCustomer,
        icon: const Icon(Icons.add),
        label: const Text('Add customer'),
      ),
    );
  }
}

/// Provides the same customer form on narrow and wide screens.
class CustomerEditor extends StatefulWidget {
  /// Provides access to customer database operations.
  final CustomerDatabase database;

  /// The customer being edited, or null for a new customer.
  final Customer? customer;

  /// Supplies copied fields for a new customer without enabling update mode.
  final Customer? initialCustomer;

  /// Reports a successful save or deletion.
  final ValueChanged<String> onSaved;

  /// Creates a customer editor.
  const CustomerEditor({
    super.key,
    required this.database,
    required this.onSaved,
    this.customer,
    this.initialCustomer,
  });

  @override
  State<CustomerEditor> createState() => _CustomerEditorState();
}

/// Validates customer information and performs database operations.
class _CustomerEditorState extends State<CustomerEditor> {
  /// Stores the fields after a successful new customer insert.
  final CustomerPreferences customerPreferences = CustomerPreferences();

  /// Identifies the form used for validation.
  final formKey = GlobalKey<FormState>();

  /// Holds the customer's first name.
  final firstNameController = TextEditingController();

  /// Holds the customer's last name.
  final lastNameController = TextEditingController();

  /// Holds the customer's address.
  final addressController = TextEditingController();

  /// Holds the birthday in YYYY-MM-DD format.
  final birthdayController = TextEditingController();

  /// Prevents repeated actions during a database operation.
  bool busy = false;

  /// Contains an error message when an operation fails.
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    final customer = widget.customer ?? widget.initialCustomer;
    if (customer != null) {
      firstNameController.text = customer.firstName;
      lastNameController.text = customer.lastName;
      addressController.text = customer.address;
      birthdayController.text =
          customer.birthday.toIso8601String().substring(0, 10);
    }
  }

  /// Requires a non-empty value.
  String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }
    return null;
  }

  /// Checks the birthday format, calendar date, and future dates.
  String? validateBirthday(String? value) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) {
      return 'Use YYYY-MM-DD.';
    }

    final date = DateTime.tryParse(text);
    if (date == null ||
        date.toIso8601String().substring(0, 10) != text) {
      return 'Enter a valid date.';
    }

    if (date.isAfter(DateTime.now())) {
      return 'Birthday cannot be in the future.';
    }
    return null;
  }

  /// Adds a new customer or updates the selected customer.
  Future<void> saveCustomer() async {
    if (busy || !formKey.currentState!.validate()) return;

    setState(() {
      busy = true;
      errorMessage = null;
    });

    final customer = Customer(
      id: widget.customer?.id,
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      address: addressController.text.trim(),
      birthday: DateTime.parse(birthdayController.text.trim()),
    );

    // Finish the database operation before saving optional form preferences.
    try {
      if (widget.customer == null) {
        await widget.database.addCustomer(customer);
      } else {
        final count = await widget.database.updateCustomer(
          widget.customer!.id!,
          customer,
        );
        if (count != 1) {
          throw StateError('Customer was not found.');
        }
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'Could not save the customer. Please try again.';
      });
      return;
    }

    String message = 'Customer updated.';
    if (widget.customer == null) {
      message = 'Customer added.';
      try {
        await customerPreferences.saveCustomer(customer);
      } catch (error) {
        message = 'Customer added, but details could not be saved for copying.';
      }
    }

    if (!mounted) return;
    widget.onSaved(message);
  }

  /// Requests confirmation before deleting the selected customer.
  Future<void> deleteCustomer() async {
    final customer = widget.customer;
    if (busy || customer == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete customer?'),
        content: Text('Delete ${customer.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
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
      final count = await widget.database.deleteCustomer(customer.id!);
      if (count != 1) {
        throw StateError('Customer was not found.');
      }

      if (!mounted) return;
      widget.onSaved('Customer deleted.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'Could not delete the customer. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    addressController.dispose();
    birthdayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                    widget.customer == null
                        ? 'New customer'
                        : widget.customer!.fullName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: firstNameController,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'First name',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateRequired,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: lastNameController,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Last name',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateRequired,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: addressController,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateRequired,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: birthdayController,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Birthday',
                      hintText: 'YYYY-MM-DD',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateBirthday,
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton(
                        onPressed: busy ? null : saveCustomer,
                        child: Text(
                          widget.customer == null ? 'Save' : 'Update',
                        ),
                      ),
                      if (widget.customer != null)
                        OutlinedButton(
                          onPressed: busy ? null : deleteCustomer,
                          child: const Text('Delete'),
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
                      errorMessage!,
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
