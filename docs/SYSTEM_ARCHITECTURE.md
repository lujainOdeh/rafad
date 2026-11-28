# System Architecture

## Overview

Rafad is a client-centric Flutter application. `main.dart` initializes
Firebase, constructs `MaterialApp`, and exposes named routes. Screens call
service classes, which use Firebase SDK clients directly. Models convert
Firestore maps and timestamps to typed Dart objects.

```mermaid
flowchart TD
  UI[Flutter screens and widgets] --> S[lib/services]
  S --> A[Firebase Auth]
  S --> F[Cloud Firestore]
  M[lib/models] <--> S
  C[firebase_options.dart] --> A
  C --> F
  R[Firebase Rules] -.runtime authorization.-> A
  R -.runtime authorization.-> F
```

There is no repository layer, application-wide state-management package,
Storage client. The `functions/` directory contains the TypeScript callable
Function and Firestore trigger source for trusted donation and inventory
state transitions, plus idempotent device-owner notifications.

## Startup and authentication flow

```mermaid
sequenceDiagram
  participant App as main.dart
  participant Firebase as Firebase Core
  participant Screen as Onboarding/Type Choice/Login
  participant Auth as Firebase Auth
  participant DB as Firestore
  App->>Firebase: initializeApp(currentPlatform)
  App->>Screen: show SplashScreen then onboarding
  Screen->>Screen: select expected account type
  Screen->>Auth: signInWithEmailAndPassword
  Auth-->>Screen: UserCredential
  Screen->>DB: read users/{uid}.roles
  DB-->>Screen: saved roles
  Screen->>Screen: validate selected type and route by saved role
```

Login does not write roles. The selected type must match a saved role before
navigation. `AuthService` has a registration profile write, but the checked-in
Firestore rules deny client profile creation and role updates, so trusted role
provisioning is not implemented. `AuthService.userStatus` exposes
`authStateChanges`, but no root auth gate consumes it. Sign-out is implemented
by `HomeScreen`.

## Firestore data flow

```mermaid
flowchart LR
  Screen --> Service[Concrete service]
  Service --> Query[Firestore query or document write]
  Query --> Rules[Rules status: NOT_DEFINED in repo]
  Rules --> Store[(Cloud Firestore)]
  Store --> Model[Model.fromJson]
  Model --> Screen
```

Active collection access and field mappings are catalogued in
[DATABASE_AND_API.md](DATABASE_AND_API.md). Query indexes and permission
outcomes must be checked in the Firebase project; they are not defined here.

## Component responsibilities

- `lib/screens/`: route-level presentation, form state, validation, and
  navigation.
- `lib/widgets/`: reusable buttons, fields, loading, device, and request UI.
- `lib/services/`: Firebase Auth/Firestore operations and exception translation.
- `lib/models/`: typed domain data and Firestore serialization.
- `lib/screens/core/`: constants, theme tokens, and validators.
- `lib/firebase/`: generated platform configuration and an unused guarded
  initialization helper.

## Storage and server-side code

- Firebase Storage: **NOT_DEFINED**. `firebase_options.dart` contains a
  storage bucket identifier, but no `firebase_storage` dependency or API call.
- Cloud Functions: **IMPLEMENTED**. `functions/src/index.ts` provides
  authenticated `createDonation` for approved `charity` (جمعية خيرية) and
  `zakat_committee` (لجان الزكاة) entities, authenticated device review, and
  automatic publication of inventory after approval and owner notification
  for approval, rejection, and publication events; payment processing is
  **NOT_DEFINED**. Configuration exists.
- Security Rules: **NOT_DEFINED** in this repository. Do not treat the
  client-side authentication checks as authorization.
