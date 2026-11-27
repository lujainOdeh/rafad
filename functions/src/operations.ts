import {
  FieldValue,
  Timestamp,
  getFirestore,
  type Firestore,
} from "firebase-admin/firestore";
import { getAuth } from "firebase-admin/auth";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { requireActiveAccount, requireAdmin, requireAuth, requireEntityRole } from "./auth";
import { applicationError } from "./errors";
import { attemptFcm, enqueueNotification } from "./notifications";

const db = getFirestore();

function asRecord(value: unknown): Record<string, unknown> {
  if (value === null || typeof value !== "object" || Array.isArray(value)) {
    throw applicationError("INVALID_INPUT", "Payload is required.", "invalid-argument");
  }
  return value as Record<string, unknown>;
}

function requiredString(value: unknown, field: string): string {
  if (typeof value !== "string" || value.trim().length === 0) {
    throw applicationError("INVALID_INPUT", `${field} is required.`, "invalid-argument");
  }
  return value.trim();
}

export async function registerUserHandler(
  request: CallableRequest<unknown>,
  database: Firestore = db,
) {
  const token = requireAuth(request);
  const data = asRecord(request.data);
  const email = requiredString(data.email, "email");
  if (token.email !== email) {
    throw applicationError("INVALID_INPUT", "Email must match the authenticated email.", "invalid-argument");
  }
  const fullName = requiredString(data.full_name, "full_name");
  const phone = requiredString(data.phone, "phone");
  const ref = database.collection("users").doc(request.auth!.uid);
  try {
    await database.runTransaction(async (transaction) => {
      const existing = await transaction.get(ref);
      if (existing.exists) {
        return;
      }
      transaction.create(ref, {
        uid: request.auth!.uid,
        full_name: fullName,
        email,
        phone,
        roles: ["donor"],
        status: "Active",
        account_status: "Active",
        created_at: FieldValue.serverTimestamp(),
      });
    });
  } catch (error) {
    await getAuth().deleteUser(request.auth!.uid);
    throw new HttpsError("internal", "Failed to create user profile.", {
      applicationCode: "INTERNAL_ERROR",
    });
  }
  return { uid: request.auth!.uid, status: "Active", roles: ["donor"] };
}

export async function registerEntityHandler(request: CallableRequest<unknown>) {
  const uid = requireAuth(request).email;
  if (!uid) {
    throw applicationError("INVALID_INPUT", "Authenticated account is missing.");
  }
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const type = requiredString(data.type, "type");
  if (type !== "Charity" && type !== "Zakat_Committee") {
    throw applicationError("INVALID_INPUT", "type must be Charity or Zakat_Committee.", "invalid-argument");
  }
  const name = requiredString(data.name, "name");
  const registrationSource = requiredString(data.registration_source, "registration_source");
  const licensingAuthority = requiredString(data.licensing_authority, "licensing_authority");
  const licenseFileUrl = requiredString(data.license_file_url, "license_file_url");
  const location = data.location;
  if (location === undefined || location === null) {
    throw applicationError("INVALID_INPUT", "location is required.", "invalid-argument");
  }

  let licenseExpiry: Timestamp | undefined;
  let awqafNumber: string | undefined;
  if (type === "Zakat_Committee") {
    awqafNumber = requiredString(data.awqaf_approval_number, "awqaf_approval_number");
    if (!(data.license_expiry_date instanceof Timestamp)) {
      throw applicationError("INVALID_INPUT", "license_expiry_date must be a Timestamp.", "invalid-argument");
    }
    licenseExpiry = data.license_expiry_date;
    if (licenseExpiry.toMillis() <= Date.now()) {
      throw applicationError("INVALID_INPUT", "Zakat Committee license is expired.", "invalid-argument");
    }
  }

  const entityRef = db.collection("entities").doc();
  await db.runTransaction(async (transaction) => {
    transaction.create(entityRef, {
      entity_id: entityRef.id,
      created_by_uid: request.auth!.uid,
      name,
      type,
      status: "Pending",
      verification_status: "Unverified",
      registration_source: registrationSource,
      licensing_authority: licensingAuthority,
      license_file_url: licenseFileUrl,
      location,
      created_at: FieldValue.serverTimestamp(),
    });
    if (type === "Zakat_Committee") {
      const licenseRef = db.collection("digital_licenses").doc();
      transaction.create(licenseRef, {
        license_id: licenseRef.id,
        member_uid: request.auth!.uid,
        entity_id: entityRef.id,
        awqaf_approval_number: awqafNumber,
        license_expiry_date: licenseExpiry,
        status: "Pending",
      });
    }
  });
  return { entity_id: entityRef.id, status: "Pending", verification_status: "Unverified" };
}

export async function verifyEntityHandler(request: CallableRequest<unknown>) {
  requireAdmin(request);
  const data = asRecord(request.data);
  const entityId = requiredString(data.entity_id, "entity_id");
  const ref = db.collection("entities").doc(entityId);
  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists) throw applicationError("NOT_FOUND", "Entity not found.", "not-found");
    const entity = snapshot.data()!;
    if (entity.status !== "Pending") {
      throw applicationError("INVALID_STATE", "Entity is not Pending.");
    }
    if (entity.type === "Zakat_Committee") {
      const licenseSnapshot = await transaction.get(
        db.collection("digital_licenses").where("entity_id", "==", entityId).limit(1),
      );
      if (licenseSnapshot.empty) throw applicationError("NOT_FOUND", "License not found.", "not-found");
      const expiry = licenseSnapshot.docs[0].data().license_expiry_date;
      if (!(expiry instanceof Timestamp) || expiry.toMillis() <= Date.now()) {
        throw applicationError("INVALID_STATE", "License is expired.");
      }
    }
    transaction.update(ref, {
      verification_status: data.verified === false ? "Verification_Failed" : "Verified",
    });
  });
  return { entity_id: entityId, verification_status: "Verified" };
}

export async function reviewEntityHandler(request: CallableRequest<unknown>) {
  const adminUid = requireAdmin(request);
  await requireActiveAccount(adminUid);
  const data = asRecord(request.data);
  const entityId = requiredString(data.entity_id, "entity_id");
  const decision = requiredString(data.decision, "decision");
  if (decision !== "Approve" && decision !== "Reject") {
    throw applicationError("INVALID_INPUT", "decision must be Approve or Reject.", "invalid-argument");
  }
  const rejectionReason = data.decision_notes
    ? requiredString(data.decision_notes, "decision_notes")
    : "";
  if (decision === "Reject" && !rejectionReason) {
    throw applicationError("INVALID_INPUT", "decision_notes is required for rejection.", "invalid-argument");
  }
  let approvedEntityUid: string | undefined;
  let approvedEntityType: string | undefined;

  await db.runTransaction(async (transaction) => {
    const entityRef = db.collection("entities").doc(entityId);
    const snapshot = await transaction.get(entityRef);
    if (!snapshot.exists) throw applicationError("NOT_FOUND", "Entity not found.", "not-found");
    const entity = snapshot.data()!;
    if (entity.status !== "Pending") throw applicationError("INVALID_STATE", "Entity is not Pending.");
    if (entity.created_by_uid === adminUid) {
      throw applicationError("PERMISSION_DENIED", "Admin cannot review their own entity.");
    }
    if (entity.type !== "Charity" && entity.type !== "Zakat_Committee") {
      throw applicationError("INVALID_STATE", "Invalid entity type.");
    }
    const approved = decision === "Approve";
    transaction.update(entityRef, approved
      ? { status: "Approved", reviewed_by: adminUid, reviewed_at: FieldValue.serverTimestamp() }
      : {
          status: "Rejected",
          rejection_reason: rejectionReason,
          reviewed_by: adminUid,
          reviewed_at: FieldValue.serverTimestamp(),
        });

    const licenses = await transaction.get(
      db.collection("digital_licenses").where("entity_id", "==", entityId).limit(1),
    );
    for (const license of licenses.docs) {
      transaction.update(license.ref, { status: approved ? "Approved" : "Rejected" });
    }

    const auditRef = db.collection("audit_logs").doc();
    transaction.create(auditRef, {
      log_id: auditRef.id,
      actor_id: adminUid,
      action: approved ? "APPROVE_ENTITY" : "REJECT_ENTITY",
      target_id: entityId,
      decision: decision,
      decision_at: FieldValue.serverTimestamp(),
      decision_reason: rejectionReason || null,
      entity_snapshot: entity,
    });

    if (approved) {
      approvedEntityUid = entity.created_by_uid;
      approvedEntityType = entity.type;
    }
  });

  if (approvedEntityUid && approvedEntityType) {
    await getAuth().setCustomUserClaims(approvedEntityUid, {
      entity_admin: true,
      entity_ids: [entityId],
      ...(approvedEntityType === "Zakat_Committee" ? { zakat_member: true } : {}),
    });
  }

  const entity = (await db.collection("entities").doc(entityId).get()).data();
  if (entity?.created_by_uid) {
    const key = `entity_${entityId}_${decision.toLowerCase()}`;
    await enqueueNotification(key, entity.created_by_uid, {
      event_type: "EntityReview",
      entity_id: entityId,
      title_body: `Entity registration ${decision.toLowerCase()}ed.`,
    });
  }
  return { entity_id: entityId, decision, status: decision === "Approve" ? "Approved" : "Rejected" };
}

export async function loadHomeHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const snapshot = await db.collection("inventory")
    .where("publication_status", "==", "Published")
    .where("inventory_status", "in", ["Available", "In_Entity_Stock"])
    .orderBy("available_from", "desc")
    .limit(20)
    .get();
  return snapshot.docs.map((doc) => ({ item_id: doc.id, ...doc.data() }));
}

export async function searchDevicesHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const queryText = typeof data.query_text === "string" ? data.query_text.trim().toLowerCase() : "";
  if (!queryText) return [];
  const snapshot = await db.collection("inventory")
    .where("publication_status", "==", "Published")
    .where("inventory_status", "in", ["Available", "In_Entity_Stock"])
    .where("name", ">=", queryText)
    .where("name", "<=", `${queryText}\uf8ff`)
    .orderBy("name")
    .get();
  return snapshot.docs.map((doc) => ({ item_id: doc.id, ...doc.data() }));
}

export async function filterDevicesHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  let query = db.collection("inventory")
    .where("publication_status", "==", "Published")
    .where("inventory_status", "in", ["Available", "In_Entity_Stock"]);
  if (data.category !== undefined) {
    query = query.where("category", "==", requiredString(data.category, "category"));
  }
  if (data.offer_type !== undefined) {
    const offerType = requiredString(data.offer_type, "offer_type");
    if (offerType !== "For_Donation" && offerType !== "For_Lending") {
      throw applicationError("INVALID_INPUT", "Invalid offer_type.", "invalid-argument");
    }
    query = query.where("offer_type", "==", offerType);
  }
  if (data.managing_entity_id !== undefined) {
    query = query.where("managing_entity_id", "==", requiredString(data.managing_entity_id, "managing_entity_id"));
  }
  const snapshot = await query.get();
  return snapshot.docs.map((doc) => ({ item_id: doc.id, ...doc.data() }));
}

export async function getDeviceDetailsHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const itemId = requiredString(data.item_id, "item_id");
  const snapshot = await db.collection("inventory").doc(itemId).get();
  if (!snapshot.exists) throw applicationError("NOT_FOUND", "Device not found.", "not-found");
  const item = snapshot.data()!;
  if (
    item.publication_status !== "Published" ||
    !["Available", "In_Entity_Stock"].includes(item.inventory_status)
  ) {
    throw applicationError("NOT_FOUND", "Device is not available.", "not-found");
  }
  if (item.managing_entity_id) {
    const entity = await db.collection("entities").doc(item.managing_entity_id).get();
    if (!entity.exists || entity.data()?.status !== "Approved") {
      throw applicationError("PERMISSION_DENIED", "Managing entity is not approved.");
    }
  }
  return { item_id: snapshot.id, ...item };
}

export async function createDeviceOfferHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const offerType = requiredString(data.offer_type, "offer_type");
  if (offerType !== "For_Donation" && offerType !== "For_Lending") {
    throw applicationError("INVALID_INPUT", "Invalid offer_type.", "invalid-argument");
  }
  const name = requiredString(data.name, "name").toLowerCase();
  if (offerType === "For_Lending" &&
      (typeof data.lending_duration !== "number" || data.lending_duration <= 0)) {
    throw applicationError("INVALID_LENDING_DURATION", "lending_duration is required.", "invalid-argument");
  }
  const ref = db.collection("inventory").doc();
  await ref.create({
    item_id: ref.id,
    owner_id: request.auth!.uid,
    managing_entity_id: typeof data.managing_entity_id === "string" ? data.managing_entity_id : null,
    name,
    device_type: requiredString(data.device_type, "device_type"),
    category: requiredString(data.category, "category"),
    offer_type: offerType,
    type: offerType,
    condition: requiredString(data.condition, "condition"),
    location: requiredString(data.location, "location"),
    availability: requiredString(data.availability, "availability"),
    lending_duration: typeof data.lending_duration === "number" ? data.lending_duration : null,
    image_url: requiredString(data.image_url, "image_url"),
    publication_status: "Pending_Review",
    inventory_status: "Unavailable_Pending",
    status: "Pending_Review",
    created_at: FieldValue.serverTimestamp(),
  });
  return { item_id: ref.id, publication_status: "Pending_Review", inventory_status: "Unavailable_Pending" };
}

export async function createRequestHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const requestType = requiredString(data.request_type, "request_type");
  if (!["Borrow", "Need", "Donation"].includes(requestType)) {
    throw applicationError("INVALID_INPUT", "Invalid request_type.", "invalid-argument");
  }
  const ref = db.collection("requests").doc();
  await ref.create({
    request_id: ref.id,
    requester_id: request.auth!.uid,
    request_type: requestType,
    item_id: typeof data.item_id === "string" ? data.item_id : null,
    target_entity_id: typeof data.target_entity_id === "string" ? data.target_entity_id : null,
    status: "New",
    decision_notes: null,
    details: data.details ?? null,
    created_at: FieldValue.serverTimestamp(),
  });
  return { request_id: ref.id, status: "New" };
}

export async function submitRequestHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const requestId = requiredString(data.request_id, "request_id");
  const ref = db.collection("requests").doc(requestId);
  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists) throw applicationError("NOT_FOUND", "Request not found.", "not-found");
    const value = snapshot.data()!;
    if (value.requester_id !== request.auth!.uid) {
      throw applicationError("PERMISSION_DENIED", "Only the requester can submit.");
    }
    if (value.status !== "New") throw applicationError("INVALID_STATE", "Request is not New.");
    transaction.update(ref, { status: "Pending_Review", submitted_at: FieldValue.serverTimestamp() });
  });
  return { request_id: requestId, status: "Pending_Review" };
}

export async function reviewBeneficiaryRequestHandler(request: CallableRequest<unknown>) {
  const uid = requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const requestId = requiredString(data.request_id, "request_id");
  const decision = requiredString(data.request_decision, "request_decision");
  if (decision !== "Approved" && decision !== "Rejected") {
    throw applicationError("INVALID_INPUT", "Invalid request_decision.", "invalid-argument");
  }
  const ref = db.collection("requests").doc(requestId);
  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists) throw applicationError("NOT_FOUND", "Request not found.", "not-found");
    const value = snapshot.data()!;
    if (value.status !== "Pending_Review" ||
        !["Need", "Donation"].includes(value.request_type)) {
      throw applicationError("INVALID_STATE", "Request is not pending beneficiary review.");
    }
    const entityId = value.target_entity_id;
    if (!entityId) throw applicationError("OUT_OF_SCOPE", "Request has no target entity.");
    requireEntityRole(request, entityId);
    if (decision === "Rejected" && !data.decision_notes) {
      throw applicationError("INVALID_INPUT", "decision_notes is required.", "invalid-argument");
    }
    transaction.update(ref, {
      status: decision,
      decision_notes: typeof data.decision_notes === "string" ? data.decision_notes : null,
      reviewed_by: uid,
      reviewed_at: FieldValue.serverTimestamp(),
    });
  });
  const key = `status_${requestId}_${decision}`;
  const snapshot = await ref.get();
  const requesterId = snapshot.data()?.requester_id;
  if (requesterId) {
    await enqueueNotification(key, requesterId, {
      event_type: "RequestStatus",
      request_id: requestId,
      new_status: decision,
    });
  }
  return { request_id: requestId, status: decision };
}

export async function confirmHandoverHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const requestId = requiredString(data.request_id, "request_id");
  const requestRef = db.collection("requests").doc(requestId);
  await db.runTransaction(async (transaction) => {
    const requestSnapshot = await transaction.get(requestRef);
    if (!requestSnapshot.exists) throw applicationError("NOT_FOUND", "Request not found.", "not-found");
    const value = requestSnapshot.data()!;
    if (value.status !== "Handover_Arranged") {
      throw applicationError("INVALID_STATE", "Request is not handover-arranged.");
    }
    const handovers = await transaction.get(
      db.collection("handovers").where("request_id", "==", requestId).limit(1),
    );
    if (handovers.empty) throw applicationError("NOT_FOUND", "Handover not found.", "not-found");
    const handoverRef = handovers.docs[0].ref;
    const handover = handovers.docs[0].data();
    if (request.auth!.uid !== handover.owner_id && request.auth!.uid !== handover.borrower_id) {
      throw applicationError("PERMISSION_DENIED", "Unauthorized handover participant.");
    }
    const itemRef = db.collection("inventory").doc(value.item_id);
    const item = await transaction.get(itemRef);
    if (!item.exists) throw applicationError("NOT_FOUND", "Device not found.", "not-found");
    if (!["Available", "In_Entity_Stock"].includes(item.data()?.inventory_status)) {
      throw applicationError("DEVICE_UNAVAILABLE", "Device is unavailable.");
    }
    const existingLoans = await transaction.get(
      db.collection("loans").where("item_id", "==", value.item_id).where("status", "==", "Active").limit(1),
    );
    if (!existingLoans.empty) throw applicationError("DEVICE_UNAVAILABLE", "Device already lent.");

    const confirmation = handover.handover_confirmation ?? {};
    const uid = request.auth!.uid;
    if (uid === handover.owner_id) {
      confirmation.custodian_confirmed = true;
      confirmation.custodian_confirmed_at = FieldValue.serverTimestamp();
    }
    if (uid === handover.borrower_id) {
      confirmation.recipient_confirmed = true;
      confirmation.recipient_confirmed_at = FieldValue.serverTimestamp();
    }
    transaction.update(handoverRef, {
      handover_confirmation: confirmation,
      status: confirmation.custodian_confirmed && confirmation.recipient_confirmed
        ? "Confirmed"
        : "Scheduled",
    });

    if (!confirmation.custodian_confirmed || !confirmation.recipient_confirmed) return;

    if (value.request_type === "Borrow") {
      const loanRef = db.collection("loans").doc();
      const startDate = Timestamp.now();
      const duration = typeof item.data()?.lending_duration === "number" &&
        item.data()!.lending_duration > 0
        ? item.data()!.lending_duration
        : 14;
      transaction.create(loanRef, {
        loan_id: loanRef.id,
        handover_id: handoverRef.id,
        item_id: value.item_id,
        request_id: requestId,
        owner_id: handover.owner_id,
        borrower_id: handover.borrower_id,
        status: "Active",
        start_date: startDate,
        due_date: Timestamp.fromMillis(startDate.toMillis() + duration * 86400000),
      });
      transaction.update(itemRef, { inventory_status: "Lent_Out", status: "Lent_Out" });
      transaction.update(requestRef, { status: "Active" });
    } else {
      transaction.update(itemRef, {
        inventory_status: "Donated",
        status: "Donated",
        publication_status: "Removed",
      });
      transaction.update(requestRef, { status: "Completed" });
    }
  });
  return { request_id: requestId, status: "Confirmed" };
}

export async function completeReturnHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const loanId = requiredString(data.loan_id, "loan_id");
  await db.runTransaction(async (transaction) => {
    const loanRef = db.collection("loans").doc(loanId);
    const loanSnapshot = await transaction.get(loanRef);
    if (!loanSnapshot.exists) throw applicationError("NOT_FOUND", "Loan not found.", "not-found");
    const loan = loanSnapshot.data()!;
    if (loan.status !== "Active") throw applicationError("LOAN_NOT_ACTIVE", "Loan is not active.");
    if (![loan.owner_id, loan.borrower_id].includes(request.auth!.uid)) {
      throw applicationError("PERMISSION_DENIED", "Unauthorized return confirmation.");
    }
    const itemRef = db.collection("inventory").doc(loan.item_id);
    const itemSnapshot = await transaction.get(itemRef);
    if (!itemSnapshot.exists) throw applicationError("NOT_FOUND", "Device not found.", "not-found");
    const item = itemSnapshot.data()!;
    const inventoryStatus = item.managing_entity_id
      ? "In_Entity_Stock"
      : "Available";
    transaction.update(loanRef, { status: "Completed", returned_at: FieldValue.serverTimestamp() });
    transaction.update(itemRef, { inventory_status: inventoryStatus, status: inventoryStatus });
    transaction.update(db.collection("requests").doc(loan.request_id), { status: "Completed" });
  });
  return { loan_id: loanId, status: "Completed" };
}

export async function viewDonationHistoryHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const snapshot = await db.collection("financial_donations")
    .where("donor_id", "==", request.auth!.uid)
    .where("is_anonymous", "==", false)
    .orderBy("created_at", "desc")
    .get();
  const donations = snapshot.docs.map((doc) => ({ donation_id: doc.id, ...doc.data() }));
  const totalAmount = donations.reduce((sum, donation) => {
    const amount = (donation as Record<string, unknown>).amount;
    return sum + (typeof amount === "number" ? amount : 0);
  }, 0);
  return { donations, count: donations.length, totalAmount };
}

export async function openChatHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const conversationId = requiredString(data.conversation_id ?? data.request_id, "conversation_id");
  const snapshot = await db.collection("conversations").doc(conversationId).get();
  if (!snapshot.exists) throw applicationError("NOT_FOUND", "Conversation not found.", "not-found");
  if (!snapshot.data()?.participants?.includes(request.auth!.uid)) {
    throw applicationError("PERMISSION_DENIED", "User is not a participant.");
  }
  const messages = await db.collection("conversations").doc(conversationId)
    .collection("messages").orderBy("created_at").get();
  return {
    conversation_id: conversationId,
    ...snapshot.data(),
    messages: messages.docs.map((doc) => ({ message_id: doc.id, ...doc.data() })),
  };
}

export async function sendChatMessageHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const conversationId = requiredString(data.conversation_id ?? data.request_id, "conversation_id");
  const body = requiredString(data.body, "body");
  if (body.length > 2000) throw applicationError("INVALID_INPUT", "Message is too long.", "invalid-argument");
  const conversationRef = db.collection("conversations").doc(conversationId);
  const conversation = await conversationRef.get();
  if (!conversation.exists || !conversation.data()?.participants?.includes(request.auth!.uid)) {
    throw applicationError("PERMISSION_DENIED", "User is not a participant.");
  }
  const messageRef = conversationRef.collection("messages").doc();
  await db.runTransaction(async (transaction) => {
    transaction.create(messageRef, {
      sender_id: request.auth!.uid,
      body,
      created_at: FieldValue.serverTimestamp(),
    });
    transaction.update(conversationRef, { last_message_at: FieldValue.serverTimestamp() });
  });
  const recipients = (conversation.data()?.participants as string[]).filter(
    (participant) => participant !== request.auth!.uid,
  );
  for (const recipient of recipients) {
    await enqueueNotification(`msg_${messageRef.id}_${recipient}`, recipient, {
      event_type: "NewComment",
      conversation_id: conversationId,
      message_id: messageRef.id,
    });
  }
  return { message_id: messageRef.id, conversation_id: conversationId };
}

export async function viewNotificationsHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const snapshot = await db.collection("notifications")
    .where("recipient_id", "==", request.auth!.uid)
    .orderBy("created_at", "desc")
    .get();
  return snapshot.docs.map((doc) => ({ notification_id: doc.id, ...doc.data() }));
}

export async function markNotificationReadHandler(request: CallableRequest<unknown>) {
  requireAuth(request);
  await requireActiveAccount(request.auth!.uid);
  const data = asRecord(request.data);
  const notificationId = requiredString(data.notification_id, "notification_id");
  const ref = db.collection("notifications").doc(notificationId);
  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists) throw applicationError("NOT_FOUND", "Notification not found.", "not-found");
    const recipientId = snapshot.data()?.recipient_id ?? snapshot.data()?.recipient_uid;
    if (recipientId !== request.auth!.uid) {
      throw applicationError("PERMISSION_DENIED", "Notification belongs to another recipient.");
    }
    transaction.update(ref, { read: true, is_read: true, read_at: FieldValue.serverTimestamp() });
  });
  return { notification_id: notificationId, read: true };
}

export async function suspendUserHandler(request: CallableRequest<unknown>) {
  const adminUid = requireAdmin(request);
  await requireActiveAccount(adminUid);
  const data = asRecord(request.data);
  const targetUid = requiredString(data.user_id, "user_id");
  const reason = requiredString(data.suspension_reason, "suspension_reason");
  if (targetUid === adminUid) {
    throw applicationError("PERMISSION_DENIED", "Admin cannot suspend their own account.");
  }
  const ref = db.collection("users").doc(targetUid);
  const snapshot = await ref.get();
  if (!snapshot.exists) throw applicationError("NOT_FOUND", "User not found.", "not-found");
  await db.runTransaction(async (transaction) => {
    transaction.update(ref, {
      status: "Suspended",
      account_status: "Suspended",
      suspended_by: adminUid,
      suspended_at: FieldValue.serverTimestamp(),
      suspension_reason: reason,
    });
  });
  await getAuth().updateUser(targetUid, { disabled: true });
  await getAuth().revokeRefreshTokens(targetUid);
  return { user_id: targetUid, status: "Suspended" };
}

export async function handleReportHandler(request: CallableRequest<unknown>) {
  const adminUid = requireAdmin(request);
  await requireActiveAccount(adminUid);
  const data = asRecord(request.data);
  const reportId = requiredString(data.report_id, "report_id");
  const decision = requiredString(data.decision, "decision");
  if (!["Content_Removed", "Dismissed", "No_Action"].includes(decision)) {
    throw applicationError("INVALID_INPUT", "Invalid report decision.", "invalid-argument");
  }
  await db.runTransaction(async (transaction) => {
    const reportRef = db.collection("reports").doc(reportId);
    const reportSnapshot = await transaction.get(reportRef);
    if (!reportSnapshot.exists) throw applicationError("NOT_FOUND", "Report not found.", "not-found");
    const report = reportSnapshot.data()!;
    if (decision === "Content_Removed" && report.target_type === "inventory") {
      const targetRef = db.collection("inventory").doc(report.target_id);
      transaction.update(targetRef, {
        publication_status: "Removed",
        inventory_status: "Unavailable",
        status: "Removed",
      });
    }
    transaction.update(reportRef, {
      status: "Handled",
      decision,
      reviewed_by: adminUid,
      reviewed_at: FieldValue.serverTimestamp(),
    });
  });
  return { report_id: reportId, decision, status: "Handled" };
}

export const registerUser = onCall((request) => registerUserHandler(request));
export const registerEntity = onCall(registerEntityHandler);
export const verifyEntityLicense = onCall(verifyEntityHandler);
export const reviewEntityRegistration = onCall(reviewEntityHandler);
export const loadHomeContent = onCall(loadHomeHandler);
export const searchDevices = onCall(searchDevicesHandler);
export const filterDevices = onCall(filterDevicesHandler);
export const getDeviceDetails = onCall(getDeviceDetailsHandler);
export const createDeviceOffer = onCall(createDeviceOfferHandler);
export const createRequest = onCall(createRequestHandler);
export const submitRequest = onCall(submitRequestHandler);
export const reviewBeneficiaryRequest = onCall(reviewBeneficiaryRequestHandler);
export const confirmDeviceHandover = onCall(confirmHandoverHandler);
export const completeDeviceReturn = onCall(completeReturnHandler);
export const viewDonationHistory = onCall(viewDonationHistoryHandler);
export const openChat = onCall(openChatHandler);
export const sendChatMessage = onCall(sendChatMessageHandler);
export const viewNotifications = onCall(viewNotificationsHandler);
export const markNotificationAsRead = onCall(markNotificationReadHandler);
export const suspendUser = onCall(suspendUserHandler);
export const handleReport = onCall(handleReportHandler);

export const returnReminder = onSchedule("every 24 hours", async () => {
  const tomorrow = Date.now() + 86400000;
  const snapshot = await db.collection("loans").where("status", "==", "Active").get();
  for (const loan of snapshot.docs) {
    const data = loan.data();
    if (!(data.due_date instanceof Timestamp)) continue;
    const due = data.due_date.toMillis();
    if (due < tomorrow - 3600000 || due > tomorrow + 3600000) continue;
    const key = `reminder_${loan.id}_${data.due_date.toDate().toISOString().slice(0, 10)}`;
    await enqueueNotification(key, data.borrower_id, {
      event_type: "ReturnReminder",
      loan_id: loan.id,
      due_date: data.due_date,
    });
  }
});
