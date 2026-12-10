# TripPocket

TripPocket is a Flutter Android mobile application developed for **CI6330 Mobile Application Development (Coursework 2)** at Kingston University / ESOFT.

- **Student:** Mohamed Munavver Mohamed Naafeel (`K2635857`)
- **Domain:** Travel and Tourism
- **Target Platform:** Android (`com.naafeel.trippocket`)

## Problem Statement

Travelers often rely on scattered notes, spreadsheets, and disconnected apps to manage trip itineraries, saved places, travel budgets, and packing checklists. Without a unified, offline-capable mobile tool, trip details become difficult to access and update while on the move.

## Proposed Solution

TripPocket consolidates essential travel planning tools into a single Android application with planned cloud persistence and offline support:

- **Dashboard:** Overview of upcoming trips, quick summaries, and navigation to core modules.
- **Itinerary Planner:** Day-by-day schedule management for activities, transport, and accommodations.
- **Saved Places:** Curated list of destinations, landmarks, and points of interest with notes.
- **Travel Expenses:** Trip budget tracking and expense categorization.
- **Travel Checklist:** Packing and pre-departure task management.

*(Authentication screens for sign-in and registration are planned separately and do not count toward the five core functional screens.)*

## Planned Technology Stack

- **Framework:** Flutter (Dart)
- **State Management:** Provider *(planned)*
- **Backend & Database:** Firebase Cloud Firestore *(planned)*
- **Authentication:** Firebase Email/Password Authentication *(planned)*
- **Offline Storage:** Firestore persistent local cache *(planned)*

## Development Environment Requirements

- Flutter SDK `3.47.7` (stable)
- Dart SDK `3.13.5`
- Android SDK (API 37) & Android Studio
- Java JDK `25.0.2`
- Git `2.47.1`

## Basic Project Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/Naafeel/trippocket-mobile-app.git
   cd trippocket-mobile-app
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```

## Current Development Status

- **Completed:** Flutter Android project initialization, Firebase integration (`trippocket-k2635857`), Material 3 theme, five-destination navigation shell, Firebase Email/Password authentication, and all five core functional screens (Dashboard, Itinerary Planner with custom timeline, Saved Places with search/filtering, Travel Expenses in LKR with custom spending breakdown, and Travel Checklist with custom readiness indicator), verified with 33 automated unit and widget tests using injectable fake repositories.
- **Pending:** Live Android emulator runtime verification, offline persistent cache testing, and release preparation. See [docs/development-roadmap.md](docs/development-roadmap.md) for details.
