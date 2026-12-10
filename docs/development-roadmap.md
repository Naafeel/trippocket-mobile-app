# TripPocket Development Roadmap

This document tracks the planned development milestones for **TripPocket** (`CI6330` Coursework 2).

## Completed

- **Project Initialization & Identity:** Created the Flutter Android project (`com.naafeel.trippocket`) and configured TripPocket branding and Material 3 theme.
- **Firebase & Security Foundation:** Added Firebase dependencies, `google-services.json`, initialization bootstrap, and user-scoped `firestore.rules`.
- **Authentication & Architecture:** Implemented `AuthService`, `AuthProvider`, `AuthGate`, login/registration screens, and `MainShell` five-destination navigation.
- **Core Functional Screens:** Implemented Dashboard, Itinerary Planner (with custom `ItineraryTimeline`), Saved Places (with search/category filters), Travel Expenses (in LKR with custom `SpendingBreakdown`), and Travel Checklist (with custom `TravelReadinessIndicator`).

## Pending Verification & Release

1. **Runtime & Offline Verification:** Verify live Firebase Authentication, Cloud Firestore CRUD, and offline persistent cache synchronization on the Android emulator.
2. **Android Release Preparation:** Finalize app icons, signing configuration, and release build checks.
3. **Documentation:** Finalize technical documentation and coursework evidence.
