import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/app/app.dart';
import 'package:trippocket/app/startup_error_app.dart';
import 'package:trippocket/services/auth_service.dart';

import 'auth_provider_test.dart';
import 'checklist_provider_test.dart';
import 'expense_provider_test.dart';
import 'itinerary_provider_test.dart';
import 'saved_places_provider_test.dart';

void main() {
  testWidgets('AuthGate shows loading then AuthScreen when signed out', (
    WidgetTester tester,
  ) async {
    final fakeAuth = FakeAuthService();
    final fakeItinerary = FakeItineraryRepository();
    final fakePlaces = FakeSavedPlacesRepository();
    final fakeExpenses = FakeExpenseRepository();
    final fakeChecklist = FakeChecklistRepository();
    addTearDown(() {
      fakeAuth.dispose();
      fakeItinerary.dispose();
      fakePlaces.dispose();
      fakeExpenses.dispose();
      fakeChecklist.dispose();
    });

    await tester.pumpWidget(
      TripPocketApp(
        authService: fakeAuth,
        itineraryRepository: fakeItinerary,
        savedPlacesRepository: fakePlaces,
        expenseRepository: fakeExpenses,
        checklistRepository: fakeChecklist,
      ),
    );
    expect(find.text('Checking session...'), findsOneWidget);

    fakeAuth.emitUser(null);
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('TripPocketApp displays five-destination navigation shell', (
    WidgetTester tester,
  ) async {
    final fakeAuth = FakeAuthService();
    final fakeItinerary = FakeItineraryRepository();
    final fakePlaces = FakeSavedPlacesRepository();
    final fakeExpenses = FakeExpenseRepository();
    final fakeChecklist = FakeChecklistRepository();
    addTearDown(() {
      fakeAuth.dispose();
      fakeItinerary.dispose();
      fakePlaces.dispose();
      fakeExpenses.dispose();
      fakeChecklist.dispose();
    });

    await tester.pumpWidget(
      TripPocketApp(
        authService: fakeAuth,
        itineraryRepository: fakeItinerary,
        savedPlacesRepository: fakePlaces,
        expenseRepository: fakeExpenses,
        checklistRepository: fakeChecklist,
      ),
    );
    fakeAuth.emitUser(
      const AuthUser(uid: 'uid-1', email: 'traveler@example.com'),
    );
    await tester.pump();
    fakeItinerary.emitCurrent();
    fakePlaces.emitCurrent();
    fakeExpenses.emitCurrent();
    fakeChecklist.emitCurrent();
    await tester.pumpAndSettle();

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
    final fakeAuth = FakeAuthService();
    final fakeItinerary = FakeItineraryRepository();
    final fakePlaces = FakeSavedPlacesRepository();
    final fakeExpenses = FakeExpenseRepository();
    final fakeChecklist = FakeChecklistRepository();
    addTearDown(() {
      fakeAuth.dispose();
      fakeItinerary.dispose();
      fakePlaces.dispose();
      fakeExpenses.dispose();
      fakeChecklist.dispose();
    });

    await tester.pumpWidget(
      TripPocketApp(
        authService: fakeAuth,
        itineraryRepository: fakeItinerary,
        savedPlacesRepository: fakePlaces,
        expenseRepository: fakeExpenses,
        checklistRepository: fakeChecklist,
      ),
    );
    fakeAuth.emitUser(
      const AuthUser(uid: 'uid-1', email: 'traveler@example.com'),
    );
    await tester.pump();
    fakeItinerary.emitCurrent();
    fakePlaces.emitCurrent();
    fakeExpenses.emitCurrent();
    fakeChecklist.emitCurrent();
    await tester.pumpAndSettle();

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
