import { getApps, initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore, type Firestore } from "firebase-admin/firestore";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";

if (getApps().length === 0) {
  initializeApp();
}

const db = getFirestore();

type DonationPayload = {
  entity_id: string;
  amount: number;
  currency: "JOD";
  is_anonymous: boolean;
};

function validationError(
  message: string,
  applicationCode: "INVALID_AMOUNT" | "INVALID_CURRENCY",
): HttpsError {
  return new HttpsError("invalid-argument", message, {
    applicationCode,
    code: applicationCode,
  });
}

export function validatePayload(data: unknown): DonationPayload {
  const payload = data as Record<string, unknown> | null;
  if (payload === null || typeof payload !== "object") {
    throw new HttpsError("invalid-argument", "Donation payload is required.");
  }

  const entityId = payload.entity_id;
  if (typeof entityId !== "string" || entityId.trim().length === 0) {
    throw new HttpsError("invalid-argument", "entity_id is required.");
  }

  const amount = payload.amount;
  if (
    typeof amount !== "number" ||
    !Number.isFinite(amount) ||
    amount < 1 ||
    Math.abs(amount * 100 - Math.round(amount * 100)) > 1e-9
  ) {
    throw validationError(
      "amount must be a finite number of at least 1 with no more than two decimal places.",
      "INVALID_AMOUNT",
    );
  }

  if (payload.currency !== "JOD") {
    throw validationError("currency must be JOD.", "INVALID_CURRENCY");
  }

  const isAnonymous = payload.is_anonymous;
  if (isAnonymous !== undefined && typeof isAnonymous !== "boolean") {
    throw new HttpsError("invalid-argument", "is_anonymous must be a boolean.");
  }

  return {
    entity_id: entityId.trim(),
    amount,
    currency: "JOD",
    is_anonymous: isAnonymous ?? false,
  };
}

export async function createDonationHandler(
  request: CallableRequest<unknown>,
  database: Firestore = db,
): Promise<{
  donation_id: string;
  status: "Pending_Payment";
  amount: number;
  currency: "JOD";
  message: string;
}> {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  const donation = validatePayload(request.data);
  const entity = await database
    .collection("entities")
    .doc(donation.entity_id)
    .get();
  const allowedEntityTypes = new Set(["charity", "zakat_committee"]);
  const entityData = entity.data();

  if (
    !entity.exists ||
    entityData?.status !== "Approved" ||
    typeof entityData.type !== "string" ||
    !allowedEntityTypes.has(entityData.type)
  ) {
    throw new HttpsError("failed-precondition", "Entity is not approved.", {
      applicationCode: "UNAPPROVED_ENTITY",
      code: "UNAPPROVED_ENTITY",
    });
  }

  const donationRef = database.collection("financial_donations").doc();
  await donationRef.set({
    donor_id: request.auth.uid,
    entity_id: donation.entity_id,
    amount: donation.amount,
    currency: donation.currency,
    is_anonymous: donation.is_anonymous,
    payment_status: "Pending_Payment",
    created_at: FieldValue.serverTimestamp(),
  });

  return {
    donation_id: donationRef.id,
    status: "Pending_Payment",
    amount: donation.amount,
    currency: "JOD",
    message: "Donation created and ready for payment.",
  };
}

export const createDonation = onCall((request) =>
  createDonationHandler(request),
);
