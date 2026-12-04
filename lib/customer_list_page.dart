import 'package:flutter/material.dart';

import 'customer.dart';
import 'customer_database.dart';

/// Displays saved customers and opens their forms.
class CustomerListPage extends StatefulWidget {
  /// Creates the customer list page.
  const CustomerListPage({super.key});

  @override
  State<CustomerListPage> createState() => _CustomerListPageState();
}

/// Manages the customer list and database connection.
class _CustomerListPageState extends State<CustomerListPage> {
  /// Provides access to saved customer records.
  final CustomerDatabase database = CustomerDatabase();

  /// Contains the customers currently displayed.
  List<Customer> customers = [];

  /// Indicates whether customers are being loaded.
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  /// Loads customers from the database.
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

  /// Displays a short notification.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Opens an empty form or the selected customer's details.
  Future<void> openCustomerForm({Customer? customer}) async {
    final message = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomerFormDialog(
        database: database,
        customer: customer,
      ),
    );

    if (message == null || !mounted) return;

    showMessage(message);
    await loadCustomers();
  }

  @override
  void dispose() {
    database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : customers.isEmpty
          ? const Center(child: Text('No customers yet.'))
          : ListView.builder(
        itemCount: customers.length,
        itemBuilder: (context, index) {
          final customer = customers[index];

          return ListTile(
            leading: const Icon(Icons.person),
            title: Text(customer.fullName),
            subtitle: Text(customer.address),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openCustomerForm(customer: customer),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openCustomerForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add customer'),
      ),
    );
  }
}

/// Provides a form for adding, updating, or deleting a customer.
class CustomerFormDialog extends StatefulWidget {
  /// Provides access to customer database operations.
  final CustomerDatabase database;

  /// The customer being edited, or null when adding a customer.
  final Customer? customer;

  /// Creates a customer form.
  const CustomerFormDialog({
    super.key,
    required this.database,
    this.customer,
  });

  @override
  State<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

/// Validates the form and saves customer changes.
class _CustomerFormDialogState extends State<CustomerFormDialog> {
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

    final customer = widget.customer;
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

  /// Saves a new customer or updates the selected customer.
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

    try {
      final String message;

      if (widget.customer == null) {
        await widget.database.addCustomer(customer);
        message = 'Customer added.';
      } else {
        final count = await widget.database.updateCustomer(
          widget.customer!.id!,
          customer,
        );
        if (count != 1) {
          throw StateError('Customer was not found.');
        }
        message = 'Customer updated.';
      }

      if (!mounted) return;
      Navigator.of(context).pop(message);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errorMessage = 'Could not save the customer. Please try again.';
      });
    }
  }

  /// Requests confirmation and deletes the selected customer.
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
      Navigator.of(context).pop('Customer deleted.');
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
      child: AlertDialog(
        title: Text(
          widget.customer == null ? 'Add customer' : 'Customer details',
        ),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: firstNameController,
                    enabled: !busy,
                    decoration: const InputDecoration(labelText: 'First name'),
                    validator: validateRequired,
                  ),
                  TextFormField(
                    controller: lastNameController,
                    enabled: !busy,
                    decoration: const InputDecoration(labelText: 'Last name'),
                    validator: validateRequired,
                  ),
                  TextFormField(
                    controller: addressController,
                    enabled: !busy,
                    decoration: const InputDecoration(labelText: 'Address'),
                    validator: validateRequired,
                  ),
                  TextFormField(
                    controller: birthdayController,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Birthday',
                      hintText: 'YYYY-MM-DD',
                    ),
                    validator: validateBirthday,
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
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          if (widget.customer != null)
            TextButton(
              onPressed: busy ? null : deleteCustomer,
              child: const Text('Delete'),
            ),
          FilledButton(
            onPressed: busy ? null : saveCustomer,
            child: Text(widget.customer == null ? 'Save' : 'Update'),
          ),
        ],
      ),
    );
  }
}