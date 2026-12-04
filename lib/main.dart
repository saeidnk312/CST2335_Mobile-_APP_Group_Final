import 'package:flutter/material.dart';

import 'customer_list_page.dart';

/// Starts the airline application.
void main() {
  runApp(const MyApp());
}

/// Configures the application's theme and home page.
class MyApp extends StatelessWidget {
  /// Creates the airline application.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Airline Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/// Provides access to the four project sections.
class HomePage extends StatelessWidget {
  /// Creates the application's home page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Airline Management')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const CustomerListPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.people),
                  label: const Text('Customers'),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.airplanemode_active),
                  label: const Text('Airplanes'),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.flight_takeoff),
                  label: const Text('Flights'),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.book_online),
                  label: const Text('Reservations'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}