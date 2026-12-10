import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:trippocket/core/sync/sync_state.dart';
import 'package:trippocket/models/itinerary_item.dart';
import 'package:trippocket/repositories/itinerary_repository.dart';

/// State management for the user's itinerary items.
class ItineraryProvider extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  ItineraryProvider({required ItineraryRepository repository})
    : _repository = repository {
    _subscription = _repository.watchItems().listen(
      (items) {
        _items = List<ItineraryItem>.from(items)
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Unable to load itinerary items. Please try again.';
        notifyListeners();
      },
    );
  }

  final ItineraryRepository _repository;
  StreamSubscription<List<ItineraryItem>>? _subscription;

  List<ItineraryItem> _items = const [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isDisposed = false;
  int _pendingMutations = 0;
  String? _errorMessage;

  List<ItineraryItem> get items => List.unmodifiable(_items);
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

  List<ItineraryItem> get upcomingItems {
    final now = DateTime.now();
    return _items
        .where((item) => !item.isCompleted && !item.scheduledAt.isBefore(now))
        .toList();
  }

  int get upcomingCount => upcomingItems.length;
  int get completedCount => _items.where((item) => item.isCompleted).length;
  ItineraryItem? get nextUpcomingItem =>
      upcomingItems.isEmpty ? null : upcomingItems.first;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> addItem({
    required String title,
    required String location,
    required DateTime scheduledAt,
    required String category,
    String notes = '',
  }) {
    final now = DateTime.now();
    final item = ItineraryItem(
      id: '',
      title: title,
      location: location,
      scheduledAt: scheduledAt,
      category: category,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
    return _runMutation(() => _repository.addItem(item));
  }

  Future<bool> updateItem(ItineraryItem item) {
    final updated = item.copyWith(updatedAt: DateTime.now());
    return _runMutation(() => _repository.updateItem(updated));
  }

  Future<bool> deleteItem(String itemId) {
    return _runMutation(() => _repository.deleteItem(itemId));
  }

  Future<bool> toggleComplete(ItineraryItem item) {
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
          _errorMessage = 'Unable to save itinerary changes. Please try again.';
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
