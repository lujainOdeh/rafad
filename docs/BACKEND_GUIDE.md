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
  offer creation. The method returns the created document ID; its UI success
  response is not wired.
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

## Security Rules — NOT_DEFINED

No `firestore.rules` or `storage.rules` file is present. The manual
`DatabaseTester` expects another user's role update to be rejected, but that
test has not been run as a verified emulator/project result. Do not describe
the deployed rules as secure until their source and tests are available.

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

`publishApprovedDevice` is **IMPLEMENTED** as a Firestore document-update
trigger. When inventory status changes to `Approved`, it transactionally
rechecks the status and changes it to `Published`; it does not publish
`Rejected` or other states. It returns a `Published` acknowledgment from the
handler and treats repeated delivery for an already-published item as
idempotent. Flutter clients observe the result from Firestore; they do not
perform the privileged status update. The trigger does not add a separate
authorization rule or modify Firestore Security Rules, which remain
**NOT_DEFINED** in this repository.

`notifyDeviceOwnerOnStatusChange` is **IMPLEMENTED** as a Firestore
document-update trigger. It creates a `notifications/{notification_id}`
document for the owner when inventory status changes to `Approved`,
`Rejected`, or `Published`. The Firestore event ID is used as the document ID
and idempotency key; repeat delivery is reported as
`DUPLICATE_NOTIFICATION` without creating another document. This writes an
in-app Firestore notification only; push delivery and user-facing notification
screens remain **NOT_DEFINED**. It does not change inventory status.


## Testing

`lib/database_tester.dart` contains manual checks for inventory create/read,
an expected permission denial, and a transaction that creates `loans/{id}`
while updating inventory. It is not a Flutter test and is not invoked by
`main.dart`. The `test/` directory also contains Firebase initialization and
lightweight data-shape/role tests, but these do not verify authenticated
Firestore CRUD or deployed Security Rules. Emulator configuration is
**NOT_DEFINED**.
