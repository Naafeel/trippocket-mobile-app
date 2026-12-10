import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:trippocket/core/sync/sync_state.dart';
import 'package:trippocket/models/travel_expense.dart';
import 'package:trippocket/repositories/expense_repository.dart';

/// State management for the user's travel expenses.
class ExpenseProvider extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  ExpenseProvider({required ExpenseRepository repository})
    : _repository = repository {
    _subscription = _repository.watchExpenses().listen(
      (expenses) {
        _expenses = List<TravelExpense>.from(expenses)
          ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Unable to load expenses. Please try again.';
        notifyListeners();
      },
    );
  }

  final ExpenseRepository _repository;
  StreamSubscription<List<TravelExpense>>? _subscription;

  List<TravelExpense> _expenses = const [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isDisposed = false;
  int _pendingMutations = 0;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedCategory;

  List<TravelExpense> get expenses => List.unmodifiable(_expenses);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  int get pendingMutations => _pendingMutations;
  String? get errorMessage => _errorMessage;

  SyncStatus get syncStatus => resolveSyncStatus(
    isLoading: _isLoading,
    errorMessage: _errorMessage,
    pendingMutations: _pendingMutations,
    hasPendingWrites: _expenses.any((expense) => expense.hasPendingWrites),
    isFromCache: false,
  );
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;

  int get expenseCount => _expenses.length;

  int get totalMinor =>
      _expenses.fold<int>(0, (sum, item) => sum + item.amountMinor);

  int get todayMinor {
    final now = DateTime.now();
    return _expenses
        .where(
          (item) =>
              item.expenseDate.year == now.year &&
              item.expenseDate.month == now.month &&
              item.expenseDate.day == now.day,
        )
        .fold<int>(0, (sum, item) => sum + item.amountMinor);
  }

  Map<String, int> get categoryTotalsMinor {
    final totals = <String, int>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amountMinor;
    }
    return totals;
  }

  String? get highestCategory {
    final totals = categoryTotalsMinor;
    if (totals.isEmpty) return null;
    String? topCategory;
    var topAmount = -1;
    for (final entry in totals.entries) {
      if (entry.value > topAmount) {
        topAmount = entry.value;
        topCategory = entry.key;
      }
    }
    return topCategory;
  }

  List<TravelExpense> get filteredExpenses {
    final query = _searchQuery.trim().toLowerCase();
    return _expenses.where((expense) {
      final matchesCategory =
          _selectedCategory == null || expense.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          expense.title.toLowerCase().contains(query) ||
          expense.notes.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  void setSelectedCategory(String? category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> addExpense({
    required String title,
    required int amountMinor,
    required String category,
    required DateTime expenseDate,
    required String paymentMethod,
    String notes = '',
  }) {
    final now = DateTime.now();
    final expense = TravelExpense(
      id: '',
      title: title,
      amountMinor: amountMinor,
      category: category,
      expenseDate: expenseDate,
      paymentMethod: paymentMethod,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
    return _runMutation(() => _repository.addExpense(expense));
  }

  Future<bool> updateExpense(TravelExpense expense) {
    final updated = expense.copyWith(updatedAt: DateTime.now());
    return _runMutation(() => _repository.updateExpense(updated));
  }

  Future<bool> deleteExpense(String expenseId) {
    return _runMutation(() => _repository.deleteExpense(expenseId));
  }

  Future<bool> _runMutation(Future<void> Function() action) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _pendingMutations++;
    _errorMessage = null;
    notifyListeners();

    unawaited(
      action().then(
        (_) {
          if (_isDisposed) return;
          if (_pendingMutations > 0) _pendingMutations--;
          notifyListeners();
        },
        onError: (_) {
          if (_isDisposed) return;
          if (_pendingMutations > 0) _pendingMutations--;
          _errorMessage = 'Unable to save expense changes. Please try again.';
          notifyListeners();
        },
      ),
    );

    _isSubmitting = false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
