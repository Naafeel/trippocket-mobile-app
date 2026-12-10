import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/features/itinerary/itinerary_screen.dart';
import 'package:trippocket/providers/itinerary_provider.dart';

import 'itinerary_provider_test.dart';

void main() {
  Widget buildTestApp(ItineraryProvider provider) {
    return ChangeNotifierProvider<ItineraryProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ItineraryScreen(),
      ),
    );
  }

  testWidgets('ItineraryScreen validates form and creates activity', (
    WidgetTester tester,
  ) async {
    final repo = FakeItineraryRepository();
    final provider = ItineraryProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await tester.pumpWidget(buildTestApp(provider));
    repo.emitCurrent();
    await tester.pumpAndSettle();

    expect(find.text('No itinerary items yet'), findsOneWidget);

    await tester.tap(find.text('Add Activity'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Add Activity'));
    await tester.pump();
    expect(find.text('Activity title is required.'), findsOneWidget);
    expect(find.text('Location is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Activity Title'),
      'Galle Fort Walk',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Galle',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Add Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Galle Fort Walk'), findsOneWidget);
    expect(find.text('Galle'), findsOneWidget);
  });

  testWidgets('ItineraryScreen toggles completion and deletes activity', (
    WidgetTester tester,
  ) async {
    final repo = FakeItineraryRepository();
    final provider = ItineraryProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await provider.addItem(
      title: 'Airport Pickup',
      location: 'Katunayake',
      scheduledAt: DateTime.now().add(const Duration(days: 1)),
      category: 'Transport',
    );

    await tester.pumpWidget(buildTestApp(provider));
    await tester.pumpAndSettle();

    expect(find.text('Airport Pickup'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark complete'));
    await tester.pumpAndSettle();
    expect(provider.completedCount, 1);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Activity'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No itinerary items yet'), findsOneWidget);
  });
}
