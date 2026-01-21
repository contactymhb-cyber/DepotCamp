/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * HTTP endpoint triggered by Cloud Tasks at the exact scheduled time
 * to send a specific notification
 */
exports.triggerScheduledNotification = functions.https.onRequest(async (req, res) => {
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

    console.log(`🔔 Triggering notification ${notificationId} for client ${clientUid}`);

    // Get notification document
    const notificationRef = admin.firestore().collection("scheduledNotifications").doc(notificationId);
    const notificationDoc = await notificationRef.get();

    if (!notificationDoc.exists) {
      console.log(`❌ Notification ${notificationId} not found`);
      return res.status(404).json({error: "Notification non trouvée"});
    }

    const notification = notificationDoc.data();

    // Check if notification is still pending
    if (notification.status !== "pending") {
      console.log(`⚠️  Notification ${notificationId} status is ${notification.status}, skipping`);
      return res.status(200).json({message: `Notification déjà ${notification.status}`});
    }

    // Get FCM tokens for client
    const fcmTokensSnapshot = await admin.firestore()
        .collection("fcmTokens")
        .where("uid", "==", clientUid)
        .get();

    const tokens = [];
    fcmTokensSnapshot.forEach((tokenDoc) => {
      if (tokenDoc.data().token) {
        tokens.push(tokenDoc.data().token);
      }
    });

    // Save notification to history FIRST (so we have the ID for FCM)
    let historyNotificationId = null;
    try {
      const historyNotificationRef = await admin.firestore()
          .collection("notifications")
          .add({
            title: notification.title,
            message: notification.body,
            target: "individual",
            client: clientUid,
            emailSent: false,
            fcmSent: false, // Will update after FCM sent
            chat: false,
            readByClient: false,
            type: notification.type, // Use the specific type (lavage, photoshoot, etc.)
            scheduledNotificationId: notificationId,
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
          });

      historyNotificationId = historyNotificationRef.id;

      // Create read status entry
      await admin.firestore()
          .collection("notificationReadStatus")
          .doc(`${historyNotificationRef.id}_${clientUid}`)
          .set({
            notificationId: historyNotificationRef.id,
            clientUid: clientUid,
            readByClient: false,
            readAt: null,
          });

      console.log(`Notification saved to history: ${historyNotificationRef.id}`);
    } catch (saveError) {
      console.error("Error saving notification to history:", saveError);
      // Mark as failed
      await notificationRef.update({
        status: "failed",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return res.status(500).json({error: "Erreur lors de la sauvegarde de la notification"});
    }

    if (tokens.length === 0) {
      console.log(`⚠️  No FCM tokens found for client: ${clientUid}`);
      // Mark as failed
      await notificationRef.update({
        status: "failed",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return res.status(200).json({message: "Aucun token FCM trouvé, marqué comme échec"});
    }

    // Send FCM notification with history notification ID
    const message = {
      notification: {
        title: notification.title,
        body: notification.body,
      },
      data: {
        type: notification.type,
        notificationId: historyNotificationId, // History notification ID for mobile app
        scheduledNotificationId: notificationId,
        clientUid: clientUid,
      },
      tokens: tokens,
    };

    const response = await admin.messaging().sendEachForMulticast(message);

    console.log(`📧 Sent notification ${notificationId} to ${tokens.length} tokens`);
    console.log(`✅ Success: ${response.successCount}, ❌ Failures: ${response.failureCount}`);

    const fcmSuccess = response.successCount > 0;

    // Update notification status to sent
    await notificationRef.update({
      status: "sent",
      sentAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Update fcmSent in history notification
    if (historyNotificationId) {
      await admin.firestore()
          .collection("notifications")
          .doc(historyNotificationId)
          .update({fcmSent: fcmSuccess});
    }

    console.log(`✅ Notification ${notificationId} marked as sent`);

    return res.status(200).json({
      success: true,
      message: "Notification envoyée avec succès",
      successCount: response.successCount,
      failureCount: response.failureCount,
    });
  } catch (error) {
    console.error("❌ Error triggering notification:", error);
    return res.status(500).json({
      error: "Erreur lors de l'envoi de la notification",
      details: error.message,
    });
  }
});
