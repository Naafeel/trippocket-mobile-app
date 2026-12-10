import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/models/saved_place.dart';
import 'package:trippocket/providers/saved_places_provider.dart';
import 'package:trippocket/repositories/saved_places_repository.dart';

class FakeSavedPlacesRepository implements SavedPlacesRepository {
  final StreamController<CollectionSnapshot<SavedPlace>> _controller =
      StreamController<CollectionSnapshot<SavedPlace>>.broadcast();
  final List<SavedPlace> _places = [];
  bool shouldFail = false;
  int _nextId = 1;

  @override
  Stream<CollectionSnapshot<SavedPlace>> watchPlaces() => _controller.stream;

  void emitCurrent({bool isFromCache = false, bool hasPendingWrites = false}) {
    _controller.add(
      CollectionSnapshot<SavedPlace>(
        items: List<SavedPlace>.from(_places),
        isFromCache: isFromCache,
        hasPendingWrites: hasPendingWrites,
      ),
    );
  }

  @override
  Future<void> addPlace(SavedPlace place) async {
    if (shouldFail) throw Exception('Write failed');
    final id = place.id.isEmpty ? 'place-${_nextId++}' : place.id;
    _places.add(place.copyWith(id: id));
    emitCurrent();
  }

  @override
  Future<void> updatePlace(SavedPlace place) async {
    if (shouldFail) throw Exception('Update failed');
    final index = _places.indexWhere((e) => e.id == place.id);
    if (index != -1) {
      _places[index] = place;
      emitCurrent();
    }
  }

  @override
  Future<void> deletePlace(String placeId) async {
    if (shouldFail) throw Exception('Delete failed');
    _places.removeWhere((e) => e.id == placeId);
    emitCurrent();
  }

  @override
  Future<void> toggleVisited(String placeId, bool isVisited) async {
    if (shouldFail) throw Exception('Toggle failed');
    final index = _places.indexWhere((e) => e.id == placeId);
    if (index != -1) {
      _places[index] = _places[index].copyWith(isVisited: isVisited);
      emitCurrent();
    }
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('SavedPlace', () {
    test('toFirestore serializes fields with Timestamp', () {
      final now = DateTime(2026, 12, 15, 10, 0);
      final place = SavedPlace(
        id: 'p1',
        name: '  Temple of the Tooth  ',
        location: '  Kandy  ',
        category: 'Historical Site',
        notes: '  Dress modestly  ',
        isVisited: true,
        createdAt: now,
        updatedAt: now,
      );

      final map = place.toFirestore();
      expect(map['name'], 'Temple of the Tooth');
      expect(map['location'], 'Kandy');
      expect(map['category'], 'Historical Site');
      expect(map['notes'], 'Dress modestly');
      expect(map['isVisited'], isTrue);
      expect(map['createdAt'], isA<Timestamp>());
    });
  });

  group('SavedPlacesProvider', () {
    late FakeSavedPlacesRepository repository;
    late SavedPlacesProvider provider;

    setUp(() {
      repository = FakeSavedPlacesRepository();
      provider = SavedPlacesProvider(repository: repository);
    });

    tearDown(() {
      provider.dispose();
      repository.dispose();
    });

    test('tracks counts, search query, and category filtering', () async {
      await provider.addPlace(
        name: 'Nine Arch Bridge',
        location: 'Ella',
        category: 'Attraction',
      );
      await provider.addPlace(
        name: 'Galle Fort',
        location: 'Galle',
        category: 'Historical Site',
        isVisited: true,
      );
      await Future<void>.delayed(Duration.zero);

      expect(provider.totalCount, 2);
      expect(provider.visitedCount, 1);
      expect(provider.unvisitedCount, 1);

      provider.setSearchQuery('ella');
      expect(provider.filteredPlaces.length, 1);
      expect(provider.filteredPlaces.first.name, 'Nine Arch Bridge');

      provider.setSearchQuery('');
      provider.setSelectedCategory('Historical Site');
      expect(provider.filteredPlaces.length, 1);
      expect(provider.filteredPlaces.first.name, 'Galle Fort');
    });

    test('surfaces errorMessage when repository mutation fails', () async {
      repository.shouldFail = true;

      await provider.addPlace(
        name: 'Sigiriya',
        location: 'Matale',
        category: 'Historical Site',
      );
      await Future<void>.delayed(Duration.zero);

      expect(provider.errorMessage, isNotNull);
    });
  });
}
