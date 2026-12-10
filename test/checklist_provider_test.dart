import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/models/checklist_item.dart';
import 'package:trippocket/providers/checklist_provider.dart';
import 'package:trippocket/repositories/checklist_repository.dart';

class FakeChecklistRepository implements ChecklistRepository {
  final StreamController<CollectionSnapshot<ChecklistItem>> _controller =
      StreamController<CollectionSnapshot<ChecklistItem>>.broadcast();
  final List<ChecklistItem> _items = [];
  bool shouldFail = false;
  int _nextId = 1;

  @override
  Stream<CollectionSnapshot<ChecklistItem>> watchItems() => _controller.stream;

  void emitCurrent({bool isFromCache = false, bool hasPendingWrites = false}) {
    _controller.add(
      CollectionSnapshot<ChecklistItem>(
        items: List<ChecklistItem>.from(_items),
        isFromCache: isFromCache,
        hasPendingWrites: hasPendingWrites,
      ),
    );
  }

  @override
  Future<void> addItem(ChecklistItem item) async {
    if (shouldFail) throw Exception('Write failed');
    final id = item.id.isEmpty ? 'chk-${_nextId++}' : item.id;
    _items.add(item.copyWith(id: id));
    emitCurrent();
  }

  @override
  Future<void> updateItem(ChecklistItem item) async {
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
  group('ChecklistItem', () {
    test('toFirestore serializes fields with Timestamp', () {
      final now = DateTime(2026, 12, 15, 8, 0);
      final item = ChecklistItem(
        id: 'c1',
        title: '  Passport  ',
        category: 'Travel Documents',
        notes: '  Keep in carry-on  ',
        isCompleted: true,
        createdAt: now,
        updatedAt: now,
      );

      final map = item.toFirestore();
      expect(map['title'], 'Passport');
      expect(map['category'], 'Travel Documents');
      expect(map['notes'], 'Keep in carry-on');
      expect(map['isCompleted'], isTrue);
      expect(map['createdAt'], isA<Timestamp>());
    });
  });

  group('ChecklistProvider', () {
    late FakeChecklistRepository repository;
    late ChecklistProvider provider;

    setUp(() {
      repository = FakeChecklistRepository();
      provider = ChecklistProvider(repository: repository);
    });

    tearDown(() {
      provider.dispose();
      repository.dispose();
    });

    test('handles empty checklist without division-by-zero', () async {
      repository.emitCurrent();
      await Future<void>.delayed(Duration.zero);

      expect(provider.isLoading, isFalse);
      expect(provider.totalCount, 0);
      expect(provider.completedCount, 0);
      expect(provider.pendingCount, 0);
      expect(provider.completionPercentage, 0);
    });

    test('calculates completion percentage and filters items', () async {
      await provider.addItem(
        title: 'Passport',
        category: 'Travel Documents',
        isCompleted: true,
      );
      await provider.addItem(title: 'Power Bank', category: 'Electronics');
      await Future<void>.delayed(Duration.zero);

      expect(provider.totalCount, 2);
      expect(provider.completedCount, 1);
      expect(provider.pendingCount, 1);
      expect(provider.completionPercentage, 50);

      provider.setFilter(ChecklistFilter.pending);
      expect(provider.filteredItems.length, 1);
      expect(provider.filteredItems.first.title, 'Power Bank');
      expect(provider.completionPercentage, 50);

      provider.setFilter(ChecklistFilter.completed);
      expect(provider.filteredItems.length, 1);
      expect(provider.filteredItems.first.title, 'Passport');
    });
  });
}
