import assert from "node:assert/strict";
import test from "node:test";
import { HttpsError } from "firebase-functions/v2/https";

import { createDonationHandler, validatePayload } from "./index";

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
