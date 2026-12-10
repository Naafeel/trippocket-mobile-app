import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/core/sync/sync_state.dart';
import 'package:trippocket/models/saved_place.dart';
import 'package:trippocket/repositories/saved_places_repository.dart';

/// State management for the user's saved places.
class SavedPlacesProvider extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  SavedPlacesProvider({required SavedPlacesRepository repository})
    : _repository = repository {
    _subscription = _repository.watchPlaces().listen(
      (snapshot) {
        _places = List<SavedPlace>.from(snapshot.items);
        _isFromCache = snapshot.isFromCache;
        _snapshotHasPendingWrites = snapshot.hasPendingWrites;
        _isLoading = false;
        _readErrorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _readErrorMessage = 'Unable to load saved places. Please try again.';
        notifyListeners();
      },
    );
  }

  final SavedPlacesRepository _repository;
  StreamSubscription<CollectionSnapshot<SavedPlace>>? _subscription;

  List<SavedPlace> _places = const [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isDisposed = false;
  bool _isFromCache = false;
  bool _snapshotHasPendingWrites = false;
  int _pendingMutations = 0;
  String? _readErrorMessage;
  String? _writeErrorMessage;
  String _searchQuery = '';
  String? _selectedCategory;

  List<SavedPlace> get places => List.unmodifiable(_places);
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
        _places.any((place) => place.hasPendingWrites),
    isFromCache: _isFromCache,
  );
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;

  int get totalCount => _places.length;
  int get visitedCount => _places.where((place) => place.isVisited).length;
  int get unvisitedCount => _places.where((place) => !place.isVisited).length;

  List<SavedPlace> get filteredPlaces {
    final query = _searchQuery.trim().toLowerCase();
    return _places.where((place) {
      final matchesCategory =
          _selectedCategory == null || place.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          place.name.toLowerCase().contains(query) ||
          place.location.toLowerCase().contains(query);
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
    if (_readErrorMessage != null || _writeErrorMessage != null) {
      _readErrorMessage = null;
      _writeErrorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> addPlace({
    required String name,
    required String location,
    required String category,
    String notes = '',
    bool isVisited = false,
  }) {
    final now = DateTime.now();
    final place = SavedPlace(
      id: '',
      name: name,
      location: location,
      category: category,
      notes: notes,
      isVisited: isVisited,
      createdAt: now,
      updatedAt: now,
    );
    return _runMutation(() => _repository.addPlace(place));
  }

  Future<bool> updatePlace(SavedPlace place) {
    final updated = place.copyWith(updatedAt: DateTime.now());
    return _runMutation(() => _repository.updatePlace(updated));
  }

  Future<bool> deletePlace(String placeId) {
    return _runMutation(() => _repository.deletePlace(placeId));
  }

  Future<bool> toggleVisited(SavedPlace place) {
    return _runMutation(
      () => _repository.toggleVisited(place.id, !place.isVisited),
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
                'Unable to save place changes. Please try again.';
            notifyListeners();
          },
        ),
      );
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (_) {
      if (_pendingMutations > 0) _pendingMutations--;
      _writeErrorMessage = 'Unable to save place changes. Please try again.';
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
