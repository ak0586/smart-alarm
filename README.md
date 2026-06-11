# Smart Alarm ⏰

A production-grade, highly polished, offline-first alarm clock application built with **Flutter**, **Riverpod**, and **Firebase**.

Designed with clean architecture, premium UI/UX aesthetics (glassmorphic dark/light themes, custom animations), and a resilient offline sync engine.

---

## Key Features

- **Offline-First Synchronization**: Fully functional offline. Alarms are saved locally to Hive and queued for Firestore synchronization. Once the network is restored, updates are automatically drained and reconciled.
- **Robust Local Notifications**: Highly accurate alarms scheduled using native Android AlarmManager / iOS APNs integrations via `flutter_local_notifications` and timezone-aware scheduling.
- **Social & Local Authentication**: Secure login, registration, password recovery flow.
- **Stunning Design System**: Indigo & Violet visual aesthetic with glassmorphic cards, custom spring-physics micro-animations, and full support for dynamic light and dark modes.
- **Detailed Alarm Insights**: View statistics on total and active alarms, weekly schedule heatmaps, and precise calculations of time remaining until the next active alarm.

---

## Tech Stack & Architecture

- **Core Framework**: Flutter (Material 3)
- **Architecture**: Feature-First Clean Architecture (Presentation, Domain, Data layers per feature)
- **State Management**: Riverpod 2.x (plain Providers and StateNotifiers - no code gen)
- **Local Storage**: Hive (with explicit type safety)
- **Database**: Firebase Auth & Cloud Firestore
- **Networking & Sensors**: Connectivity Plus for seamless connection tracking
- **Animations**: Flutter Animate

---

## Directory Structure

```text
lib/
├── app/
│   ├── constants/       # App strings and configuration constants
│   ├── router/          # GoRouter configuration & guards
│   └── theme/           # Color palettes, typography & ThemeData
├── core/
│   ├── errors/          # Custom AppExceptions and Failure mappings
│   ├── services/        # Notification, Hive, and Connectivity services
│   ├── utils/           # Time calculation and validation utilities
│   └── widgets/         # Reusable buttons, fields, and loaders
└── features/
    ├── alarms/          # Domain, Data, & Presentation layers for Alarms
    ├── auth/            # Domain, Data, & Presentation layers for Authentication
    └── settings/        # Domain, Data, & Presentation layers for Preferences
```

---

## Documentation Index

We have written dedicated guides covering every facet of this application:

1. 📘 **[ARCHITECTURE.md](file:///d:/Flutter%20Apps/smart-alarm/ARCHITECTURE.md)** — Architectural principles, data-flow diagrams, and offline synchronization strategy.
2. 🛠️ **[FIREBASE_SETUP.md](file:///d:/Flutter%20Apps/smart-alarm/FIREBASE_SETUP.md)** — Configuration guides for setting up Firebase Auth, Firestore security rules, and Firestore indexes.
3. 🗄️ **[API_AND_DATABASE.md](file:///d:/Flutter%20Apps/smart-alarm/API_AND_DATABASE.md)** — JSON serialization schemas, Firestore collection layouts, and local storage formats.
4. 🧪 **[TESTING.md](file:///d:/Flutter%20Apps/smart-alarm/TESTING.md)** — Overview of automated unit, widget, and integration testing strategies.
5. 📄 **[CONTRIBUTING.md](file:///d:/Flutter%20Apps/smart-alarm/CONTRIBUTING.md)** — Code style guidelines, branch strategies, and pull request checklist.
6. 📝 **[CHANGELOG.md](file:///d:/Flutter%20Apps/smart-alarm/CHANGELOG.md)** — Project version history and upcoming milestones.

---

## Getting Started

### Prerequisites

- Flutter SDK `^3.38.5` (compatible with Dart `^3.0.0`)
- Android Studio / VS Code
- A Firebase Project (with Android application registered)

### Setup Steps

1. **Clone the Repository**
   ```bash
   git clone https://github.com/your-username/smart-alarm.git
   cd smart-alarm
   ```

2. **Add Firebase Credentials**
   Place your `google-services.json` in `android/app/google-services.json`.

3. **Install Dependencies**
   ```bash
   flutter pub get
   ```

4. **Verify Lints & Code Health**
   ```bash
   flutter analyze
   ```

5. **Run the Application**
   ```bash
   flutter run
   ```
