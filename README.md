# Rattha

**Learn fast. Remember forever.** Rattha is an offline-first spaced-repetition flashcard app for Android. Import a Markdown deck, review it with FSRS scheduling, and track local progress. Signing in is optional; Firebase is used only for accounts and social/leaderboard data. Decks and review history stay on the device.

## Features

- Import cards from Markdown files or pasted text and preview/fix them before saving.
- Study locally with FSRS scheduling, review ratings, hints, undo, and answer formatting.
- Organize decks and cards, set study preferences, and export/restore a local backup.
- Earn local XP, levels, streaks, and badges.
- Quick 5 minute Memory session.
- Optional Firebase Authentication, profiles, friends, reports/blocks, and leaderboards.
- Paper, Slate, Sepia, and System appearance options; bundled Nunito and JetBrains Mono fonts.

## Requirements

- Flutter stable and Dart `^3.14.2` (the project currently builds with Flutter 3.50.2).
- Android Studio/Android SDK for an Android build or device.
- Firebase project files for sign-in and online social features. Guest/local study can run without Firebase configuration.

## Setup

1. Install Flutter and verify the Android toolchain with `flutter doctor`.
2. From the repository root, fetch packages:

   ```sh
   flutter pub get
   ```

3. Configure Firebase when you want online features:
   - Register an Android app with application ID `com.example.rattha` in your Firebase project.
   - Enable the Firebase Authentication providers you intend to use (Email/Password and Google) and create a Cloud Firestore database.
   - Place the Firebase-provided `google-services.json` at `android/app/google-services.json`. It is intentionally ignored by Git; use your own Firebase project's file and never commit credentials.
   - `lib/firebase_options.dart` contains generated FlutterFire options for the configured project. If you use a different Firebase project, regenerate the app options with FlutterFire CLI and download the matching Android config file. Do not copy another project's credentials.
   - Deploy the repository's Firestore rules when you are ready to enable online access:

     ```sh
     firebase deploy --only firestore:rules
     ```

   Firebase initialization is best-effort: if it is missing or misconfigured, the app still starts in guest mode.

4. Run the app:

   ```sh
   flutter run
   ```

   For a local Android release build:

   ```sh
   flutter build apk --release
   ```

   The default debug signing key is suitable only for local testing, not distribution.

## Architecture

```text
lib/
├── app.dart, main.dart, app_router.dart
├── core/                 Shared theme, localization, database, router shell,
│                         reusable widgets, and Firebase bootstrap
├── di/                   Provider composition for local data implementations
└── features/<feature>/   Feature-first modules
    ├── domain/           Entities, repository contracts, use cases
    ├── data/             Drift/Firebase adapters and repository implementations
    └── presentation/     Screens, widgets, and Riverpod state
```

Dependencies follow `presentation → domain ← data`. Feature layers should not reach into another feature's `data/` or `presentation/`; `core/` must not depend on features. Drift/SQLite owns decks, cards, review history, and local progress. Firebase Auth and Firestore own account and optional social data only.

Run the architecture guard from the repository root:

```sh
dart run tool/check_architecture.dart
```

## Tests and checks

```sh
flutter analyze
flutter test
flutter test --coverage
flutter build apk --release
```

A 500-card host-side import benchmark is available with:

```sh
flutter test test/performance/import_500_benchmark_test.dart
dart run tool/benchmark_500_import.dart
```

The first command measures Markdown parsing, duplicate checking, and committing to an in-memory Drift database. The second isolates parser time. Neither replaces profile-mode measurement on a representative Android device.

## Known limitations

- Decks, cards, and review history are local-only; there is no cross-device deck sync.
- Cloze cards and Urdu/RTL interface support are not included.
- Leaderboard totals are client-published and are not independently verified; do not treat them as fraud-resistant scores.
- Offline leaderboard reads depend on Firestore's local cache; uncached online data cannot be fetched without a connection.
- Android device checks (airplane mode, reminders, backup/restore, process death, and profile-mode frame timing) must be completed on a real device or emulator before release.

## Draft legal documents

See [`docs/privacy_policy.md`](docs/privacy_policy.md) and [`docs/terms.md`](docs/terms.md). Both are drafts, not legal advice, and must be reviewed before publication.
Terms and Conditions have not been implemented yet
