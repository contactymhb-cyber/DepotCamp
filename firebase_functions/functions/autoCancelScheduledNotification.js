/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * HTTP endpoint triggered by Cloud Tasks 1 minute after scheduled time
 * to auto-cancel pending notifications
 */
exports.autoCancelScheduledNotification = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {notificationId, clientUid} = req.body;

    if (!notificationId || !clientUid) {
      return res.status(400).json({error: "notificationId et clientUid requis"});
    }

    console.log(`⏰ Auto-cancelling notification ${notificationId} for client ${clientUid}`);

    // Get notification document
    const notificationRef = admin.firestore().collection("scheduledNotifications").doc(notificationId);
    const notificationDoc = await notificationRef.get();

    if (!notificationDoc.exists) {
      console.log(`❌ Notification ${notificationId} not found`);
      return res.status(404).json({error: "Notification non trouvée"});
    }

    const notification = notificationDoc.data();

    // Only cancel if still pending
    if (notification.status === "pending") {
      await notificationRef.update({
        status: "cancelled",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      console.log(`✅ Notification ${notificationId} auto-cancelled`);
      return res.status(200).json({
        success: true,
        message: "Notification annulée automatiquement",
      });
    } else {
      console.log(`⚠️  Notification ${notificationId} already ${notification.status}, no action needed`);
      return res.status(200).json({
        message: `Notification déjà ${notification.status}`,
      });
    }
  } catch (error) {
    console.error("❌ Error auto-cancelling notification:", error);
    return res.status(500).json({
      error: "Erreur lors de l'annulation automatique",
      details: error.message,
    });
  }
});
