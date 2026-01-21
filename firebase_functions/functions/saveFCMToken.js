/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.saveFCMToken = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow POST requests
  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {uid, token, email, isAdmin} = req.body;

    // Validate required fields
    if (!uid || !token || !email) {
      return res.status(400).json({
        error: "UID, email et token sont requis",
      });
    }

    // Prepare data to save
    const tokenData = {
      uid: uid,
      email: email,
      token: token,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    // Only add isAdmin field if explicitly set to true
    if (isAdmin === true) {
      tokenData.isAdmin = true;
    }

    // Save or update FCM token in Firestore
    await admin.firestore()
        .collection("fcmTokens")
        .doc(uid)
        .set(tokenData, {merge: true}); // Use merge to preserve other fields if they exist

    console.log(`FCM token saved for ${isAdmin ? "admin" : "user"}:`, uid);

    return res.status(200).json({
      success: "Token FCM enregistré avec succès",
      uid: uid,
      isAdmin: isAdmin === true,
    });
  } catch (error) {
    console.error("Error saving FCM token:", error);
    return res.status(500).json({
      error: "Erreur lors de l'enregistrement du token FCM",
    });
  }
});
