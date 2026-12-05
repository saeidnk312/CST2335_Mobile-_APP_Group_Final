import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_translate/flutter_easy_translate.dart';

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

/// Shows translated instructions for the customer list and customer forms.
Future<void> showCustomerInstructions(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(translate('customers.help_title')),
      content: SingleChildScrollView(
        child: Text(translate('customers.help_body')),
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
      showMessage('customers.load_failed');
    }
  }

  /// Translates a message key and displays a notification.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(translate(message))),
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
        showMessage('customers.copy_load_failed');
      }
      if (!mounted) return;

      Customer? initialCustomer;
      if (previousCustomer != null) {
        final copyPrevious = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(translate('customers.add')),
            content: Text(
              translate('customers.copy_prompt'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(translate('customers.start_blank')),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(translate('customers.copy_previous')),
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
              customer == null ? translate('customers.add') : translate('customers.details'),
            ),
            actions: [
              IconButton(
                tooltip: translate('common.help'),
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
      return Center(child: Text(translate('customers.empty')));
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
        title: Text(translate('home.customers')),
        actions: [
          IconButton(
            tooltip: translate('common.help'),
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
                    ? Center(
                  child: Text(translate('customers.select')),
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
        label: Text(translate('customers.add')),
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

  /// Reports the translation key for a successful save or deletion.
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

  /// Contains the translation key for an operation error.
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
      return translate('customers.required');
    }
    return null;
  }

  /// Checks the birthday format, calendar date, and future dates.
  String? validateBirthday(String? value) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) {
      return translate('customers.date_format_error');
    }

    final date = DateTime.tryParse(text);
    if (date == null ||
        date.toIso8601String().substring(0, 10) != text) {
      return translate('customers.invalid_date');
    }

    if (date.isAfter(DateTime.now())) {
      return translate('customers.future_birthday');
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
        errorMessage = 'customers.save_failed';
      });
      return;
    }

    String message = 'customers.updated';
    if (widget.customer == null) {
      message = 'customers.added';
      try {
        await customerPreferences.saveCustomer(customer);
      } catch (error) {
        message = 'customers.added_copy_failed';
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
        title: Text(translate('customers.delete_title')),
        content: Text(
          translate(
            'customers.delete_prompt',
            args: {'name': customer.fullName},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(translate('common.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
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
      final count = await widget.database.deleteCustomer(customer.id!);
      if (count != 1) {
        throw StateError('Customer was not found.');
      }

      if (!mounted) return;
      widget.onSaved('customers.deleted');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'customers.delete_failed';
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
                        ? translate('customers.new')
                        : widget.customer!.fullName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: firstNameController,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: translate('customers.first_name'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: validateRequired,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: lastNameController,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: translate('customers.last_name'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: validateRequired,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: addressController,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: translate('customers.address'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: validateRequired,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: birthdayController,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: translate('customers.birthday'),
                      hintText: translate('customers.date_hint'),
                      border: const OutlineInputBorder(),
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
                          widget.customer == null ? translate('common.save') : translate('common.update'),
                        ),
                      ),
                      if (widget.customer != null)
                        OutlinedButton(
                          onPressed: busy ? null : deleteCustomer,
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
