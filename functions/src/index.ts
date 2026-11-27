import { getApps, initializeApp } from "firebase-admin/app";
import {
  FieldValue,
  getFirestore,
  Timestamp,
  type Firestore,
} from "firebase-admin/firestore";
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

type ReviewDeviceRequestPayload = {
  request_id: string;
  review_decision: "Approved" | "Rejected";
};

type HandoverDetails = {
  location: string;
  date: string | Timestamp;
  time: string;
};

type ArrangeDeviceHandoverPayload = {
  request_id: string;
  handover_details: HandoverDetails;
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
  errorCode:
    | "PERMISSION_DENIED"
    | "UNAUTHORIZED_PARTICIPANT"
    | "INVALID_STATE",
  message: string,
): HttpsError {
  return new HttpsError(
    errorCode === "PERMISSION_DENIED" ||
      errorCode === "UNAUTHORIZED_PARTICIPANT"
      ? "permission-denied"
      : "failed-precondition",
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

export function validateReviewDeviceRequestPayload(
  data: unknown,
): ReviewDeviceRequestPayload {
  const payload = data as Record<string, unknown> | null;
  if (payload === null || typeof payload !== "object") {
    throw new HttpsError("invalid-argument", "Review payload is required.");
  }

  const requestId = payload.request_id;
  if (typeof requestId !== "string" || requestId.trim().length === 0) {
    throw new HttpsError("invalid-argument", "request_id is required.");
  }

  const reviewDecision = payload.review_decision;
  if (reviewDecision !== "Approved" && reviewDecision !== "Rejected") {
    throw new HttpsError(
      "invalid-argument",
      "review_decision must be Approved or Rejected.",
    );
  }

  return {
    request_id: requestId.trim(),
    review_decision: reviewDecision,
  };
}

export async function reviewDeviceRequestHandler(
  request: CallableRequest<unknown>,
  database: Firestore = db,
): Promise<{
  request_id: string;
  status: "Approved" | "Rejected";
  message: string;
}> {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  const review = validateReviewDeviceRequestPayload(request.data);
  const requestRef = database.collection("requests").doc(review.request_id);

  return database.runTransaction(async (transaction) => {
    const requestSnapshot = await transaction.get(requestRef);
    const requestData = requestSnapshot.data();

    if (!requestSnapshot.exists || requestData?.status !== "Pending_Review") {
      throw applicationError(
        "INVALID_STATE",
        "The borrow request is not pending review.",
      );
    }

    const itemId = requestData.item_id;
    if (typeof itemId !== "string" || itemId.trim().length === 0) {
      throw applicationError(
        "INVALID_STATE",
        "The borrow request is not linked to an inventory item.",
      );
    }

    const itemRef = database.collection("inventory").doc(itemId.trim());
    const itemSnapshot = await transaction.get(itemRef);
    const ownerId = itemSnapshot.data()?.owner_id;
    if (
      !itemSnapshot.exists ||
      typeof ownerId !== "string" ||
      ownerId !== request.auth?.uid
    ) {
      throw applicationError(
        "PERMISSION_DENIED",
        "Only the device owner can review this borrow request.",
      );
    }

    transaction.update(requestRef, {
      status: review.review_decision,
      reviewed_by: request.auth.uid,
      reviewed_at: FieldValue.serverTimestamp(),
    });

    return {
      request_id: review.request_id,
      status: review.review_decision,
      message: "Borrow request review recorded successfully.",
    };
  });
}

export function validateArrangeDeviceHandoverPayload(
  data: unknown,
): ArrangeDeviceHandoverPayload {
  const payload = data as Record<string, unknown> | null;
  if (payload === null || typeof payload !== "object") {
    throw new HttpsError("invalid-argument", "Handover payload is required.");
  }

  const requestId = payload.request_id;
  if (typeof requestId !== "string" || requestId.trim().length === 0) {
    throw new HttpsError("invalid-argument", "request_id is required.");
  }

  const details = payload.handover_details;
  if (details === null || typeof details !== "object") {
    throw new HttpsError(
      "invalid-argument",
      "handover_details is required.",
    );
  }

  const handoverDetails = details as Record<string, unknown>;
  const location = handoverDetails.location;
  if (typeof location !== "string" || location.trim().length === 0) {
    throw new HttpsError("invalid-argument", "location is required.");
  }

  const date = handoverDetails.date;
  if (
    !(
      (typeof date === "string" && date.trim().length > 0) ||
      date instanceof Timestamp
    )
  ) {
    throw new HttpsError(
      "invalid-argument",
      "date must be a non-empty string or Firestore Timestamp.",
    );
  }

  const normalizedDate =
    typeof date === "string" ? date.trim() : date;

  const time = handoverDetails.time;
  if (typeof time !== "string" || time.trim().length === 0) {
    throw new HttpsError("invalid-argument", "time is required.");
  }

  return {
    request_id: requestId.trim(),
    handover_details: {
      location: location.trim(),
      date: normalizedDate,
      time: time.trim(),
    },
  };
}

export async function arrangeDeviceHandoverHandler(
  request: CallableRequest<unknown>,
  database: Firestore = db,
): Promise<{
  handover_id: string;
  request_id: string;
  status: "Scheduled";
  message: string;
}> {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  const arrangement = validateArrangeDeviceHandoverPayload(request.data);
  const callerUid = request.auth.uid;
  const requestRef = database.collection("requests").doc(arrangement.request_id);
  const handoversQuery = database
    .collection("handovers")
    .where("request_id", "==", arrangement.request_id);

  return database.runTransaction(async (transaction) => {
    const requestSnapshot = await transaction.get(requestRef);
    const existingHandovers = await transaction.get(handoversQuery);
    const requestData = requestSnapshot.data();

    if (!requestSnapshot.exists || requestData?.status !== "Approved") {
      throw applicationError(
        "INVALID_STATE",
        "The borrow request is not approved for handover.",
      );
    }

    if (existingHandovers.size > 0) {
      throw applicationError(
        "INVALID_STATE",
        "The borrow request already has a handover arranged.",
      );
    }

    const borrowerId = requestData.requester_id;
    const itemId = requestData.item_id;
    if (
      typeof borrowerId !== "string" ||
      borrowerId.trim().length === 0 ||
      typeof itemId !== "string" ||
      itemId.trim().length === 0
    ) {
      throw applicationError(
        "INVALID_STATE",
        "The approved request is missing participant or inventory data.",
      );
    }

    const itemSnapshot = await transaction.get(
      database.collection("inventory").doc(itemId.trim()),
    );
    const ownerId = itemSnapshot.data()?.owner_id;
    if (
      !itemSnapshot.exists ||
      typeof ownerId !== "string" ||
      ownerId.trim().length === 0
    ) {
      throw applicationError(
        "UNAUTHORIZED_PARTICIPANT",
        "The request inventory item has no verified owner.",
      );
    }

    if (callerUid !== borrowerId && callerUid !== ownerId) {
      throw new HttpsError(
        "permission-denied",
        "Only the borrower or device owner can arrange this handover.",
        {
          applicationCode: "UNAUTHORIZED_PARTICIPANT",
          code: "UNAUTHORIZED_PARTICIPANT",
        },
      );
    }

    const handoverRef = database.collection("handovers").doc();
    transaction.create(handoverRef, {
      handover_id: handoverRef.id,
      request_id: arrangement.request_id,
      owner_id: ownerId,
      borrower_id: borrowerId,
      handover_details: arrangement.handover_details,
      status: "Scheduled",
      created_at: FieldValue.serverTimestamp(),
    });
    transaction.update(requestRef, { status: "Handover_Arranged" });

    return {
      handover_id: handoverRef.id,
      request_id: arrangement.request_id,
      status: "Scheduled",
      message: "Device handover arranged and scheduled successfully.",
    };
  });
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
  const publicationStatus =
    itemData?.publication_status ?? itemData?.status;

  if (
    !itemSnapshot.exists ||
    publicationStatus !== "Pending_Review"
  ) {
    throw applicationError(
      "INVALID_STATE",
      "The device offer is not pending review.",
    );
  }

  if (itemData?.owner_id === request.auth.uid) {
    throw applicationError(
      "PERMISSION_DENIED",
      "An Admin cannot review their own device offer.",
    );
  }

  const updateData: Record<string, unknown> = {
    status: review.review_decision,
    reviewed_by: request.auth.uid,
    reviewed_at: FieldValue.serverTimestamp(),
  };
  if (itemData?.publication_status !== undefined) {
    updateData.publication_status = review.review_decision;
    updateData.inventory_status = "Unavailable_Pending";
  }
  await itemRef.update(updateData);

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

export const reviewDeviceRequest = onCall((request) =>
  reviewDeviceRequestHandler(request),
);

export const arrangeDeviceHandover = onCall((request) =>
  arrangeDeviceHandoverHandler(request),
);

export const publishApprovedDevice = onDocumentUpdated(
  "inventory/{itemId}",
  (event) => {
    const change = event.data;
    if (
      !change ||
      (change.before.data().publication_status ?? change.before.data().status) === "Approved" ||
      (change.after.data().publication_status ?? change.after.data().status) !== "Approved"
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

    const previousStatus =
      change.before.data().publication_status ?? change.before.data().status;
    const status =
      change.after.data().publication_status ?? change.after.data().status;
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

export {
  registerUser,
  registerEntity,
  verifyEntityLicense,
  reviewEntityRegistration,
  loadHomeContent,
  searchDevices,
  filterDevices,
  getDeviceDetails,
  createDeviceOffer,
  createRequest,
  submitRequest,
  reviewBeneficiaryRequest,
  confirmDeviceHandover,
  completeDeviceReturn,
  viewDonationHistory,
  openChat,
  sendChatMessage,
  viewNotifications,
  markNotificationAsRead,
  suspendUser,
  handleReport,
  returnReminder,
} from "./operations";
