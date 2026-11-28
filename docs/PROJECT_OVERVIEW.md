# Project Overview

## Evidence scope

This document describes the repository as inspected. Product requirements
that are not represented in source code are **NOT_DEFINED**.

## Vision and goals

- **IN_PROGRESS** — provide an Arabic-friendly Rafad experience in Flutter.
- **IMPLEMENTED** — use Firebase Authentication for identity.
- **IMPLEMENTED** — use Cloud Firestore through Dart services.
- **IN_PROGRESS** — provide inventory, entity, request, and profile flows;
  service methods exist, but the corresponding destination screen files are
  currently zero-byte placeholders. The user home shell and navigation
  surfaces are implemented, while destination workflows remain incomplete.
- **NOT_DEFINED** — final product scope, operational workflows, and release
  acceptance criteria.

## Roles

- **IMPLEMENTED** — login checks the selected account type against
  `users/{uid}.roles` and routes users to the matching client screen.
- **IN_PROGRESS** — `AuthService` attempts to store a role during registration,
  but checked-in Firestore rules deny client profile creation and role updates.
- **NOT_DEFINED** — trusted role-provisioning workflow, authoritative role
  vocabulary, and permissions attached to each role. Do not infer privileges
  from the UI.

## Implemented or partially implemented features

| Feature | Status | Evidence |
|---|---|---|
| Email/password registration | IMPLEMENTED | `lib/services/auth_service.dart`, `lib/screens/auth/register_screen.dart` |
| Email/password login | IMPLEMENTED | `lib/services/auth_service.dart`, `lib/screens/auth/login_screen.dart` |
| Sign out | IMPLEMENTED | `AuthService` and `HomeScreen` |
| Auth-state stream exposure | IMPLEMENTED | `AuthService.userStatus`; no app-level listener is wired in `main.dart` |
| User profile read/update | IMPLEMENTED | `lib/services/user_service.dart`, `UserModel` |
| Inventory create/search/filter/detail/status operations | IMPLEMENTED | `InventoryService`, `DeviceService`, `EquipmentService`; UI screens are placeholders |
| Device handover arrangement, borrow/donation transfer, and return | IMPLEMENTED | `DeviceService` transaction methods; UI is not wired and server-side authorization is NOT_DEFINED |
| Entity registration, approval query, status update | IMPLEMENTED | `EntityService` |
| Digital-license issue/query/validity check | IMPLEMENTED | `EntityService` |
| Request create/query/status update | IMPLEMENTED | `RequestService` |
| Arabic RTL user home presentation | IMPLEMENTED | `lib/screens/home/user/home_screen.dart`, `home_components.dart`, and `home_drawer.dart` provide the responsive services home, drawer, search field, and bottom navigation using `Directionality.rtl` |
| Firebase Storage uploads | NOT_DEFINED | No Storage SDK or service found |
| Device offer review, publication, and owner notifications | IMPLEMENTED | `reviewDeviceOffer` reviews pending offers; `publishApprovedDevice` publishes approved inventory; `notifyDeviceOwnerOnStatusChange` creates idempotent owner notifications for approval, rejection, and publication in `functions/src/index.ts` |
| Cloud Functions | IMPLEMENTED | `functions/src/index.ts` exports authenticated callables for donation creation and device review, plus automatic publication and owner-notification triggers; payment processing remains NOT_DEFINED |
| Production Security Rules | NOT_DEFINED | No rules files found |
| Completed chat, reports, audit workflows, and notification screens | NOT_DEFINED | Runtime services or UI flows for these areas are absent or incomplete; status-change notification documents are implemented by Cloud Functions |

## Functional requirements

The code establishes the following client behavior: collect registration
details, create an Auth account, create a matching user document, sign in,
read/write the named Firestore collections, and display results in screens.
Validation and authorization requirements beyond the observed code are
**NOT_DEFINED**.

## Non-functional requirements

- **IMPLEMENTED** — modular folders, typed model conversion, shared theme
  constants, and Flutter lint configuration.
- **IMPLEMENTED** — Arabic font assets and explicit RTL on the home screen.
- **IN_PROGRESS** — consistent error handling; services mix rethrown Firebase
  errors, string exceptions, and `print`.
- **IN_PROGRESS** — test alignment; the current full test run fails in the
  counter smoke test and the splash text assertion.
- **NOT_DEFINED** — performance targets, availability, localization strategy,
  accessibility criteria, and release environments.

## Current implementation boundary

The models in `lib/models/` are broader than the active service layer, and
`chat_model.dart`, `device_model.dart`, and `message_model.dart` are currently
zero-byte files. A model does not prove that a collection exists or that a
feature is shipped. Confirm requirements and Firebase Rules before extending
any of those areas.

The current Git worktree also contains deletions of the former
`lib/screens/home/home_screen.dart`, `lib/screens/chat/chat_screen.dart`, and
`lib/screens/chat/chats_screen.dart`; these were not changed during this
documentation analysis.
