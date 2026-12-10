import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:trippocket/core/sync/collection_snapshot.dart';
import 'package:trippocket/models/travel_expense.dart';

/// Contract for travel expense data access, injectable for testing.
abstract class ExpenseRepository {
  Stream<CollectionSnapshot<TravelExpense>> watchExpenses();
  Future<void> addExpense(TravelExpense expense);
  Future<void> updateExpense(TravelExpense expense);
  Future<void> deleteExpense(String expenseId);
}

/// Cloud Firestore implementation scoped to `users/{uid}/expenses`.
class FirestoreExpenseRepository implements ExpenseRepository {
  FirestoreExpenseRepository({
    required String uid,
    FirebaseFirestore? firestore,
  }) : _collection = (firestore ?? FirebaseFirestore.instance)
           .collection('users')
           .doc(uid)
           .collection('expenses');

  final CollectionReference<Map<String, dynamic>> _collection;

  @override
  Stream<CollectionSnapshot<TravelExpense>> watchExpenses() {
    return _collection
        .orderBy('expenseDate', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => CollectionSnapshot<TravelExpense>(
            items: snapshot.docs
                .map((doc) => TravelExpense.fromFirestore(doc))
                .toList(),
            isFromCache: snapshot.metadata.isFromCache,
            hasPendingWrites: snapshot.metadata.hasPendingWrites,
          ),
        );
  }

  @override
  Future<void> addExpense(TravelExpense expense) async {
    final docRef = expense.id.isEmpty
        ? _collection.doc()
        : _collection.doc(expense.id);
    await docRef.set(expense.copyWith(id: docRef.id).toFirestore());
  }

  @override
  Future<void> updateExpense(TravelExpense expense) async {
    await _collection.doc(expense.id).update(expense.toFirestore());
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    await _collection.doc(expenseId).delete();
  }
}
