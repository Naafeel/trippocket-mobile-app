import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/models/travel_expense.dart';
import 'package:trippocket/providers/expense_provider.dart';
import 'package:trippocket/repositories/expense_repository.dart';

class FakeExpenseRepository implements ExpenseRepository {
  final StreamController<CollectionSnapshot<TravelExpense>> _controller =
      StreamController<CollectionSnapshot<TravelExpense>>.broadcast();
  final List<TravelExpense> _expenses = [];
  bool shouldFail = false;
  int _nextId = 1;

  @override
  Stream<CollectionSnapshot<TravelExpense>> watchExpenses() =>
      _controller.stream;

  void emitCurrent({bool isFromCache = false, bool hasPendingWrites = false}) {
    _controller.add(
      CollectionSnapshot<TravelExpense>(
        items: List<TravelExpense>.from(_expenses),
        isFromCache: isFromCache,
        hasPendingWrites: hasPendingWrites,
      ),
    );
  }

  @override
  Future<void> addExpense(TravelExpense expense) async {
    if (shouldFail) throw Exception('Write failed');
    final id = expense.id.isEmpty ? 'exp-${_nextId++}' : expense.id;
    _expenses.add(expense.copyWith(id: id));
    emitCurrent();
  }

  @override
  Future<void> updateExpense(TravelExpense expense) async {
    if (shouldFail) throw Exception('Update failed');
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
      emitCurrent();
    }
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    if (shouldFail) throw Exception('Delete failed');
    _expenses.removeWhere((e) => e.id == expenseId);
    emitCurrent();
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('TravelExpense', () {
    test('parseLkrToMinor and formatLkr preserve integer precision', () {
      expect(TravelExpense.parseLkrToMinor('1250.50'), 125050);
      expect(TravelExpense.parseLkrToMinor('1250.5'), 125050);
      expect(TravelExpense.parseLkrToMinor('1250'), 125000);
      expect(TravelExpense.parseLkrToMinor('12.345'), isNull);
      expect(TravelExpense.parseLkrToMinor('-10'), isNull);
      expect(TravelExpense.formatLkr(125050), 'LKR 1250.50');
      expect(TravelExpense.formatLkr(0), 'LKR 0.00');
    });

    test('toFirestore serializes fields with Timestamp', () {
      final now = DateTime(2026, 12, 15, 12, 0);
      final expense = TravelExpense(
        id: 'e1',
        title: '  Train Ticket  ',
        amountMinor: 45000,
        category: 'Transport',
        expenseDate: now,
        paymentMethod: 'Cash',
        notes: '  Kandy to Ella  ',
        createdAt: now,
        updatedAt: now,
      );

      final map = expense.toFirestore();
      expect(map['title'], 'Train Ticket');
      expect(map['amountMinor'], 45000);
      expect(map['category'], 'Transport');
      expect(map['paymentMethod'], 'Cash');
      expect(map['notes'], 'Kandy to Ella');
      expect(map['expenseDate'], isA<Timestamp>());
    });
  });

  group('ExpenseProvider', () {
    late FakeExpenseRepository repository;
    late ExpenseProvider provider;

    setUp(() {
      repository = FakeExpenseRepository();
      provider = ExpenseProvider(repository: repository);
    });

    tearDown(() {
      provider.dispose();
      repository.dispose();
    });

    test('handles empty collection cleanly', () async {
      repository.emitCurrent();
      await Future<void>.delayed(Duration.zero);

      expect(provider.isLoading, isFalse);
      expect(provider.expenseCount, 0);
      expect(provider.totalMinor, 0);
      expect(provider.todayMinor, 0);
      expect(provider.categoryTotalsMinor, isEmpty);
      expect(provider.highestCategory, isNull);
    });

    test(
      'calculates totals, today spending, category aggregation, and filters',
      () async {
        final today = DateTime.now();
        final yesterday = today.subtract(const Duration(days: 1));

        await provider.addExpense(
          title: 'Hotel Stay',
          amountMinor: 1500000,
          category: 'Accommodation',
          expenseDate: yesterday,
          paymentMethod: 'Card',
        );
        await provider.addExpense(
          title: 'Lunch',
          amountMinor: 250000,
          category: 'Food and Dining',
          expenseDate: today,
          paymentMethod: 'Cash',
        );
        await Future<void>.delayed(Duration.zero);

        expect(provider.expenseCount, 2);
        expect(provider.totalMinor, 1750000);
        expect(provider.todayMinor, 250000);
        expect(provider.highestCategory, 'Accommodation');
        expect(provider.categoryTotalsMinor['Accommodation'], 1500000);
        expect(provider.categoryTotalsMinor['Food and Dining'], 250000);

        provider.setSelectedCategory('Food and Dining');
        expect(provider.filteredExpenses.length, 1);
        expect(provider.filteredExpenses.first.title, 'Lunch');
        // Overall total remains independent of active UI filter.
        expect(provider.totalMinor, 1750000);
      },
    );
  });
}
