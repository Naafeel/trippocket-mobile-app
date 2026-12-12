# TripPocket

TripPocket is a Flutter Android mobile application developed for **CI6330 Mobile Application Development (Coursework 2)** at Kingston University / ESOFT.

- **Student:** Mohamed Munavver Mohamed Naafeel (`K2635857`)
- **Domain:** Travel and Tourism
- **Target Platform:** Android (`com.naafeel.trippocket`)
- **Version:** `1.0.0+1`

## Features

TripPocket provides five core functional screens plus Firebase Email/Password authentication:

1. **Dashboard:** Personalized greeting, live summaries for itinerary, saved places, travel expenses (LKR), and packing checklist, quick-action navigation, and aggregated sync status.
2. **Itinerary Planner:** Day-by-day activity CRUD with a custom `ItineraryTimeline` widget, date/time pickers, and completion tracking.
3. **Saved Places:** Destination bookmarking CRUD with local search, category filtering, and visited/want-to-visit tracking.
4. **Travel Expenses:** LKR expense CRUD using integer minor units, category filters, and a custom `SpendingBreakdown` widget.
5. **Travel Checklist:** Packing and pre-departure task CRUD with category grouping, All/Pending/Completed filters, and a custom `TravelReadinessIndicator` (`CustomPainter`).

## Technology Stack & Architecture

- **Framework:** Flutter `3.47.7` (Dart `3.13.5`)
- **State Management:** `provider` (`ChangeNotifier` providers scoped to the authenticated `uid`)
- **Backend & Auth:** Firebase Authentication (Email/Password) & Cloud Firestore (`users/{uid}/...` with user-scoped security rules)
- **Offline Persistence:** Cloud Firestore persistent local cache (`Settings(persistenceEnabled: true)`) with non-blocking write dispatch and `SyncStatusIndicator` badges

## Installation & Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/Naafeel/trippocket-mobile-app.git
   cd trippocket-mobile-app
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis and automated tests:
   ```bash
   flutter analyze
   flutter test
   ```
4. Install the signed release APK (`TripPocket-v1.0.0-release.apk`) on an Android device, or build from source with `android/key.properties` configured.

## Known Limitations

- Firestore uses server-side last-write-wins conflict resolution; simultaneous offline edits to the same document from multiple devices will overwrite earlier values.
- Live Firebase operations require a valid `android/app/google-services.json` and network connectivity for initial authentication and server synchronization.
