/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * Permanently delete a scheduled notification from database
 * Can only delete cancelled or sent notifications
 * Cannot delete pending or failed notifications
 */
exports.deleteScheduledNotification = functions.https.onRequest(async (req, res) => {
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

    // Validate required fields
    if (!notificationId || !clientUid) {
      return res.status(400).json({
        error: "notificationId et clientUid sont requis",
      });
    }

    // Get notification
    const notificationRef = admin.firestore().collection("scheduledNotifications").doc(notificationId);
    const notificationDoc = await notificationRef.get();

    if (!notificationDoc.exists) {
      return res.status(404).json({error: "Notification non trouvée"});
    }

    const notification = notificationDoc.data();

    // Verify notification belongs to client
    if (notification.clientUid !== clientUid) {
      return res.status(403).json({error: "Cette notification n'appartient pas à ce client"});
    }

    // Check if notification can be deleted - only cancelled or sent notifications can be permanently deleted
    if (notification.status !== "cancelled" && notification.status !== "sent") {
      return res.status(400).json({
        error: `Impossible de supprimer une notification avec le statut "${notification.status}". Seules les notifications annulées ou envoyées peuvent être supprimées définitivement.`,
      });
    }

    // Permanently delete the notification document
    await notificationRef.delete();

    console.log(`Scheduled notification permanently deleted: ${notificationId}`);

    return res.status(200).json({
      success: "Notification supprimée définitivement",
      notificationId: notificationId,
    });
  } catch (error) {
    console.error("Error deleting scheduled notification:", error);
    return res.status(500).json({
      error: "Erreur lors de la suppression de la notification",
      details: error.message,
    });
  }
});
