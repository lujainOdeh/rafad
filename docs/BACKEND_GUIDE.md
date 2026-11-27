# Backend Guide

Firebase is the backend infrastructure; the Flutter client uses Firebase SDKs
directly. There is no traditional custom backend.

## Initialization

`lib/main.dart` calls `Firebase.initializeApp` with
`DefaultFirebaseOptions.currentPlatform`. `FirebaseConfig.initialize` also
contains a guarded initializer, but `main.dart` does not call it. Do not add a
second initialization path without deciding which one is canonical.

## Authentication — IMPLEMENTED

`AuthService` wraps email/password registration, login, sign-out, current-user
access, and `authStateChanges`. Registration creates `users/{uid}` with
`uid`, `full_name`, `email`, `phone`, `roles`, `account_status: "Active"`, and
`created_at: FieldValue.serverTimestamp()`. A failed profile write attempts to
delete the newly created Auth user.

Password reset, email verification, provider sign-in, and an auth-gated
application shell are **NOT_DEFINED**.

## User profiles — IMPLEMENTED

`UserService` reads `users/{uid}` into `UserModel` and updates arbitrary
caller-supplied fields. The allowed update fields and Security Rules are
**NOT_DEFINED** and require review before using this method for privileged
fields such as `roles` or `account_status`.

## Firestore services — IMPLEMENTED

- `RequestService`: creates requests, queries by requester/entity, and updates
  status/decision notes. Its UI callers are not currently implemented.
- `InventoryService`: creates model-based inventory items,
  lists/searches/filters available inventory, loads a device plus its approved
  managing entity, and updates status.
- `DeviceService`: map-based inventory stream/search/filter service and device
  offer creation, plus device handover arrangement, lending/donation
  confirmation, and return confirmation. Both the custodian and recipient
  confirm before transfer; the borrower and custodian confirm before return.
  The UI for these flows is not wired.
- `EquipmentService`: alternate typed inventory create/read/update/status
  service.
- `EntityService`: creates/reads/queries/updates entities and issues or
  verifies digital licenses.

The inventory services have overlapping responsibilities and use different
document shapes; reconcile them before sharing device offers with model-based
inventory screens. The device UI files are currently zero-byte placeholders.

## Storage — NOT_DEFINED

No `firebase_storage` package, upload code, or Storage Rules file is present.
The bucket value in generated Firebase options is configuration metadata, not
proof that application uploads are implemented.

## Security Rules — IN_PROGRESS

`firestore.rules` and `firestore.indexes.json` are now present in the repository,
and Firebase emulator configuration is in `firebase.json`. Production deployment
is **NOT_DEFINED** until emulator tests pass and the rules are explicitly
approved. No `storage.rules` file or Storage implementation is present.

## Error handling and trusted logic

Auth exceptions are mapped to user-facing strings. Firestore services log some
errors with `print`, rethrow Firebase exceptions, or wrap them in strings and
`Exception` values. This is existing behavior, not a complete error contract.
Authorization and sensitive state transitions must not rely on client checks.
Cloud Functions — IMPLEMENTED: `functions/src/index.ts` exports the
authenticated callable `createDonation`. It validates donation input, checks
that `entities/{entity_id}` exists with `status == "Approved"` and
`type == "charity"` (جمعية خيرية) or `type == "zakat_committee"` (لجان الزكاة)
with the Admin SDK, and writes a pending record to
`financial_donations`. Guests are rejected. Production Security Rules and
payment-provider integration remain **NOT_DEFINED**.

`reviewDeviceOffer` is **IMPLEMENTED** as an authenticated callable in
`functions/src/index.ts`. It authorizes against the caller's
`users/{uid}.roles` array, accepting the `Admin` role case-insensitively,
rejects self-owned offers, requires `inventory/{item_id}.status` to be
`Pending_Review`, and writes the selected `Approved` or `Rejected` status with
`reviewed_by` and `reviewed_at`. Invalid state uses Firebase
`failed-precondition` with `details.applicationCode == "INVALID_STATE"`;
authorization failures use `permission-denied` with
`details.applicationCode == "PERMISSION_DENIED"`.

The BO-21/BO-22/BO-23 device lifecycle is **IMPLEMENTED** in
`DeviceService.arrangeDeviceHandover`, `DeviceService.confirmDeviceHandover`,
and `DeviceService.confirmDeviceReturn`. Arrangement is limited to requests
whose status is `Approved`. Borrow transfers create a loan after both parties
confirm; Donation/Need transfers mark the item `Donated` and do not create a
loan. Returns complete only after both parties confirm and restore the
inventory status based on whether the item has a managing entity. Entity
custodians are resolved from `entities/{id}.created_by_uid`. These
client-side checks do not replace Security Rules; server-enforced
authorization is **NOT_DEFINED**. The separately implemented
`arrangeDeviceHandoverHandler` Cloud Function still handles only the borrow
request path.

## BO implementation status

The TypeScript backend now contains modular handlers for registration, entity
review, inventory search/filter/details, device offers, request submission,
beneficiary review, mutual handover confirmation, loan return, chat,
notifications, suspension, report moderation, and return reminders. Full status
for all 54 BO operations is **IN_PROGRESS** until emulator and Security Rules
tests cover every transaction and consolidated delegation.

- Canonical inventory fields: `publication_status`, `inventory_status`.
- Canonical notifications: `recipient_id`, `read`, `read_at`,
  `idempotency_key`.
- Synchronized user fields: `status` and `account_status`.
- Entity enums: `Charity` and `Zakat_Committee`.
- Zakat license field: `license_expiry_date`.
- Conversation key: `request_id`.
- Reports: top-level `reports/{report_id}`.

FCM notification delivery is best-effort; a notification record is the
authoritative idempotent database outbox entry. Payment processing remains
**PLANNED** for the future.


## Testing

`lib/database_tester.dart` contains manual checks for inventory create/read,
an expected permission denial, and a transaction that creates `loans/{id}`
while updating inventory. It is not a Flutter test and is not invoked by
`main.dart`. The `test/` directory also contains Firebase initialization and
lightweight data-shape/role tests, but these do not verify authenticated
Firestore CRUD or deployed Security Rules. Emulator configuration is
**NOT_DEFINED**.
