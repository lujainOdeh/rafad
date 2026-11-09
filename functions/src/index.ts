import { getApps, initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore, type Firestore } from "firebase-admin/firestore";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";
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

type ReviewDeviceOfferPayload = {
  item_id: string;
  review_decision: "Approved" | "Rejected";
};

type DeviceStatusEvent = "Approved" | "Rejected" | "Published";

function isValidDeviceStatusTransition(
  previousStatus: string,
  status: string,
): status is DeviceStatusEvent {
  return (
    (previousStatus === "Pending_Review" &&
      (status === "Approved" || status === "Rejected")) ||
    (previousStatus === "Approved" && status === "Published")
  );
}

function applicationError(
  errorCode: "PERMISSION_DENIED" | "INVALID_STATE",
  message: string,
): HttpsError {
  return new HttpsError(
    errorCode === "PERMISSION_DENIED" ? "permission-denied" : "failed-precondition",
    message,
    { applicationCode: errorCode, code: errorCode },
  );
}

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

export function validateReviewDeviceOfferPayload(
  data: unknown,
): ReviewDeviceOfferPayload {
  const payload = data as Record<string, unknown> | null;
  if (payload === null || typeof payload !== "object") {
    throw new HttpsError("invalid-argument", "Review payload is required.");
  }

  const itemId = payload.item_id;
  if (typeof itemId !== "string" || itemId.trim().length === 0) {
    throw new HttpsError("invalid-argument", "item_id is required.");
  }

  const reviewDecision = payload.review_decision;
  if (reviewDecision !== "Approved" && reviewDecision !== "Rejected") {
    throw new HttpsError(
      "invalid-argument",
      "review_decision must be Approved or Rejected.",
    );
  }

  return {
    item_id: itemId.trim(),
    review_decision: reviewDecision,
  };
}

export async function reviewDeviceOfferHandler(
  request: CallableRequest<unknown>,
  database: Firestore = db,
): Promise<{
  item_id: string;
  status: "Approved" | "Rejected";
  message: string;
}> {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  const review = validateReviewDeviceOfferPayload(request.data);
  const userSnapshot = await database
    .collection("users")
    .doc(request.auth.uid)
    .get();
  const roles = userSnapshot.data()?.roles;
  const isAdmin =
    Array.isArray(roles) &&
    roles.some(
      (role): role is string =>
        typeof role === "string" && role.toLowerCase() === "admin",
    );

  if (!isAdmin) {
    throw applicationError(
      "PERMISSION_DENIED",
      "An Admin role is required to review device offers.",
    );
  }

  const itemRef = database.collection("inventory").doc(review.item_id);
  const itemSnapshot = await itemRef.get();
  const itemData = itemSnapshot.data();

  if (
    !itemSnapshot.exists ||
    itemData?.status !== "Pending_Review"
  ) {
    throw applicationError(
      "INVALID_STATE",
      "The device offer is not pending review.",
    );
  }

  if (itemData.owner_id === request.auth.uid) {
    throw applicationError(
      "PERMISSION_DENIED",
      "An Admin cannot review their own device offer.",
    );
  }

  await itemRef.update({
    status: review.review_decision,
    reviewed_by: request.auth.uid,
    reviewed_at: FieldValue.serverTimestamp(),
  });

  return {
    item_id: review.item_id,
    status: review.review_decision,
    message: "Device offer review recorded successfully.",
  };
}

export async function publishApprovedDeviceHandler(
  itemId: string,
  database: Firestore = db,
): Promise<{
  item_id: string;
  status: "Published";
  message: string;
}> {
  const normalizedItemId = itemId.trim();
  if (normalizedItemId.length === 0) {
    throw new HttpsError("invalid-argument", "item_id is required.");
  }

  const itemRef = database.collection("inventory").doc(normalizedItemId);
  return database.runTransaction(async (transaction) => {
    const itemSnapshot = await transaction.get(itemRef);
    const currentStatus = itemSnapshot.data()?.status;

    if (currentStatus === "Published") {
      return {
        item_id: normalizedItemId,
        status: "Published",
        message: "Device published successfully.",
      };
    }

    if (!itemSnapshot.exists || currentStatus !== "Approved") {
      throw applicationError(
        "INVALID_STATE",
        "Only an Approved device can be published.",
      );
    }

    transaction.update(itemRef, { status: "Published" });

    return {
      item_id: normalizedItemId,
      status: "Published",
      message: "Device published successfully.",
    };
  });
}

export async function notifyDeviceOwnerHandler(
  eventId: string,
  itemId: string,
  previousStatus: string,
  status: string,
  ownerId: unknown,
  database: Firestore = db,
): Promise<{
  notification_id: string;
  recipient_uid: string;
  status_event_type: DeviceStatusEvent;
  code?: "DUPLICATE_NOTIFICATION";
  message: string;
}> {
  const normalizedEventId = eventId.trim();
  const normalizedItemId = itemId.trim();

  if (
    normalizedEventId.length === 0 ||
    normalizedItemId.length === 0 ||
    typeof ownerId !== "string" ||
    ownerId.trim().length === 0
  ) {
    throw new HttpsError(
      "invalid-argument",
      "A valid event ID, item ID, and device owner are required.",
    );
  }

  if (!isValidDeviceStatusTransition(previousStatus, status)) {
    throw applicationError(
      "INVALID_STATE",
      "A valid device status change event is required.",
    );
  }

  const statusEventType = status;
  const notificationRef = database
    .collection("notifications")
    .doc(normalizedEventId);
  const ownerUid = ownerId.trim();

  return database.runTransaction(async (transaction) => {
    const notificationSnapshot = await transaction.get(notificationRef);
    if (notificationSnapshot.exists) {
      return {
        notification_id: normalizedEventId,
        recipient_uid: ownerUid,
        status_event_type: statusEventType,
        code: "DUPLICATE_NOTIFICATION",
        message: "Notification already sent for this status event.",
      };
    }

    transaction.create(notificationRef, {
      notification_id: normalizedEventId,
      recipient_uid: ownerUid,
      title_body: `Your device offer status is ${status}.`,
      event_id: normalizedEventId,
      item_id: normalizedItemId,
      status_event_type: statusEventType,
      is_read: false,
      delivery_status: "Sent",
      created_at: FieldValue.serverTimestamp(),
    });

    return {
      notification_id: normalizedEventId,
      recipient_uid: ownerUid,
      status_event_type: statusEventType,
      message: "Device owner notification sent.",
    };
  });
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

export const reviewDeviceOffer = onCall((request) =>
  reviewDeviceOfferHandler(request),
);

export const publishApprovedDevice = onDocumentUpdated(
  "inventory/{itemId}",
  (event) => {
    const change = event.data;
    if (
      !change ||
      change.before.data().status === "Approved" ||
      change.after.data().status !== "Approved"
    ) {
      return;
    }

    return publishApprovedDeviceHandler(event.params.itemId);
  },
);

export const notifyDeviceOwnerOnStatusChange = onDocumentUpdated(
  "inventory/{itemId}",
  (event) => {
    const change = event.data;
    if (!change) {
      return;
    }

    const previousStatus = change.before.data().status;
    const status = change.after.data().status;
    if (!isValidDeviceStatusTransition(previousStatus, status)) {
      return;
    }

    return notifyDeviceOwnerHandler(
      event.id,
      event.params.itemId,
      previousStatus,
      status,
      change.after.data().owner_id,
    );
  },
);
