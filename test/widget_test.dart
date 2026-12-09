import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/app/app.dart';
import 'package:trippocket/app/startup_error_app.dart';

void main() {
  testWidgets('TripPocketApp displays five-destination navigation shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripPocketApp());

    expect(find.text('TripPocket'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);

    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBar.selectedIndex, 0);
    expect(navBar.destinations.length, 5);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Itinerary'), findsOneWidget);
    expect(find.text('Places'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Checklist'), findsOneWidget);
  });

  testWidgets('Navigating between destinations updates selected state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripPocketApp());

    await tester.tap(find.text('Itinerary'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expect(find.text('Itinerary Planner'), findsOneWidget);

    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
    expect(find.text('Saved Places'), findsOneWidget);

    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
    expect(find.text('Travel Expenses'), findsOneWidget);

    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      4,
    );
    expect(find.text('Travel Checklist'), findsOneWidget);
  });

  testWidgets('StartupErrorApp displays user-facing startup error message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StartupErrorApp());

    expect(find.text('Unable to initialize TripPocket'), findsOneWidget);
    expect(
      find.text('Please check your connection and restart the application.'),
      findsOneWidget,
    );
  });
}
