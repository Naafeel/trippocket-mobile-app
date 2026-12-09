# TripPocket Firestore Data Structure & Security Foundation

## Proposed Collection Structure

All user data is scoped under the authenticated user's `uid`:

- `users/{uid}` — User profile document.
- `users/{uid}/itinerary/{itemId}` — Trip itinerary items (activities, transport, accommodations).
- `users/{uid}/places/{placeId}` — Saved places and points of interest.
- `users/{uid}/expenses/{expenseId}` — Travel expense records.
- `users/{uid}/checklist/{itemId}` — Packing and pre-departure checklist items.

The **Dashboard** screen will derive its summary data directly from these feature collections rather than maintaining a redundant dashboard collection.

## Security Model

The security rules in [firestore.rules](../firestore.rules) (`rules_version = '2'`) enforce:

1. **Authentication required:** `request.auth != null` must be true for every operation.
2. **Owner-only access:** `request.auth.uid == uid` ensures a user can only read or write documents under their own `users/{uid}` path.
3. **Explicit collection allowlist:** Only `users/{uid}` and the four subcollections (`itinerary`, `places`, `expenses`, `checklist`) are authorized.
4. **Default deny:** Any unspecified collection or path is explicitly denied (`allow read, write: if false`).

> **Note:** Field-level schema and type validation will be added to `firestore.rules` when the feature data models are implemented.

## Planned Offline Persistence

TripPocket plans to use Cloud Firestore's built-in persistent local cache on Android:

- **Persistent cached reads:** Previously fetched documents remain readable offline.
- **Locally queued writes:** Offline creates, updates, and deletes are queued locally.
- **Automatic synchronization:** Queued writes sync automatically when connectivity returns.
- **Stable document IDs & snapshot metadata:** Used to support cache/pending-write indicators.
- **Conflict resolution:** Document-level last-write-wins behaviour, with visible error handling if a write is rejected by security rules.

*(Offline persistence and synchronization are planned behaviours and have not yet been implemented or runtime-tested.)*
