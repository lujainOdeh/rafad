import assert from "node:assert/strict";
import test from "node:test";
import type { Firestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";

import { createDonationHandler, validatePayload } from "./index";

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
