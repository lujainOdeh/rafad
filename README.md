# Rafad (رَفد)

Rafad is a Flutter application with a Firebase-backed client architecture.
The current codebase contains working authentication screens, a user home
screen, Firestore service classes, and a mixture of implemented and
placeholder model/UI files. It is an active implementation rather than a
finished product.

## Stack

- Flutter and Dart (SDK constraint `^3.13.4`)
- Firebase Core `^4.15.0`
- Firebase Authentication `^6.7.1`
- Cloud Firestore `^6.10.0`
- `dropdown_button2`
- Cairo and Inter font assets

Firebase Storage and a custom backend are not implemented in this repository.
The `functions/` directory contains TypeScript Firebase Functions for
authenticated donation creation and device-offer review, plus automatic
publication of approved inventory items and idempotent notifications to device
owners on status changes.

## Repository map

```text
lib/
  main.dart                 Application entry point and named routes
  firebase/                 Generated Firebase options and helper
  screens/                  Screens, theme, validators, and auth widgets
  widgets/                  Shared UI widgets (some are placeholders)
  models/                   Firestore/domain serialization models (some are placeholders)
  services/                 Auth and Firestore service classes
  database_tester.dart      Manual Firestore/security/transaction checks
assets/                     Logos, onboarding images, and fonts
docs/                       Maintainer and AI documentation
firebase.json               FlutterFire project mapping and Functions config
functions/                   TypeScript Firebase callable Functions
```

## Firebase

`lib/main.dart` calls `Firebase.initializeApp` with
`DefaultFirebaseOptions.currentPlatform`. The configured project ID is
`aoun-7cbc5`; supported generated options cover web, Android, iOS, macOS, and
Windows. Linux deliberately throws `UnsupportedError`.

Runtime services use Firebase Authentication and Cloud Firestore. No Storage
API, Cloud Function, Firestore Rules, or Storage Rules file is present in the
repository; their production status must be verified in the Firebase project
before deployment.

## Setup and run

1. Install Flutter with a Dart SDK satisfying `pubspec.yaml`.
2. From the repository root, run `flutter pub get`.
3. Ensure a supported Flutter target and the matching Firebase platform
   configuration are available.
4. Run `flutter run`.
5. For static validation, run `flutter analyze`; run `flutter test` when tests
   exist.

The default `MaterialApp.home` is `SplashScreen`. The first-use flow is
splash → onboarding → account-type selection → login. After login, the saved
role in `users/{uid}.roles` determines whether the user sees the home screen,
zakat dashboard, or charity dashboard. The selected type is checked against
the saved role and is not written during login. Named routes include
`/choose-type`, `/login`, `/signup`, `/register`, `/home`,
`/charity-dashboard`, and `/zakat-dashboard`. The current worktree imports
`lib/screens/home/user/home_screen.dart`; the older
`lib/screens/home/home_screen.dart` path is deleted in the current Git
working tree. Chat screen files are also deleted in the current worktree.

## Tests

The repository contains widget tests for the default Flutter shell, splash,
and onboarding screens, plus lightweight Firebase initialization and service
structure tests under `test/`. The service tests do not perform authenticated
Firestore CRUD or Security Rules emulator verification.

Current baseline: `flutter analyze` completes with informational lint
findings. `flutter test` currently fails in the existing counter smoke test
(`test/widget_test.dart`) and splash text assertion
(`test/splash_screen_test.dart`); these tests are out of sync with the current
application and were not changed during this analysis.

## Documentation

- [AI instructions](AGENTS.md)
- [Project overview](docs/PROJECT_OVERVIEW.md)
- [System architecture](docs/SYSTEM_ARCHITECTURE.md)
- [Frontend guide](docs/FRONTEND_GUIDE.md)
- [Backend guide](docs/BACKEND_GUIDE.md)
- [Database and Firebase operations](docs/DATABASE_AND_API.md)
- [Development rules](docs/DEVELOPMENT_RULES.md)
