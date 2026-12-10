import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/models/itinerary_item.dart';

/// Contract for itinerary data access, injectable for testing.
abstract class ItineraryRepository {
  Stream<CollectionSnapshot<ItineraryItem>> watchItems();
  Future<void> addItem(ItineraryItem item);
  Future<void> updateItem(ItineraryItem item);
  Future<void> deleteItem(String itemId);
  Future<void> toggleComplete(String itemId, bool isCompleted);
}

/// Cloud Firestore implementation scoped to `users/{uid}/itinerary`.
class FirestoreItineraryRepository implements ItineraryRepository {
  FirestoreItineraryRepository({
    required String uid,
    FirebaseFirestore? firestore,
  }) : _collection = (firestore ?? FirebaseFirestore.instance)
           .collection('users')
           .doc(uid)
           .collection('itinerary');

  final CollectionReference<Map<String, dynamic>> _collection;

  @override
  Stream<CollectionSnapshot<ItineraryItem>> watchItems() {
    return _collection
        .orderBy('scheduledAt')
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => CollectionSnapshot<ItineraryItem>(
            items: snapshot.docs
                .map((doc) => ItineraryItem.fromFirestore(doc))
                .toList(),
            isFromCache: snapshot.metadata.isFromCache,
            hasPendingWrites: snapshot.metadata.hasPendingWrites,
          ),
        );
  }

  @override
  Future<void> addItem(ItineraryItem item) async {
    final docRef = item.id.isEmpty
        ? _collection.doc()
        : _collection.doc(item.id);
    await docRef.set(item.copyWith(id: docRef.id).toFirestore());
  }

  @override
  Future<void> updateItem(ItineraryItem item) async {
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
