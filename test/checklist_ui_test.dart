import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/features/checklist/checklist_screen.dart';
import 'package:trippocket/providers/checklist_provider.dart';

import 'checklist_provider_test.dart';

void main() {
  Widget buildTestApp(ChecklistProvider provider) {
    return ChangeNotifierProvider<ChecklistProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ChecklistScreen(),
      ),
    );
  }

  testWidgets('ChecklistScreen validates form and creates item', (
    WidgetTester tester,
  ) async {
    final repo = FakeChecklistRepository();
    final provider = ChecklistProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await tester.pumpWidget(buildTestApp(provider));
    repo.emitCurrent();
    await tester.pumpAndSettle();

    expect(find.text('No checklist items yet'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Item'));
    await tester.pump();
    expect(find.text('Item title is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item Title'),
      'Passport',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Item'));
    await tester.pumpAndSettle();

    expect(find.text('Passport'), findsOneWidget);
    expect(find.text('0 of 1 items packed'), findsOneWidget);
  });

  testWidgets('ChecklistScreen toggles completion, filters, and deletes', (
    WidgetTester tester,
  ) async {
    final repo = FakeChecklistRepository();
    final provider = ChecklistProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await provider.addItem(title: 'Passport', category: 'Travel Documents');
    await provider.addItem(
      title: 'Charger',
      category: 'Electronics',
      isCompleted: true,
    );

    await tester.pumpWidget(buildTestApp(provider));
    await tester.pumpAndSettle();

    expect(find.text('50%'), findsOneWidget);

    await tester.tap(find.text('Pending (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Passport'), findsOneWidget);
    expect(find.text('Charger'), findsNothing);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(provider.totalCount, 1);
  });
}
