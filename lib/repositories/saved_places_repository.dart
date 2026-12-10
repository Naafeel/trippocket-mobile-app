import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:trippocket/models/saved_place.dart';

/// Contract for saved places data access, injectable for testing.
abstract class SavedPlacesRepository {
  Stream<List<SavedPlace>> watchPlaces();
  Future<void> addPlace(SavedPlace place);
  Future<void> updatePlace(SavedPlace place);
  Future<void> deletePlace(String placeId);
  Future<void> toggleVisited(String placeId, bool isVisited);
}

/// Cloud Firestore implementation scoped to `users/{uid}/places`.
class FirestoreSavedPlacesRepository implements SavedPlacesRepository {
  FirestoreSavedPlacesRepository({
    required String uid,
    FirebaseFirestore? firestore,
  }) : _collection = (firestore ?? FirebaseFirestore.instance)
           .collection('users')
           .doc(uid)
           .collection('places');

  final CollectionReference<Map<String, dynamic>> _collection;

  @override
  Stream<List<SavedPlace>> watchPlaces() {
    return _collection
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SavedPlace.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Future<void> addPlace(SavedPlace place) async {
    final docRef = place.id.isEmpty
        ? _collection.doc()
        : _collection.doc(place.id);
    await docRef.set(place.copyWith(id: docRef.id).toFirestore());
  }

  @override
  Future<void> updatePlace(SavedPlace place) async {
    await _collection.doc(place.id).update(place.toFirestore());
  }

  @override
  Future<void> deletePlace(String placeId) async {
    await _collection.doc(placeId).delete();
  }

  @override
  Future<void> toggleVisited(String placeId, bool isVisited) async {
    await _collection.doc(placeId).update({
      'isVisited': isVisited,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
