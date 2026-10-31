# Development Rules

## Naming and organization

Use PascalCase for classes, camelCase for Dart identifiers, snake_case for
files and existing Firestore fields. Existing model fields intentionally use
snake_case; do not rename a persisted field casually. Keep screens/widgets,
services, models, and theme utilities in their current responsibilities.

## Firebase standards

- Initialize Firebase once through the generated options.
- Reuse Firebase SDK instances and existing service seams.
- Keep passwords and admin credentials out of Firestore and source.
- Do not add Storage, Functions, or a custom backend without a confirmed need.
- Treat a model as a schema declaration, not proof of deployed data.

## Firestore standards

Before changing data: search all collection usages, inspect model
serialization, identify document ID and timestamp behavior, and inspect
deployed Rules. Preserve existing field names and status values unless a
migration is approved. Avoid unbounded reads; preserve existing filters and
limits. Document new indexes and permission requirements.

## Security

Rules are the authorization boundary. Require authentication, validate
ownership/roles, restrict writable fields, and validate types/state
transitions. Never solve a permission error by weakening Rules or hiding a UI
control. The repository currently has no Rules source, so security status is
**NOT_DEFINED**.

## Errors and UI states

Keep user messages separate from diagnostic details. Handle loading, success,
empty, validation, unauthenticated, permission-denied, not-found, and
internal-error paths where relevant. Match existing service error behavior
until a deliberate error-contract refactor is approved. Avoid silent catches
and avoid logging sensitive data.

## Testing strategy

Run `flutter analyze` and focused Flutter tests for changed code. Existing
tests cover the Flutter shell, splash/onboarding behavior, Firebase
initialization, and lightweight data-shape/role checks; they do not currently
provide authenticated Firestore CRUD or deployed Rules coverage. Add widget
tests for forms/navigation and service tests with mocked or emulator Firebase
for CRUD and error paths. Rules tests should cover unauthenticated access,
ownership, role changes, invalid fields, and state transitions. Treat
`database_tester.dart` as a manual diagnostic, not automated test coverage.
The current baseline `flutter test` run also fails because
`test/widget_test.dart` still expects a counter and
`test/splash_screen_test.dart` asserts text not rendered by the current app;
these tests must be aligned before treating the suite as green.

## Feature workflow

1. Define the requirement and status.
2. Inspect related screens, widgets, services, models, collections, and Rules.
3. Reuse the current architecture and theme/RTL conventions.
4. Implement the smallest complete change with explicit error states.
5. Run formatter, analyzer, and focused tests.
6. Update the affected documentation and verify all links and status labels.

## Bug workflow

Reproduce the issue, trace the data flow, identify the root cause, make a
focused fix, test the failure and success paths, and check regressions. Do not
mask a Firebase permission or schema problem with a client-side fallback.

## Git and AI reporting

Use focused commits such as `feat:`, `fix:`, `refactor:`, or `docs:`. Never
commit private keys, service-account credentials, tokens, or passwords. AI
assistants must report changed files, Firebase operations, tests run, security
impact, and remaining **IN_PROGRESS** or **NOT_DEFINED** work.
