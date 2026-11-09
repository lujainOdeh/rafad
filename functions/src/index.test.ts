import assert from "node:assert/strict";
import test from "node:test";
import { FieldValue, type Firestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";

import {
  createDonationHandler,
  notifyDeviceOwnerHandler,
  publishApprovedDeviceHandler,
  reviewDeviceOfferHandler,
  validatePayload,
  validateReviewDeviceOfferPayload,
} from "./index";

function mockFirestore(
  entityData: Record<string, unknown> | undefined,
  entityExists = entityData !== undefined,
): Firestore {
  const entitySnapshot = {
    exists: entityExists,
    data: () => entityData,
  };
  const donationRef = {
    id: "donation-id",
    set: async () => undefined,
  };

  return {
    collection: (name: string) => ({
      doc: () => name === "entities" ? { get: async () => entitySnapshot } : donationRef,
    }),
  } as unknown as Firestore;
}

function mockReviewFirestore(
  userData: Record<string, unknown> | undefined,
  itemData: Record<string, unknown> | undefined,
) {
  const userSnapshot = { exists: userData !== undefined, data: () => userData };
  const itemSnapshot = { exists: itemData !== undefined, data: () => itemData };
  let updateData: Record<string, unknown> | undefined;

  const database = {
    collection: (name: string) => ({
      doc: () => ({
        get: async () => name === "users" ? userSnapshot : itemSnapshot,
        update: async (data: Record<string, unknown>) => {
          updateData = data;
        },
      }),
    }),
  } as unknown as Firestore;

  return {
    database,
    getUpdate: () => updateData,
  };
}

function mockPublishFirestore(
  status: unknown,
  itemExists = true,
) {
  let currentStatus = status;
  let updateData: Record<string, unknown> | undefined;

  const database = {
    collection: () => ({
      doc: () => ({}),
    }),
    runTransaction: async (
      callback: (transaction: {
        get: () => Promise<{
          exists: boolean;
          data: () => Record<string, unknown> | undefined;
        }>;
        update: (_reference: unknown, data: Record<string, unknown>) => void;
      }) => Promise<unknown>,
    ) =>
      callback({
        get: async () => ({
          exists: itemExists,
          data: () => ({ status: currentStatus }),
        }),
        update: (_reference, data) => {
          updateData = data;
          currentStatus = data.status;
        },
      }),
  } as unknown as Firestore;

  return {
    database,
    getStatus: () => currentStatus,
    getUpdate: () => updateData,
  };
}

function mockNotificationFirestore(existingNotification = false) {
  let createdNotification: Record<string, unknown> | undefined;

  const database = {
    collection: () => ({
      doc: (id: string) => ({ id }),
    }),
    runTransaction: async (
      callback: (transaction: {
        get: () => Promise<{ exists: boolean }>;
        create: (_reference: { id: string }, data: Record<string, unknown>) => void;
      }) => Promise<unknown>,
    ) =>
      callback({
        get: async () => ({ exists: existingNotification }),
        create: (_reference, data) => {
          createdNotification = data;
        },
      }),
  } as unknown as Firestore;

  return {
    database,
    getCreatedNotification: () => createdNotification,
  };
}

test("trims entity_id before it is used", () => {
  assert.deepEqual(
    validatePayload({
      entity_id: "  entity  ",
      amount: 1,
      currency: "JOD",
    }),
    {
      entity_id: "entity",
      amount: 1,
      currency: "JOD",
      is_anonymous: false,
    },
  );
});

test("accepts an approved charity entity", async () => {
  const response = await createDonationHandler(
    {
      data: { entity_id: "charity-1", amount: 10, currency: "JOD" },
      auth: { uid: "donor" },
    } as never,
    mockFirestore({ status: "Approved", type: "charity" }),
  );

  assert.deepEqual(response, {
    donation_id: "donation-id",
    status: "Pending_Payment",
    amount: 10,
    currency: "JOD",
    message: "Donation created and ready for payment.",
  });
});

test("accepts an approved zakat committee entity", async () => {
  const response = await createDonationHandler(
    {
      data: { entity_id: "zakat-1", amount: 5.5, currency: "JOD" },
      auth: { uid: "donor" },
    } as never,
    mockFirestore({ status: "Approved", type: "zakat_committee" }),
  );

  assert.equal(response.status, "Pending_Payment");
  assert.equal(response.amount, 5.5);
});

test("rejects an approved entity with another type", async () => {
  await assert.rejects(
    createDonationHandler(
      {
        data: { entity_id: "other-1", amount: 1, currency: "JOD" },
        auth: { uid: "donor" },
      } as never,
      mockFirestore({ status: "Approved", type: "other" }),
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "UNAPPROVED_ENTITY",
  );
});

test("rejects an unapproved entity", async () => {
  await assert.rejects(
    createDonationHandler(
      {
        data: { entity_id: "pending-1", amount: 1, currency: "JOD" },
        auth: { uid: "donor" },
      } as never,
      mockFirestore({ status: "Pending", type: "charity" }),
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "UNAPPROVED_ENTITY",
  );
});

test("rejects a missing entity", async () => {
  await assert.rejects(
    createDonationHandler(
      {
        data: { entity_id: "missing", amount: 1, currency: "JOD" },
        auth: { uid: "donor" },
      } as never,
      mockFirestore(undefined, false),
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "UNAPPROVED_ENTITY",
  );
});

test("rejects guests", async () => {
  await assert.rejects(
    createDonationHandler({ data: {}, auth: undefined } as never),
    (error: unknown) =>
      error instanceof HttpsError && error.code === "unauthenticated",
  );
});

test("rejects invalid amount with application code", async () => {
  await assert.rejects(
    createDonationHandler({
      data: { entity_id: "entity", amount: 1.001, currency: "JOD" },
      auth: { uid: "donor" },
    } as never),
    (error: unknown) =>
      error instanceof HttpsError &&
      error.details !== undefined &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_AMOUNT",
  );
});

test("rejects currencies other than JOD", async () => {
  await assert.rejects(
    createDonationHandler({
      data: { entity_id: "entity", amount: 1, currency: "USD" },
      auth: { uid: "donor" },
    } as never),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_CURRENCY",
  );
});

test("validates review device offer payload", () => {
  assert.deepEqual(
    validateReviewDeviceOfferPayload({
      item_id: "  item-1 ",
      review_decision: "Approved",
    }),
    { item_id: "item-1", review_decision: "Approved" },
  );
});

test("reviews a pending offer for an admin who is not the owner", async () => {
  const mock = mockReviewFirestore(
    { roles: ["admin"] },
    { status: "Pending_Review", owner_id: "owner-1" },
  );

  const response = await reviewDeviceOfferHandler(
    {
      data: { item_id: "item-1", review_decision: "Rejected" },
      auth: { uid: "admin-1" },
    } as never,
    mock.database,
  );

  assert.deepEqual(response, {
    item_id: "item-1",
    status: "Rejected",
    message: "Device offer review recorded successfully.",
  });
  assert.deepEqual(mock.getUpdate(), {
    status: "Rejected",
    reviewed_by: "admin-1",
    reviewed_at: FieldValue.serverTimestamp(),
  });
});

test("rejects a non-admin", async () => {
  const mock = mockReviewFirestore(
    { roles: ["User"] },
    { status: "Pending_Review", owner_id: "owner-1" },
  );

  await assert.rejects(
    reviewDeviceOfferHandler(
      { data: { item_id: "item-1", review_decision: "Approved" }, auth: { uid: "user-1" } } as never,
      mock.database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      error.code === "permission-denied" &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "PERMISSION_DENIED",
  );
});

test("rejects an admin reviewing their own offer", async () => {
  const mock = mockReviewFirestore(
    { roles: ["Admin"] },
    { status: "Pending_Review", owner_id: "admin-1" },
  );

  await assert.rejects(
    reviewDeviceOfferHandler(
      { data: { item_id: "item-1", review_decision: "Approved" }, auth: { uid: "admin-1" } } as never,
      mock.database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      error.code === "permission-denied" &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "PERMISSION_DENIED",
  );
});

test("rejects an offer that is not pending review", async () => {
  const mock = mockReviewFirestore(
    { roles: ["ADMIN"] },
    { status: "Approved", owner_id: "owner-1" },
  );

  await assert.rejects(
    reviewDeviceOfferHandler(
      { data: { item_id: "item-1", review_decision: "Approved" }, auth: { uid: "admin-1" } } as never,
      mock.database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      error.code === "failed-precondition" &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_STATE",
  );
});

test("publishes an approved device and returns an acknowledgment", async () => {
  const mock = mockPublishFirestore("Approved");

  const response = await publishApprovedDeviceHandler(
    "  item-1 ",
    mock.database,
  );

  assert.deepEqual(response, {
    item_id: "item-1",
    status: "Published",
    message: "Device published successfully.",
  });
  assert.equal(mock.getStatus(), "Published");
  assert.deepEqual(mock.getUpdate(), { status: "Published" });
});

test("does not publish rejected or pending devices", async (t) => {
  for (const status of ["Rejected", "Pending_Review"]) {
    await t.test(status, async () => {
      const mock = mockPublishFirestore(status);

      await assert.rejects(
        publishApprovedDeviceHandler("item-1", mock.database),
        (error: unknown) =>
          error instanceof HttpsError &&
          error.code === "failed-precondition" &&
          (error.details as { applicationCode?: string }).applicationCode ===
            "INVALID_STATE",
      );
      assert.equal(mock.getStatus(), status);
      assert.equal(mock.getUpdate(), undefined);
    });
  }
});

test("does not publish a missing device", async () => {
  const mock = mockPublishFirestore(undefined, false);

  await assert.rejects(
    publishApprovedDeviceHandler("missing", mock.database),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_STATE",
  );
  assert.equal(mock.getUpdate(), undefined);
});

test("acknowledges an already published device without another write", async () => {
  const mock = mockPublishFirestore("Published");

  const response = await publishApprovedDeviceHandler(
    "item-1",
    mock.database,
  );

  assert.equal(response.status, "Published");
  assert.equal(mock.getUpdate(), undefined);
});

test("sends an owner notification for a status event", async () => {
  const mock = mockNotificationFirestore();

  const response = await notifyDeviceOwnerHandler(
    "event-1",
    "item-1",
    "Pending_Review",
    "Approved",
    "owner-1",
    mock.database,
  );

  assert.deepEqual(response, {
    notification_id: "event-1",
    recipient_uid: "owner-1",
    status_event_type: "Approved",
    message: "Device owner notification sent.",
  });
  assert.deepEqual(mock.getCreatedNotification(), {
    notification_id: "event-1",
    recipient_uid: "owner-1",
    title_body: "Your device offer status is Approved.",
    event_id: "event-1",
    item_id: "item-1",
    status_event_type: "Approved",
    is_read: false,
    delivery_status: "Sent",
    created_at: FieldValue.serverTimestamp(),
  });
});

test("notifies for rejection and publication status changes", async (t) => {
  for (const [previousStatus, status] of [
    ["Pending_Review", "Rejected"],
    ["Approved", "Published"],
  ]) {
    await t.test(status, async () => {
      const mock = mockNotificationFirestore();

      const response = await notifyDeviceOwnerHandler(
        `event-${status}`,
        "item-1",
        previousStatus,
        status,
        "owner-1",
        mock.database,
      );

      assert.equal(response.status_event_type, status);
      assert.equal(mock.getCreatedNotification()?.status_event_type, status);
    });
  }
});

test("does not create another notification for a repeated event", async () => {
  const mock = mockNotificationFirestore(true);

  const response = await notifyDeviceOwnerHandler(
    "event-1",
    "item-1",
    "Pending_Review",
    "Approved",
    "owner-1",
    mock.database,
  );

  assert.equal(response.code, "DUPLICATE_NOTIFICATION");
  assert.equal(mock.getCreatedNotification(), undefined);
});

test("rejects invalid notification status events", async () => {
  const mock = mockNotificationFirestore();

  await assert.rejects(
    notifyDeviceOwnerHandler(
      "event-1",
      "item-1",
      "Published",
      "Rejected",
      "owner-1",
      mock.database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      error.code === "failed-precondition" &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_STATE",
  );
  assert.equal(mock.getCreatedNotification(), undefined);
});
