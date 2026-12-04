import 'package:flutter/material.dart';

import 'customer.dart';
import 'customer_database.dart';

/// Displays saved customers and allows new customers to be added.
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

  /// Opens the form and saves the customer when submitted.
  Future<void> addCustomer() async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (context) => const CustomerFormDialog(),
    );

    if (customer == null || !mounted) return;

    try {
      await database.addCustomer(customer);
      if (!mounted) return;
      showMessage('Customer added.');
      await loadCustomers();
    } catch (error) {
      if (!mounted) return;
      showMessage('Could not save the customer.');
    }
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
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addCustomer,
        icon: const Icon(Icons.add),
        label: const Text('Add customer'),
      ),
    );
  }
}

/// Collects the information required to create a customer.
class CustomerFormDialog extends StatefulWidget {
  /// Creates an empty customer form.
  const CustomerFormDialog({super.key});

  @override
  State<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

/// Validates customer information before returning it to the list page.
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

  /// Returns the validated customer to the calling page.
  void submit() {
    if (!formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      Customer(
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        address: addressController.text.trim(),
        birthday: DateTime.parse(birthdayController.text.trim()),
      ),
    );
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
    return AlertDialog(
      title: const Text('Add customer'),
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
                  decoration: const InputDecoration(labelText: 'First name'),
                  validator: validateRequired,
                ),
                TextFormField(
                  controller: lastNameController,
                  decoration: const InputDecoration(labelText: 'Last name'),
                  validator: validateRequired,
                ),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  validator: validateRequired,
                ),
                TextFormField(
                  controller: birthdayController,
                  decoration: const InputDecoration(
                    labelText: 'Birthday',
                    hintText: 'YYYY-MM-DD',
                  ),
                  validator: validateBirthday,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
