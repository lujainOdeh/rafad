import assert from "node:assert/strict";
import test from "node:test";
import { FieldValue, Timestamp, type Firestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";

import {
  arrangeDeviceHandoverHandler,
  createDonationHandler,
  notifyDeviceOwnerHandler,
  publishApprovedDeviceHandler,
  reviewDeviceRequestHandler,
  reviewDeviceOfferHandler,
  validatePayload,
  validateArrangeDeviceHandoverPayload,
  validateReviewDeviceRequestPayload,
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

function mockReviewRequestFirestore(
  requestData: Record<string, unknown> | undefined,
  itemData: Record<string, unknown> | undefined,
) {
  let updateData: Record<string, unknown> | undefined;
  const database = {
    collection: (name: string) => ({
      doc: () => ({ collection: name }),
    }),
    runTransaction: async (
      callback: (transaction: {
        get: (reference: { collection: string }) => Promise<{
          exists: boolean;
          data: () => Record<string, unknown> | undefined;
        }>;
        update: (_reference: unknown, data: Record<string, unknown>) => void;
      }) => Promise<unknown>,
    ) =>
      callback({
        get: async (reference) => ({
          exists: reference.collection === "requests"
            ? requestData !== undefined
            : itemData !== undefined,
          data: () =>
            reference.collection === "requests" ? requestData : itemData,
        }),
        update: (_reference, data) => {
          updateData = data;
        },
      }),
  } as unknown as Firestore;

  return { database, getUpdate: () => updateData };
}

function mockArrangeHandoverFirestore(
  requestData: Record<string, unknown> | undefined,
  itemData: Record<string, unknown> | undefined,
  existingHandover = false,
) {
  let createdData: Record<string, unknown> | undefined;
  let requestUpdate: Record<string, unknown> | undefined;
  const database = {
    collection: (name: string) => ({
      doc: (id?: string) => ({
        id: id ?? "handover-1",
        collection: name,
      }),
      where: () => ({ collection: "handovers-query" }),
    }),
    runTransaction: async (
      callback: (transaction: {
        get: (reference: { collection: string }) => Promise<{
          exists: boolean;
          size?: number;
          data: () => Record<string, unknown> | undefined;
        }>;
        create: (_reference: unknown, data: Record<string, unknown>) => void;
        update: (_reference: unknown, data: Record<string, unknown>) => void;
      }) => Promise<unknown>,
    ) =>
      callback({
        get: async (reference) => ({
          exists: reference.collection === "requests"
            ? requestData !== undefined
            : reference.collection === "handovers-query"
              ? true
              : itemData !== undefined,
          size: reference.collection === "handovers-query"
            ? (existingHandover ? 1 : 0)
            : undefined,
          data: () =>
            reference.collection === "requests"
              ? requestData
              : itemData,
        }),
        create: (_reference, data) => {
          createdData = data;
        },
        update: (_reference, data) => {
          requestUpdate = data;
        },
      }),
  } as unknown as Firestore;

  return {
    database,
    getCreated: () => createdData,
    getRequestUpdate: () => requestUpdate,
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

test("validates review device request payload", () => {
  assert.deepEqual(
    validateReviewDeviceRequestPayload({
      request_id: "  request-1 ",
      review_decision: "Approved",
    }),
    { request_id: "request-1", review_decision: "Approved" },
  );
});

test("reviews a pending request for its device owner", async () => {
  const mock = mockReviewRequestFirestore(
    { status: "Pending_Review", item_id: "item-1" },
    { owner_id: "owner-1" },
  );

  const response = await reviewDeviceRequestHandler(
    {
      data: { request_id: "request-1", review_decision: "Approved" },
      auth: { uid: "owner-1" },
    } as never,
    mock.database,
  );

  assert.deepEqual(response, {
    request_id: "request-1",
    status: "Approved",
    message: "Borrow request review recorded successfully.",
  });
  assert.deepEqual(mock.getUpdate(), {
    status: "Approved",
    reviewed_by: "owner-1",
    reviewed_at: FieldValue.serverTimestamp(),
  });
});

test("rejects a request that is not pending review", async () => {
  await assert.rejects(
    reviewDeviceRequestHandler(
      {
        data: { request_id: "request-1", review_decision: "Rejected" },
        auth: { uid: "owner-1" },
      } as never,
      mockReviewRequestFirestore(
        { status: "Approved", item_id: "item-1" },
        { owner_id: "owner-1" },
      ).database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_STATE",
  );
});

test("rejects a request when the caller is not the device owner", async () => {
  await assert.rejects(
    reviewDeviceRequestHandler(
      {
        data: { request_id: "request-1", review_decision: "Rejected" },
        auth: { uid: "other-user" },
      } as never,
      mockReviewRequestFirestore(
        { status: "Pending_Review", item_id: "item-1" },
        { owner_id: "owner-1" },
      ).database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "PERMISSION_DENIED",
  );
});

test("validates handover details and preserves the date type", () => {
  const date = Timestamp.fromDate(new Date("2026-12-01T00:00:00.000Z"));
  assert.deepEqual(
    validateArrangeDeviceHandoverPayload({
      request_id: " request-1 ",
      handover_details: {
        location: " Main entrance ",
        date,
        time: " 10:30 ",
      },
    }),
    {
      request_id: "request-1",
      handover_details: {
        location: "Main entrance",
        date,
        time: "10:30",
      },
    },
  );
});

test("arranges a handover for the borrower", async () => {
  const mock = mockArrangeHandoverFirestore(
    {
      status: "Approved",
      requester_id: "borrower-1",
      item_id: "item-1",
    },
    { owner_id: "owner-1" },
  );

  const response = await arrangeDeviceHandoverHandler(
    {
      data: {
        request_id: "request-1",
        handover_details: {
          location: "Main entrance",
          date: "2026-12-01",
          time: "10:30",
        },
      },
      auth: { uid: "borrower-1" },
    } as never,
    mock.database,
  );

  assert.deepEqual(response, {
    handover_id: "handover-1",
    request_id: "request-1",
    status: "Scheduled",
    message: "Device handover arranged and scheduled successfully.",
  });
  assert.deepEqual(mock.getCreated(), {
    handover_id: "handover-1",
    request_id: "request-1",
    owner_id: "owner-1",
    borrower_id: "borrower-1",
    handover_details: {
      location: "Main entrance",
      date: "2026-12-01",
      time: "10:30",
    },
    status: "Scheduled",
    created_at: FieldValue.serverTimestamp(),
  });
  assert.deepEqual(mock.getRequestUpdate(), {
    status: "Handover_Arranged",
  });
});

test("rejects an unauthorized handover participant", async () => {
  await assert.rejects(
    arrangeDeviceHandoverHandler(
      {
        data: {
          request_id: "request-1",
          handover_details: {
            location: "Main entrance",
            date: "2026-12-01",
            time: "10:30",
          },
        },
        auth: { uid: "other-user" },
      } as never,
      mockArrangeHandoverFirestore(
        {
          status: "Approved",
          requester_id: "borrower-1",
          item_id: "item-1",
        },
        { owner_id: "owner-1" },
      ).database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "UNAUTHORIZED_PARTICIPANT",
  );
});

test("rejects a request with an invalid handover state", async () => {
  await assert.rejects(
    arrangeDeviceHandoverHandler(
      {
        data: {
          request_id: "request-1",
          handover_details: {
            location: "Main entrance",
            date: "2026-12-01",
            time: "10:30",
          },
        },
        auth: { uid: "borrower-1" },
      } as never,
      mockArrangeHandoverFirestore(
        {
          status: "Pending_Review",
          requester_id: "borrower-1",
          item_id: "item-1",
        },
        { owner_id: "owner-1" },
      ).database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_STATE",
  );
});

test("rejects a second handover for the same request", async () => {
  await assert.rejects(
    arrangeDeviceHandoverHandler(
      {
        data: {
          request_id: "request-1",
          handover_details: {
            location: "Main entrance",
            date: "2026-12-01",
            time: "10:30",
          },
        },
        auth: { uid: "borrower-1" },
      } as never,
      mockArrangeHandoverFirestore(
        {
          status: "Approved",
          requester_id: "borrower-1",
          item_id: "item-1",
        },
        { owner_id: "owner-1" },
        true,
      ).database,
    ),
    (error: unknown) =>
      error instanceof HttpsError &&
      (error.details as { applicationCode?: string }).applicationCode ===
        "INVALID_STATE",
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
