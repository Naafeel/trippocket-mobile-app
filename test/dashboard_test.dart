import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/app/app.dart';
import 'package:trippocket/models/checklist_item.dart';
import 'package:trippocket/models/itinerary_item.dart';
import 'package:trippocket/models/saved_place.dart';
import 'package:trippocket/models/travel_expense.dart';
import 'package:trippocket/services/auth_service.dart';

import 'auth_provider_test.dart';
import 'checklist_provider_test.dart';
import 'expense_provider_test.dart';
import 'itinerary_provider_test.dart';
import 'saved_places_provider_test.dart';

void main() {
  testWidgets('Dashboard displays greeting, LKR summary, and quick actions', (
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
      const AuthUser(uid: 'uid-1', email: 'naafeel@example.com'),
    );
    await tester.pump();
    fakeItinerary.emitCurrent();
    fakePlaces.emitCurrent();
    fakeExpenses.emitCurrent();
    fakeChecklist.emitCurrent();
    await tester.pumpAndSettle();

    expect(find.text('Welcome, naafeel'), findsOneWidget);
    expect(find.text('Travel Expenses (LKR)'), findsOneWidget);
    expect(find.text('LKR 0.00 — No expenses recorded'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Plan Itinerary'), 200);
    await tester.tap(find.text('Plan Itinerary'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expect(find.text('Itinerary Planner'), findsOneWidget);
  });

  testWidgets('Dashboard sign out returns to AuthScreen', (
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
      const AuthUser(uid: 'uid-1', email: 'naafeel@example.com'),
    );
    await tester.pump();
    fakeItinerary.emitCurrent();
    fakePlaces.emitCurrent();
    fakeExpenses.emitCurrent();
    fakeChecklist.emitCurrent();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Dashboard displays live itinerary counts and next activity', (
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

    final now = DateTime.now();
    await fakeItinerary.addItem(
      ItineraryItem(
        id: '1',
        title: 'Ella Rock Hike',
        location: 'Ella',
        scheduledAt: now.add(const Duration(days: 1)),
        category: 'Adventure',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await fakePlaces.addPlace(
      SavedPlace(
        id: 'p1',
        name: 'Galle Fort',
        location: 'Galle',
        category: 'Historical Site',
        isVisited: true,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await fakeExpenses.addExpense(
      TravelExpense(
        id: 'e1',
        title: 'Train Ticket',
        amountMinor: 125000,
        category: 'Transport',
        expenseDate: now,
        paymentMethod: 'Cash',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await fakeChecklist.addItem(
      ChecklistItem(
        id: 'c1',
        title: 'Passport',
        category: 'Travel Documents',
        isCompleted: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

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
      const AuthUser(uid: 'uid-1', email: 'naafeel@example.com'),
    );
    await tester.pump();
    fakeItinerary.emitCurrent();
    fakePlaces.emitCurrent();
    fakeExpenses.emitCurrent();
    fakeChecklist.emitCurrent();
    await tester.pumpAndSettle();

    expect(
      find.text('1 upcoming • 0 completed\nNext: Ella Rock Hike'),
      findsOneWidget,
    );
    expect(find.text('1 saved • 1 visited • 0 to visit'), findsOneWidget);
    expect(
      find.text('LKR 1250.00 • 1 expenses\nToday: LKR 1250.00'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('1 / 1 packed (100%)'), 200);
    expect(find.text('1 / 1 packed (100%)'), findsOneWidget);
  });
}
