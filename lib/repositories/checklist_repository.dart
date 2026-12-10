import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/models/checklist_item.dart';

/// Contract for checklist data access, injectable for testing.
abstract class ChecklistRepository {
  Stream<CollectionSnapshot<ChecklistItem>> watchItems();
  Future<void> addItem(ChecklistItem item);
  Future<void> updateItem(ChecklistItem item);
  Future<void> deleteItem(String itemId);
  Future<void> toggleComplete(String itemId, bool isCompleted);
}

/// Cloud Firestore implementation scoped to `users/{uid}/checklist`.
class FirestoreChecklistRepository implements ChecklistRepository {
  FirestoreChecklistRepository({
    required String uid,
    FirebaseFirestore? firestore,
  }) : _collection = (firestore ?? FirebaseFirestore.instance)
           .collection('users')
           .doc(uid)
           .collection('checklist');

  final CollectionReference<Map<String, dynamic>> _collection;

  @override
  Stream<CollectionSnapshot<ChecklistItem>> watchItems() {
    return _collection
        .orderBy('createdAt')
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => CollectionSnapshot<ChecklistItem>(
            items: snapshot.docs
                .map((doc) => ChecklistItem.fromFirestore(doc))
                .toList(),
            isFromCache: snapshot.metadata.isFromCache,
            hasPendingWrites: snapshot.metadata.hasPendingWrites,
          ),
        );
  }

  @override
  Future<void> addItem(ChecklistItem item) async {
    final docRef = item.id.isEmpty
        ? _collection.doc()
        : _collection.doc(item.id);
    await docRef.set(item.copyWith(id: docRef.id).toFirestore());
  }

  @override
  Future<void> updateItem(ChecklistItem item) async {
    await _collection.doc(item.id).update(item.toFirestore());
  }

  @override
  Future<void> deleteItem(String itemId) async {
    await _collection.doc(itemId).delete();
  }

  @override
  Future<void> toggleComplete(String itemId, bool isCompleted) async {
    await _collection.doc(itemId).update({
      'isCompleted': isCompleted,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
