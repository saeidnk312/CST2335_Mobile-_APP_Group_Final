import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:airline_app/main.dart';

void main() {
  testWidgets('Home page shows the four project sections', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Airline Management'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Airplanes'), findsOneWidget);
    expect(find.text('Flights'), findsOneWidget);
    expect(find.text('Reservations'), findsOneWidget);

    final customersButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Customers'),
    );
    expect(customersButton.onPressed, isNotNull);
  });
}