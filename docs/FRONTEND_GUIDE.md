# Frontend Guide

## Structure

```text
lib/
  main.dart
  screens/auth/                 Login, registration, auth widgets
  screens/home/user/            HomeScreen
  screens/devices/              Placeholder files; no implemented device UI
  screens/entities/             (not present; entity UI is not confirmed)
  screens/profile/              Placeholder profile files
  screens/requests/             Placeholder request files
  screens/on_boarding_screen/   Onboarding components
  screens/core/                 Constants, colors, sizes, typography, utilities
  widgets/                      Placeholder shared/device/request widgets
  models/                       Typed Firestore models and placeholders
  services/                     Firebase service classes
```

The non-empty screen inventory includes splash, onboarding, auth, home, and a
test screen. Device, profile, request, and chat screen paths are currently
zero-byte placeholders or deleted in the worktree. Route registration covers
only login, signup/register, and home; other screens are not wired in
`main.dart`.

## UI and state

State is local widget state (`StatefulWidget`, `setState`, controllers, and
`Form` validation). No Bloc, Provider, Riverpod, or equivalent dependency is
present. Services return `Future`, `Stream`, typed models, or maps; screens
decide how to present the result. A global loading/error state convention is
**IN_PROGRESS**.

## Navigation

Named routes in `lib/main.dart`:

- `/login` -> `LoginScreen`
- `/signup` and `/register` -> `RegisterScreen`
- `/home` -> `HomeScreen`
- `/charity-dashboard` -> `CharityDashboard`
- `/zakat-dashboard` -> `ZakatDashboard`

**IMPLEMENTED:** On login, the app reads the signed-in user's `roles` from
`users/{uid}` and replaces the current route with the charity or zakat
dashboard for those roles; other roles continue to `/home`. Registration
routes directly according to the selected role after the profile is saved.
Home signs out and clears the stack to `/login`. There is no root auth redirect.
This client-side routing is for navigation only and does not provide
authorization; Firestore permissions remain **NOT_DEFINED**.

## Design system and RTL

Use `AppColors`, `AppTypography`, and `AppSizes` under
`lib/screens/core/theme/`. The palette is burgundy/beige, the default app font
is Cairo, and Inter is bundled for English. `HomeScreen` explicitly wraps its
content in `Directionality(textDirection: TextDirection.rtl)`. Full-app
localization and RTL coverage are **IN_PROGRESS/NOT_DEFINED**; preserve RTL
when adding Arabic screens and test mixed Arabic/English content.

## Models and Firebase integration

Implemented screens should call an existing service rather than constructing
Firestore queries. Use `fromJson`/`toJson` and the timestamp helpers in
`lib/models/firestore_model_helpers.dart`. Do not assume every model has an
active collection; see [DATABASE_AND_API.md](DATABASE_AND_API.md).

## Error, loading, and empty states

**IMPLEMENTED:** `AuthService` owns authentication error translations and
authentication form-validation messages; login and registration screens
display the messages returned by the service. Other services still use a
mixture of rethrowing, `Exception` strings, and `Error.throwWithStackTrace`.
New code should preserve the user-facing distinction between unauthenticated,
not found, permission denied, validation, and internal failures without
exposing sensitive details. Loading widgets exist, but complete state coverage
for every screen is **IN_PROGRESS**.

## Conventions

Use PascalCase types, camelCase Dart identifiers, and snake_case Firestore
fields where the existing schema uses them. Keep controllers disposed, use
`const` where possible, and keep widgets focused. Do not add a state-management
package or a new navigation architecture without approval.
