# Rafad AI Coding Instructions

Rafad (رَفد) is a Flutter/Dart application. Firebase is accessed directly from
the Flutter client. The repository is the source of truth; these instructions
must not be treated as proof that a feature exists.

## Status vocabulary

Use one of these labels for every documented feature or capability:

- **IMPLEMENTED** — present in source/configuration and traceable to a file.
- **IN_PROGRESS** — partially implemented or exposed by code but incomplete.
- **PLANNED** — proposed, but not implemented.
- **NOT_DEFINED** — no reliable requirement or implementation evidence exists.

## Before changing code

1. Read [README.md](README.md) and the relevant files in [docs/](docs/).
2. Inspect the existing screen, model, and service code before choosing an
   extension point.
3. Check `pubspec.yaml`, `lib/main.dart`, and
   `lib/firebase/firebase_options.dart` for dependency and initialization
   constraints.
4. Search all Firestore collection names and model serialization methods.
5. Inspect Firebase rules and configuration files if they exist. At the time
   of writing, no `firestore.rules` or `storage.rules` file is in this
   repository.
6. Identify authentication, ownership, and data-validation implications.

## Architecture rules

- Preserve the current Flutter + Firebase architecture unless approval is
  given for an architectural change.
- Keep presentation in `lib/screens/` and `lib/widgets/`.
- Keep Firestore/Auth calls in `lib/services/`; do not move database calls into
  widgets.
- Reuse existing models and helpers in `lib/models/`.
- Do not create a traditional backend, Python, FastAPI, PostgreSQL, or
  SQLAlchemy layer.
- Do not create a repository abstraction merely for consistency; first follow
  the existing service pattern.

## Firebase and security

- Initialize Firebase once using the generated platform options.
- Never store passwords or privileged credentials in Firestore or the client.
- Treat client-side checks as UX only. Authorization must be enforced by
  Firebase Security Rules or trusted server-side code.
- Never add unrestricted production rules such as `allow read, write: if true`.
- Preserve Firebase UID ownership semantics and validate writable fields.
- Do not claim that Security Rules are secure without inspecting the actual
  rules.
- Storage and Cloud Functions are **NOT_DEFINED** unless their configuration
  and implementation are added and verified.

## Change workflow

Before editing, state the affected files, Firebase operations, data changes,
and security risks. Make the smallest change that fits the existing design.
Handle loading, empty, success, and error states explicitly. Preserve Arabic
RTL behavior and existing design tokens.

After editing:

1. Run the smallest relevant formatter, analyzer, and test command.
2. Verify changed Firestore field names against the model and service.
3. Update the relevant documentation and status labels.
4. Report tests, Firebase operations, and unfinished work.

Do not modify Firestore data, configuration, or Security Rules as part of a
normal feature change without explicit approval.

## Documentation discipline

Document only observed behavior. Distinguish model declarations from
collections actually read or written by services. Record unresolved permission
questions as **NOT_DEFINED**, not as assumptions. Keep links and file paths
accurate.
