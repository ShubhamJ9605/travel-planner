# 🌍 Travel App

A comprehensive Flutter + Firebase travel application built with Clean Architecture and Riverpod state management.

## Features
- 🔐 **Authentication** — Email/password registration & login with Firebase Auth
- 🗺️ **Discover** — Browse featured & trending destinations with rich UI
- 📦 **Travel Packages** — Detailed packages with itinerary day tiles and pricing
- 📅 **Booking Engine** — Calendar date picker, traveler counter, confirmation
- ⭐ **Reviews** — Verified review cards with ratings
- 👤 **Profile** — Booking history, settings, and sign-out

## Tech Stack
| Layer | Technology |
|---|---|
| Frontend | Flutter (Dart) |
| State Management | Riverpod (StateNotifier + FutureProvider) |
| Navigation | GoRouter (with auth redirect guards) |
| Backend | Firebase (Auth, Firestore, Storage, FCM) |
| UI | Google Fonts (Poppins), flutter_animate, shimmer |
| Maps | google_maps_flutter |

## Getting Started

### 1. Prerequisites
- Flutter SDK 3.0+
- Firebase project created at [console.firebase.google.com](https://console.firebase.google.com)

### 2. Firebase Setup
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase — replaces lib/firebase_options.dart
flutterfire configure --project=YOUR_PROJECT_ID
```

### 3. Add Google Maps API Key

**Android** — `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data android:name="com.google.android.geo.API_KEY"
           android:value="YOUR_MAPS_API_KEY"/>
```

**iOS** — `ios/Runner/AppDelegate.swift`:
```swift
GMSServices.provideAPIKey("YOUR_MAPS_API_KEY")
```

### 4. Run
```bash
flutter pub get
flutter run
```

## Folder Structure
```
lib/
├── main.dart              # Entry point
├── app.dart               # Root widget
├── core/                  # Config, constants, errors, services
├── shared/                # Reusable widgets & providers
└── features/
    ├── auth/              # Login, Register
    ├── home/              # Dashboard
    ├── destinations/      # List + Detail
    ├── packages/          # Package Detail
    ├── bookings/          # Booking + Confirmation
    ├── reviews/           # Review cards
    └── profile/           # Profile + Settings
```

## Firestore Collections
- `/users/{uid}` — User profiles
- `/destinations/{id}` — Destination docs with nested reviews sub-collection
- `/packages/{id}` — Travel packages with itinerary arrays
- `/bookings/{id}` — Booking records

## Architecture
```
Presentation (Riverpod)
    ↓
Domain (UseCases / Entities)
    ↓
Data (Firestore / Firebase)
```
