/// Type-safe wrapper for a collection's items and Firestore snapshot metadata.
class CollectionSnapshot<T> {
  const CollectionSnapshot({
    required this.items,
    this.isFromCache = false,
    this.hasPendingWrites = false,
  });

  final List<T> items;
  final bool isFromCache;
  final bool hasPendingWrites;
}
