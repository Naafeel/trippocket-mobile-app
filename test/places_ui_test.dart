import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/features/places/places_screen.dart';
import 'package:trippocket/providers/saved_places_provider.dart';

import 'saved_places_provider_test.dart';

void main() {
  Widget buildTestApp(SavedPlacesProvider provider) {
    return ChangeNotifierProvider<SavedPlacesProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const PlacesScreen(),
      ),
    );
  }

  testWidgets('PlacesScreen validates form and creates saved place', (
    WidgetTester tester,
  ) async {
    final repo = FakeSavedPlacesRepository();
    final provider = SavedPlacesProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await tester.pumpWidget(buildTestApp(provider));
    repo.emitCurrent();
    await tester.pumpAndSettle();

    expect(find.text('No saved places yet'), findsOneWidget);

    await tester.tap(find.text('Add Place'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Place'));
    await tester.pump();
    expect(find.text('Place name is required.'), findsOneWidget);
    expect(find.text('Location is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Place Name'),
      'Sigiriya Rock',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Matale',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Place'));
    await tester.pumpAndSettle();

    expect(find.text('Sigiriya Rock'), findsOneWidget);
    expect(find.text('Matale'), findsOneWidget);
  });

  testWidgets('PlacesScreen supports search, visited toggle, and delete', (
    WidgetTester tester,
  ) async {
    final repo = FakeSavedPlacesRepository();
    final provider = SavedPlacesProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await provider.addPlace(
      name: 'Yala National Park',
      location: 'Hambantota',
      category: 'Nature',
    );
    await provider.addPlace(
      name: 'Galle Fort',
      location: 'Galle',
      category: 'Historical Site',
    );

    await tester.pumpWidget(buildTestApp(provider));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Yala');
    await tester.pumpAndSettle();
    expect(find.text('Yala National Park'), findsOneWidget);
    expect(find.text('Galle Fort'), findsNothing);

    await tester.tap(find.byTooltip('Mark as visited'));
    await tester.pumpAndSettle();
    expect(provider.visitedCount, 1);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yala National Park'), findsNothing);
  });
}
