# TripPocket Development Roadmap

This document tracks the planned development milestones for **TripPocket** (`CI6330` Coursework 2).

## Completed

- **Project Initialization:** Created the Flutter Android project (`com.naafeel.trippocket`) at the repository root, verified `flutter analyze` and `flutter test`, and established progressive Git commits on `main`.

## Planned Milestones

1. **Application Identity & Configuration:** Configure Android display name, namespace, `pubspec.yaml` metadata, Material app title, and `.gitignore` hygiene.
2. **Firebase Integration:** Connect the app to the existing Firebase project (`trippocket-k2635857`) using FlutterFire CLI and add core Firebase dependencies.
3. **Application Architecture:** Set up folder structure, Provider state management, theme, and routing.
4. **Authentication:** Implement Firebase Email/Password sign-in, registration, and auth state handling.
5. **Dashboard:** Build the main overview screen summarizing active trips and quick actions.
6. **Itinerary Management:** Implement CRUD operations for trip schedules and daily activities.
7. **Saved Places:** Implement CRUD operations for bookmarked destinations and points of interest.
8. **Expense Management:** Implement trip expense logging, categories, and budget summaries.
9. **Packing Checklist:** Implement interactive packing and pre-trip task checklists.
10. **Custom Widgets:** Extract reusable UI components for cards, forms, and status indicators.
11. **Offline Synchronization:** Enable and verify Firestore persistent cache for offline read/write support.
12. **Validation & Error Handling:** Add form validation, loading states, and user-friendly error feedback.
13. **Testing:** Expand unit and widget tests covering models, state, and key UI flows.
14. **Android Release Preparation:** Configure app icons, signing, and release build checks.
15. **Documentation:** Finalize technical documentation and coursework evidence.
