import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/models/itinerary_item.dart';
import 'package:trippocket/providers/itinerary_provider.dart';
import 'package:trippocket/repositories/itinerary_repository.dart';

class _DelayedItineraryRepository implements ItineraryRepository {
  final StreamController<List<ItineraryItem>> _controller =
      StreamController<List<ItineraryItem>>.broadcast();
  final List<Completer<void>> pendingCompleters = [];
  final List<ItineraryItem> _items = [];

  @override
  Stream<List<ItineraryItem>> watchItems() => _controller.stream;

  @override
  Future<void> addItem(ItineraryItem item) {
    final completer = Completer<void>();
    pendingCompleters.add(completer);
    _items.add(item.copyWith(id: 'item-${pendingCompleters.length}'));
    _controller.add(List<ItineraryItem>.from(_items));
    return completer.future;
  }

  @override
  Future<void> updateItem(ItineraryItem item) => Completer<void>().future;

  @override
  Future<void> deleteItem(String itemId) => Completer<void>().future;

  @override
  Future<void> toggleComplete(String itemId, bool isCompleted) =>
      Completer<void>().future;

  void dispose() {
    _controller.close();
  }
}

void main() {
  test(
    'releases isSubmitting immediately while server acknowledgement is pending',
    () async {
      final repo = _DelayedItineraryRepository();
      final provider = ItineraryProvider(repository: repo);
      addTearDown(() {
        provider.dispose();
        repo.dispose();
      });

      final accepted = await provider.addItem(
        title: 'Offline Activity',
        location: 'Ella',
        scheduledAt: DateTime.now().add(const Duration(days: 1)),
        category: 'Adventure',
      );

      expect(accepted, isTrue);
      expect(provider.isSubmitting, isFalse);
      expect(provider.pendingMutations, 1);

      repo.pendingCompleters.first.complete();
      await Future<void>.delayed(Duration.zero);

      expect(provider.pendingMutations, 0);
      expect(provider.errorMessage, isNull);
    },
  );

  test(
    'supports multiple offline operations and surfaces async rejection',
    () async {
      final repo = _DelayedItineraryRepository();
      final provider = ItineraryProvider(repository: repo);
      addTearDown(() {
        provider.dispose();
        repo.dispose();
      });

      await provider.addItem(
        title: 'First',
        location: 'Kandy',
        scheduledAt: DateTime.now().add(const Duration(days: 1)),
        category: 'Other',
      );
      await provider.addItem(
        title: 'Second',
        location: 'Galle',
        scheduledAt: DateTime.now().add(const Duration(days: 2)),
        category: 'Other',
      );

      expect(provider.pendingMutations, 2);
      expect(provider.isSubmitting, isFalse);

      repo.pendingCompleters[0].complete();
      repo.pendingCompleters[1].completeError(Exception('Permission denied'));
      await Future<void>.delayed(Duration.zero);

      expect(provider.pendingMutations, 0);
      expect(provider.errorMessage, isNotNull);
    },
  );

  test('guards against provider disposal while write is pending', () async {
    final repo = _DelayedItineraryRepository();
    final provider = ItineraryProvider(repository: repo);

    await provider.addItem(
      title: 'Pending Before Logout',
      location: 'Colombo',
      scheduledAt: DateTime.now().add(const Duration(days: 1)),
      category: 'Other',
    );

    provider.dispose();
    repo.pendingCompleters.first.complete();
    await Future<void>.delayed(Duration.zero);

    repo.dispose();
  });
}
