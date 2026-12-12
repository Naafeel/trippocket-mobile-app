# TripPocket Development Roadmap

This document tracks the development milestones for **TripPocket** (`CI6330` Coursework 2, `v1.0.0+1`).

## Completed (v1.0.0)

- **Project Initialization & Identity:** Created the Flutter Android project (`com.naafeel.trippocket`) and configured TripPocket branding and Material 3 navy/teal theme.
- **Firebase & Security Foundation:** Integrated Firebase Core, Auth, and Cloud Firestore (`trippocket-k2635857`), initialization bootstrap, and user-scoped `firestore.rules`.
- **Authentication & Architecture:** Implemented `AuthService`, `AuthProvider`, `AuthGate`, login/registration screens, and `MainShell` five-destination navigation.
- **Core Functional Screens:** Implemented Dashboard, Itinerary Planner (`ItineraryTimeline`), Saved Places, Travel Expenses (`SpendingBreakdown`), and Travel Checklist (`TravelReadinessIndicator`).
- **Offline Persistence & Sync:** Enabled Firestore persistent cache, non-blocking write dispatch, `CollectionSnapshot` metadata preservation, and `SyncStatusIndicator`.
- **Signed Release & Acceptance:** Built and verified the signed release APK (`TripPocket-v1.0.0-release.apk`) and completed physical Android device acceptance testing.
