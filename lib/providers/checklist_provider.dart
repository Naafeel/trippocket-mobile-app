import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:trippocket/core/sync/sync_state.dart';
import 'package:trippocket/models/checklist_item.dart';
import 'package:trippocket/repositories/checklist_repository.dart';

/// Filter options for viewing checklist items.
enum ChecklistFilter { all, pending, completed }

/// State management for the user's travel checklist.
class ChecklistProvider extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  ChecklistProvider({required ChecklistRepository repository})
    : _repository = repository {
    _subscription = _repository.watchItems().listen(
      (items) {
        _items = List<ChecklistItem>.from(items);
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Unable to load checklist items. Please try again.';
        notifyListeners();
      },
    );
  }

  final ChecklistRepository _repository;
  StreamSubscription<List<ChecklistItem>>? _subscription;

  List<ChecklistItem> _items = const [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isDisposed = false;
  int _pendingMutations = 0;
  String? _errorMessage;
  ChecklistFilter _filter = ChecklistFilter.all;

  List<ChecklistItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  int get pendingMutations => _pendingMutations;
  String? get errorMessage => _errorMessage;

  SyncStatus get syncStatus => resolveSyncStatus(
    isLoading: _isLoading,
    errorMessage: _errorMessage,
    pendingMutations: _pendingMutations,
    hasPendingWrites: _items.any((item) => item.hasPendingWrites),
    isFromCache: false,
  );
  ChecklistFilter get filter => _filter;

  int get totalCount => _items.length;
  int get completedCount => _items.where((item) => item.isCompleted).length;
  int get pendingCount => _items.where((item) => !item.isCompleted).length;

  /// Completion percentage from 0 to 100, safe for empty lists.
  int get completionPercentage {
    if (_items.isEmpty) return 0;
    return ((completedCount / _items.length) * 100).round();
  }

  List<ChecklistItem> get filteredItems {
    switch (_filter) {
      case ChecklistFilter.all:
        return List.unmodifiable(_items);
      case ChecklistFilter.pending:
        return _items.where((item) => !item.isCompleted).toList();
      case ChecklistFilter.completed:
        return _items.where((item) => item.isCompleted).toList();
    }
  }

  Map<String, List<ChecklistItem>> get groupedFilteredItems {
    final grouped = <String, List<ChecklistItem>>{};
    for (final item in filteredItems) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    return grouped;
  }

  void setFilter(ChecklistFilter filter) {
    if (_filter != filter) {
      _filter = filter;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> addItem({
    required String title,
    required String category,
    String notes = '',
    bool isCompleted = false,
  }) {
    final now = DateTime.now();
    final item = ChecklistItem(
      id: '',
      title: title,
      category: category,
      notes: notes,
      isCompleted: isCompleted,
      createdAt: now,
      updatedAt: now,
    );
    return _runMutation(() => _repository.addItem(item));
  }

  Future<bool> updateItem(ChecklistItem item) {
    final updated = item.copyWith(updatedAt: DateTime.now());
    return _runMutation(() => _repository.updateItem(updated));
  }

  Future<bool> deleteItem(String itemId) {
    return _runMutation(() => _repository.deleteItem(itemId));
  }

  Future<bool> toggleComplete(ChecklistItem item) {
    return _runMutation(
      () => _repository.toggleComplete(item.id, !item.isCompleted),
    );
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
          _errorMessage = 'Unable to save checklist changes. Please try again.';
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
