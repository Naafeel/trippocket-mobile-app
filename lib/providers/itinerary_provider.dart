import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/core/sync/sync_state.dart';
import 'package:trippocket/models/itinerary_item.dart';
import 'package:trippocket/repositories/itinerary_repository.dart';

/// State management for the user's itinerary items.
class ItineraryProvider extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  ItineraryProvider({required ItineraryRepository repository})
    : _repository = repository {
    _subscription = _repository.watchItems().listen(
      (snapshot) {
        _items = List<ItineraryItem>.from(snapshot.items)
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        _isFromCache = snapshot.isFromCache;
        _snapshotHasPendingWrites = snapshot.hasPendingWrites;
        _isLoading = false;
        _readErrorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _readErrorMessage = 'Unable to load itinerary items. Please try again.';
        notifyListeners();
      },
    );
  }

  final ItineraryRepository _repository;
  StreamSubscription<CollectionSnapshot<ItineraryItem>>? _subscription;

  List<ItineraryItem> _items = const [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isDisposed = false;
  bool _isFromCache = false;
  bool _snapshotHasPendingWrites = false;
  int _pendingMutations = 0;
  String? _readErrorMessage;
  String? _writeErrorMessage;

  List<ItineraryItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get isFromCache => _isFromCache;
  int get pendingMutations => _pendingMutations;
  String? get errorMessage => _writeErrorMessage ?? _readErrorMessage;

  SyncStatus get syncStatus => resolveSyncStatus(
    isLoading: _isLoading,
    errorMessage: errorMessage,
    pendingMutations: _pendingMutations,
    hasPendingWrites:
        _snapshotHasPendingWrites ||
        _items.any((item) => item.hasPendingWrites),
    isFromCache: _isFromCache,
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
    if (_readErrorMessage != null || _writeErrorMessage != null) {
      _readErrorMessage = null;
      _writeErrorMessage = null;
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
    _writeErrorMessage = null;
    notifyListeners();

    try {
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
            _writeErrorMessage =
                'Unable to save itinerary changes. Please try again.';
            notifyListeners();
          },
        ),
      );
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (_) {
      if (_pendingMutations > 0) _pendingMutations--;
      _writeErrorMessage =
          'Unable to save itinerary changes. Please try again.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
