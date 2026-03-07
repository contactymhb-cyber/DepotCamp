const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * updateAppConfig - Updates the app_config/general Firestore document
 * with the provided fields (e.g. drawerImageUrl).
 *
 * Request body (POST):
 * {
 *   drawerImageUrl: string   // URL of the image stored in Firebase Storage
 * }
 *
 * Authorization: Only admins (users whose UID exists in the 'admins' collection)
 * can call this function.
 */
exports.updateAppConfig = functions.https.onRequest(async (req, res) => {
  // Set CORS headers
  res.set("Access-Control-Allow-Origin", "*");
  
  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    return res.status(204).send("");
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Method Not Allowed"});
  }

  // Verify admin authorization via Firebase Auth token
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({error: "Unauthorized: missing token"});
  }

  const idToken = authHeader.split("Bearer ")[1];

  let decodedToken;
  try {
    decodedToken = await admin.auth().verifyIdToken(idToken);
  } catch (error) {
    return res.status(401).json({error: "Unauthorized: invalid token"});
  }

  const uid = decodedToken.uid;

  // Check if the caller is an admin
  const adminDoc = await admin
      .firestore()
      .collection("admins")
      .doc(uid)
      .get();

  if (!adminDoc.exists) {
    return res.status(403).json({error: "Forbidden: admin access required"});
  }

  // Validate request body
  const {drawerImageUrl} = req.body;

  if (drawerImageUrl === undefined) {
    return res.status(400).json({error: "drawerImageUrl is required (can be null/empty to delete)"});
  }

  // Allow null or empty string to clear the image, otherwise it must be a string
  let finalUrl = null;
  if (drawerImageUrl !== null && typeof drawerImageUrl === "string" && drawerImageUrl.trim() !== "") {
    finalUrl = drawerImageUrl.trim();
  }

  try {
    const db = admin.firestore();
    const configRef = db.collection("app_config").doc("general");

    await configRef.set(
        {
          drawerImageUrl: finalUrl,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedBy: uid,
        },
        {merge: true},
    );

    return res.status(200).json({
      success: "App config updated successfully",
      drawerImageUrl: finalUrl,
    });
  } catch (error) {
    console.error("Error updating app config:", error);
    return res.status(500).json({
      error: "Failed to update app config",
      details: error.message,
    });
  }
});
