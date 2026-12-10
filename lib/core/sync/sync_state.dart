/// Synchronization state for a Firestore-backed collection or dashboard.
enum SyncStatus { loading, cached, pending, synced, error }

/// Resolves [SyncStatus] from loading, error, pending mutation, and cache flags.
SyncStatus resolveSyncStatus({
  required bool isLoading,
  required String? errorMessage,
  required int pendingMutations,
  required bool hasPendingWrites,
  required bool isFromCache,
}) {
  if (errorMessage != null) return SyncStatus.error;
  if (isLoading) return SyncStatus.loading;
  if (pendingMutations > 0 || hasPendingWrites) return SyncStatus.pending;
  if (isFromCache) return SyncStatus.cached;
  return SyncStatus.synced;
}
