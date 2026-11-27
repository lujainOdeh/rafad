import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";

export async function enqueueNotification(
  idempotencyKey: string,
  recipientId: string,
  payload: Record<string, unknown>,
): Promise<{ created: boolean; notificationId: string }> {
  const db = getFirestore();
  const ref = db.collection("notifications").doc(idempotencyKey);
  return db.runTransaction(async (transaction) => {
    const existing = await transaction.get(ref);
    if (existing.exists) {
      return { created: false, notificationId: ref.id };
    }
    transaction.create(ref, {
      notification_id: ref.id,
      recipient_id: recipientId,
      recipient_uid: recipientId,
      idempotency_key: idempotencyKey,
      read: false,
      is_read: false,
      created_at: FieldValue.serverTimestamp(),
      delivery_status: "Pending",
      ...payload,
    });
    return { created: true, notificationId: ref.id };
  });
}

export async function attemptFcm(
  recipientId: string,
  title: string,
  body: string,
): Promise<void> {
  try {
    const db = getFirestore();
    const user = await db.collection("users").doc(recipientId).get();
    const tokens = user.data()?.fcm_tokens;
    if (!Array.isArray(tokens) || tokens.length === 0) {
      return;
    }
    const validTokens = tokens.filter(
      (token): token is string =>
        typeof token === "string" && token.trim().length > 0,
    );
    if (validTokens.length === 0) {
      return;
    }
    await getMessaging().sendEachForMulticast({
      tokens: validTokens,
      notification: { title, body },
    });
  } catch {
    // Notification delivery is decoupled from successful database decisions.
  }
}
