import 'package:airline_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_translate/flutter_easy_translate.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks the project sections, language options, and French translations.
void main() {
  testWidgets('Home page supports English and French sections', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    // Translation JSON files are loaded before the widget tree is built.
    final delegate = await tester.runAsync(createAppLocalization);
    await tester.pumpWidget(LocalizedApp(delegate!, const MyApp()));
    await tester.pumpAndSettle();

    expect(find.text('Airline Management'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Airplanes'), findsOneWidget);
    expect(find.text('Flights'), findsOneWidget);
    expect(find.text('Reservations'), findsOneWidget);

    final customersButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Customers'),
    );
    expect(customersButton.onPressed, isNotNull);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // Await asset loading outside the test's fake clock.
    await tester.runAsync(() async {
      await changeLocale(tester.element(find.byType(HomePage)), 'fr');
    });
    await tester.pumpAndSettle();

    expect(find.text('Gestion aérienne'), findsOneWidget);
    expect(find.text('Clients'), findsOneWidget);
    expect(find.text('Avions'), findsOneWidget);
    expect(find.text('Vols'), findsOneWidget);
    expect(find.text('Réservations'), findsOneWidget);

    final frenchCustomersButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Clients'),
    );
    expect(frenchCustomersButton.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
