const { initializeApp, getApps } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

if (getApps().length === 0) {
  initializeApp();
}

const uid = "UB05e6nfN1eAP0X3x71I97IgWPJ2";

async function bootstrap() {
  await getAuth().setCustomUserClaims(uid, {
    admin: true,
    roles: ["admin"],
  });
  await getFirestore().collection("users").doc(uid).set({
    uid,
    roles: ["admin"],
  }, { merge: true });
  await getAuth().revokeRefreshTokens(uid);
  console.log(`Admin bootstrap completed for ${uid}`);
}

bootstrap().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
