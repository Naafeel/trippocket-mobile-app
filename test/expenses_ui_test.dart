import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/features/expenses/expenses_screen.dart';
import 'package:trippocket/providers/expense_provider.dart';

import 'expense_provider_test.dart';

void main() {
  Widget buildTestApp(ExpenseProvider provider) {
    return ChangeNotifierProvider<ExpenseProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ExpensesScreen(),
      ),
    );
  }

  testWidgets('ExpensesScreen validates form and creates expense', (
    WidgetTester tester,
  ) async {
    final repo = FakeExpenseRepository();
    final provider = ExpenseProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await tester.pumpWidget(buildTestApp(provider));
    repo.emitCurrent();
    await tester.pumpAndSettle();

    expect(find.text('No expenses recorded yet'), findsOneWidget);

    await tester.tap(find.text('Add Expense'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Expense'));
    await tester.pump();
    expect(find.text('Expense title is required.'), findsOneWidget);
    expect(find.text('Amount in LKR is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Expense Title'),
      'Train Ticket',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount (LKR)'),
      '1250.50',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Train Ticket'), findsOneWidget);
    expect(find.text('Spending Breakdown'), findsOneWidget);
    expect(find.text('LKR 1250.50'), findsWidgets);
  });

  testWidgets('ExpensesScreen deletes expense after confirmation', (
    WidgetTester tester,
  ) async {
    final repo = FakeExpenseRepository();
    final provider = ExpenseProvider(repository: repo);
    addTearDown(() {
      provider.dispose();
      repo.dispose();
    });

    await provider.addExpense(
      title: 'Hotel Deposit',
      amountMinor: 500000,
      category: 'Accommodation',
      expenseDate: DateTime.now(),
      paymentMethod: 'Card',
    );

    await tester.pumpWidget(buildTestApp(provider));
    await tester.pumpAndSettle();

    expect(find.text('Hotel Deposit'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Delete'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No expenses recorded yet'), findsOneWidget);
  });
}
