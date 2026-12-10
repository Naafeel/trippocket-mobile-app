import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/models/itinerary_item.dart';
import 'package:trippocket/providers/itinerary_provider.dart';
import 'package:trippocket/repositories/itinerary_repository.dart';

class FakeItineraryRepository implements ItineraryRepository {
  final StreamController<CollectionSnapshot<ItineraryItem>> _controller =
      StreamController<CollectionSnapshot<ItineraryItem>>.broadcast();
  final List<ItineraryItem> _items = [];
  bool shouldFail = false;
  int _nextId = 1;

  @override
  Stream<CollectionSnapshot<ItineraryItem>> watchItems() => _controller.stream;

  void emitCurrent({bool isFromCache = false, bool hasPendingWrites = false}) {
    _controller.add(
      CollectionSnapshot<ItineraryItem>(
        items: List<ItineraryItem>.from(_items),
        isFromCache: isFromCache,
        hasPendingWrites: hasPendingWrites,
      ),
    );
  }

  @override
  Future<void> addItem(ItineraryItem item) async {
    if (shouldFail) throw Exception('Write failed');
    final id = item.id.isEmpty ? 'item-${_nextId++}' : item.id;
    _items.add(item.copyWith(id: id));
    emitCurrent();
  }

  @override
  Future<void> updateItem(ItineraryItem item) async {
    if (shouldFail) throw Exception('Update failed');
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      _items[index] = item;
      emitCurrent();
    }
  }

  @override
  Future<void> deleteItem(String itemId) async {
    if (shouldFail) throw Exception('Delete failed');
    _items.removeWhere((e) => e.id == itemId);
    emitCurrent();
  }

  @override
  Future<void> toggleComplete(String itemId, bool isCompleted) async {
    if (shouldFail) throw Exception('Toggle failed');
    final index = _items.indexWhere((e) => e.id == itemId);
    if (index != -1) {
      _items[index] = _items[index].copyWith(isCompleted: isCompleted);
      emitCurrent();
    }
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('ItineraryItem', () {
    test('toFirestore serializes fields with Timestamp', () {
      final now = DateTime(2026, 12, 15, 9, 30);
      final item = ItineraryItem(
        id: 'abc',
        title: '  Visit Sigiriya  ',
        location: '  Matale  ',
        scheduledAt: now,
        category: 'Sightseeing',
        notes: '  Bring water  ',
        isCompleted: false,
        createdAt: now,
        updatedAt: now,
      );

      final map = item.toFirestore();
      expect(map['title'], 'Visit Sigiriya');
      expect(map['location'], 'Matale');
      expect(map['scheduledAt'], isA<Timestamp>());
      expect(map['category'], 'Sightseeing');
      expect(map['notes'], 'Bring water');
      expect(map['isCompleted'], isFalse);
    });
  });

  group('ItineraryProvider', () {
    late FakeItineraryRepository repository;
    late ItineraryProvider provider;

    setUp(() {
      repository = FakeItineraryRepository();
      provider = ItineraryProvider(repository: repository);
    });

    tearDown(() {
      provider.dispose();
      repository.dispose();
    });

    test(
      'sorts items chronologically and tracks upcoming/completed counts',
      () async {
        final later = DateTime.now().add(const Duration(days: 3));
        final sooner = DateTime.now().add(const Duration(days: 1));

        await provider.addItem(
          title: 'Train to Ella',
          location: 'Kandy Station',
          scheduledAt: later,
          category: 'Transport',
        );
        await provider.addItem(
          title: 'Temple Visit',
          location: 'Kandy',
          scheduledAt: sooner,
          category: 'Sightseeing',
        );
        await Future<void>.delayed(Duration.zero);

        expect(provider.items.length, 2);
        expect(provider.items.first.title, 'Temple Visit');
        expect(provider.upcomingCount, 2);
        expect(provider.completedCount, 0);
        expect(provider.nextUpcomingItem?.title, 'Temple Visit');

        await provider.toggleComplete(provider.items.first);
        await Future<void>.delayed(Duration.zero);

        expect(provider.upcomingCount, 1);
        expect(provider.completedCount, 1);
        expect(provider.nextUpcomingItem?.title, 'Train to Ella');
      },
    );

    test('surfaces errorMessage when repository mutation fails', () async {
      repository.shouldFail = true;

      await provider.addItem(
        title: 'Check-in',
        location: 'Colombo',
        scheduledAt: DateTime.now().add(const Duration(days: 1)),
        category: 'Accommodation',
      );
      await Future<void>.delayed(Duration.zero);

      expect(provider.errorMessage, isNotNull);
    });
  });
}
