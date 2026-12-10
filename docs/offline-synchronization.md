# TripPocket Offline Synchronization & Conflict Handling

## Architecture Overview

TripPocket uses Cloud Firestore's native persistent local cache on Android (`FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true)` in `lib/main.dart`). No secondary local database (such as SQLite) is used.

```mermaid
flowchart LR
    UI["Feature UI (Forms & Lists)"] -->|"1. Submit mutation"| Prov["Provider (_runMutation)"]
    Prov -->|"2. Release isSubmitting immediately"| UI
    Prov -->|"3. Increment pendingMutations"| Repo["Firestore Repository"]
    Repo -->|"4. Local cache write"| Cache["Firestore Persistent Cache"]
    Cache -->|"5. Snapshot (hasPendingWrites=true)"| Prov
    Cache -->|"6. Sync when online"| Server["Cloud Firestore Server"]
    Server -->|"7. Server Ack / Rejection"| Prov
    Server -->|"8. Snapshot (hasPendingWrites=false)"| Prov
```

## Online & Offline Data Flow

- **Cached Reads:** Repositories observe `users/{uid}/{collection}` using `.snapshots(includeMetadataChanges: true)`. When offline, Firestore serves previously cached documents from local disk.
- **Local Mutation Acceptance:** When the user creates, updates, deletes, or toggles a record offline, Firestore writes the mutation to the local cache immediately.
- **Non-Blocking Submission:** Providers increment `pendingMutations` and release `isSubmitting` immediately after dispatching the repository call, while continuing to monitor the returned `Future` via `.then(..., onError: ...)` (guarded by `_isDisposed`).
- **Pending Deletions:** Because a deleted document disappears from the local snapshot immediately, `pendingMutations > 0` ensures the collection's `SyncStatusIndicator` remains in `Pending sync` until the server acknowledges the deletion.
- **Asynchronous Rejection:** If the server rejects a queued write (e.g., due to security rules), Firestore rolls back the local cache and the provider's `onError` callback surfaces `errorMessage` to the UI.

## Conflict Resolution Policy

TripPocket relies on Cloud Firestore's default **server-side last-write-wins** behaviour:

- **Stable Document IDs:** Repositories generate or reuse stable document IDs before writing.
- **Timestamps:** `createdAt` is preserved on edits and `updatedAt` is refreshed on each mutation. Client timestamps are for display/sorting only and do not determine server conflict order.
- **Targeted Updates:** Completion and visited toggles use targeted `update({'isCompleted': ..., 'updatedAt': ...})` calls to minimize unnecessary field overwrites.
- **Limitations:** Simultaneous offline edits to the same document from two devices will result in the last server-received write overwriting earlier values. If one device deletes a document while another updates it offline, the update may fail or recreate the document depending on server arrival order.

## Manual Android Runtime Verification Plan

All scenarios below are currently **NOT TESTED** at runtime:

1. Initial online login and data loading — **NOT TESTED**
2. Cached reads after disconnecting network — **NOT TESTED**
3. Offline record creation across all four modules — **NOT TESTED**
4. Offline record editing — **NOT TESTED**
5. Offline record deletion and `Pending sync` badge — **NOT TESTED**
6. Offline checklist and itinerary completion toggles — **NOT TESTED**
7. Reconnection and pending-write server acknowledgement — **NOT TESTED**
8. Application restart while offline with an existing authenticated session — **NOT TESTED**
9. Simultaneous updates from two authenticated devices — **NOT TESTED**
10. Backend permission rejection and local rollback recovery — **NOT TESTED**
