import { HttpsError } from "firebase-functions/v2/https";

export function applicationError(
  code:
    | "INVALID_INPUT"
    | "INVALID_STATE"
    | "NOT_FOUND"
    | "PERMISSION_DENIED"
    | "OUT_OF_SCOPE"
    | "INVALID_LENDING_DURATION"
    | "DEVICE_UNAVAILABLE"
    | "LOAN_NOT_ACTIVE"
    | "TRANSACTION_FAILED",
  message: string,
  httpsCode:
    | "invalid-argument"
    | "failed-precondition"
    | "not-found"
    | "permission-denied"
    | "aborted" = "failed-precondition",
): HttpsError {
  return new HttpsError(httpsCode, message, {
    applicationCode: code,
    code,
  });
}
