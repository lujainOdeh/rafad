import { getAuth, type DecodedIdToken } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";

export function requireAuth(request: CallableRequest<unknown>): DecodedIdToken {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }
  return request.auth.token;
}

export function hasRole(token: DecodedIdToken, role: string): boolean {
  const roles = token.roles;
  return (
    token.admin === true ||
    (Array.isArray(roles) &&
      roles.some((item) => typeof item === "string" && item === role))
  );
}

export function requireAdmin(request: CallableRequest<unknown>): string {
  requireAuth(request);
  if (!request.auth || !hasRole(request.auth.token, "admin")) {
    throw new HttpsError("permission-denied", "Admin access is required.", {
      applicationCode: "PERMISSION_DENIED",
    });
  }
  return request.auth.uid;
}

export function requireEntityRole(
  request: CallableRequest<unknown>,
  entityId: string,
): string {
  requireAuth(request);
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }
  const token = request.auth.token;
  const entityAdmin = token.entity_admin === true;
  const allowedEntities = token.entity_ids;
  const scoped =
    Array.isArray(allowedEntities) && allowedEntities.includes(entityId);
  if (!entityAdmin || (allowedEntities !== undefined && !scoped)) {
    throw new HttpsError("permission-denied", "Entity access is required.", {
      applicationCode: "PERMISSION_DENIED",
    });
  }
  return request.auth.uid;
}

export async function requireActiveAccount(uid: string): Promise<void> {
  const db = getFirestore();
  const auth = getAuth();
  const [userSnapshot, authUser] = await Promise.all([
    db.collection("users").doc(uid).get(),
    auth.getUser(uid),
  ]);
  if (authUser.disabled) {
    throw new HttpsError("permission-denied", "Account is disabled.", {
      applicationCode: "ACCOUNT_DISABLED",
    });
  }
  const user = userSnapshot.data();
  if (
    user?.status === "Suspended" ||
    user?.account_status === "Suspended"
  ) {
    throw new HttpsError("permission-denied", "Account is suspended.", {
      applicationCode: "ACCOUNT_DISABLED",
    });
  }
}
