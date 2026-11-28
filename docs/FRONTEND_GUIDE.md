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

- `/choose-type` -> `UsersChoseTypeScreen`
- `/login` -> `LoginScreen`
- `/signup` and `/register` -> `RegisterScreen`
- `/home` -> `HomeScreen`
- `/charity-dashboard` -> `CharityDashboard`
- `/zakat-dashboard` -> `ZakatDashboard`

**IMPLEMENTED:** Splash → onboarding → `UsersChoseTypeScreen` → login.
Login reads the signed-in user's `roles` from `users/{uid}` and requires the
selected type to be present in that profile. A `charity` role routes to the
charity dashboard, `zakat_committee` to the zakat dashboard, and other saved
roles to `/home`. A type mismatch or profile-read error stays on login and is
shown to the user. This flow does not write or change roles.

Role assignment is **IN_PROGRESS**: `AuthService` contains a registration
profile write, but the checked-in Firestore rules deny client profile creation
and role updates. Assigning organization roles must use trusted provisioning;
the login selection is not authorization. Home signs out and clears the stack
to `/login`. There is no root auth redirect. Firestore permission enforcement
remains **NOT_DEFINED** beyond the checked-in rules, which are not evidence of
deployed production rules.

**IN_PROGRESS — Organization registration:** Charity and zakat login screens
open the shared `EntityRegisterScreen` with the selected organization icon.
The screen validates its fields locally, but does not create an Auth account or
submit an organization application. A trusted registration flow is not wired
to this screen.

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
