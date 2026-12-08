import 'package:flutter/material.dart';
import 'package:flutter_easy_translate/flutter_easy_translate.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'airplane_list_page.dart';
import 'customer_list_page.dart';
import 'flight_database.dart';
import 'flight_list_page.dart';
import 'reservation_flight_option.dart';
import 'reservation_list_page.dart';

/// Loads the translations and starts the airline application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final delegate = await createAppLocalization();
  runApp(LocalizedApp(delegate, const MyApp()));
}

/// Creates the same English and French setup for the app and its tests.
Future<LocalizationDelegate> createAppLocalization() {
  return LocalizationDelegate.create(
    fallbackLocale: 'en',
    supportedLocales: ['en', 'fr'],
    basePath: 'assets/i18n/',
  );
}

/// Loads saved flights and converts them for the reservation screens.
///
/// Opens the flight database only long enough to read the flights.
Future<List<ReservationFlightOption>> loadFlightOptions() async {
  final database = FlightDatabase();
  try {
    final flights = await database.getAllFlights();
    return [
      for (final flight in flights)
        ReservationFlightOption(
          reference: flight.id.toString(),
          departureCity: '${flight.flightNumber} ${flight.departureCity}',
          destinationCity: flight.destinationCity,
          departureTime: flight.departureTime,
          arrivalTime: flight.arrivalTime,
        ),
    ];
  } finally {
    await database.close();
  }
}

/// Configures the application's languages, theme, and home page.
class MyApp extends StatelessWidget {
  /// Creates the airline application.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final delegate = LocalizedApp.of(context).delegate;

    return LocalizationProvider(
      state: LocalizationProvider.of(context).state,
      child: MaterialApp(
        onGenerateTitle: (context) => translate('app.title'),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          delegate,
        ],
        supportedLocales: delegate.supportedLocales,
        locale: delegate.currentLocale,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}

/// Provides language selection and access to the four project sections.
class HomePage extends StatelessWidget {
  /// Creates the application's home page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(translate('app.title')),
        actions: [
          PopupMenuButton<String>(
            tooltip: translate('language.choose'),
            initialValue: languageCode,
            icon: const Icon(Icons.language),
            onSelected: (language) async {
              await changeLocale(context, language);
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'en',
                child: Text(translate('language.english')),
              ),
              PopupMenuItem<String>(
                value: 'fr',
                child: Text(translate('language.french')),
              ),
            ],
          ),
        ],
      ),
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
                  label: Text(translate('home.customers')),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const AirplaneListPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.airplanemode_active),
                  label: Text(translate('home.airplanes')),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const FlightListPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.flight_takeoff),
                  label: Text(translate('home.flights')),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    final flights = await loadFlightOptions();
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            ReservationListPage(flights: flights),
                      ),
                    );
                  },
                  icon: const Icon(Icons.book_online),
                  label: Text(translate('home.reservations')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}