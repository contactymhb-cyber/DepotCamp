/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * Get all scheduled notifications for a client
 * Returns all notifications ordered by scheduleTime descending
 */
exports.getClientScheduledNotifications = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "GET");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "GET") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {clientUid} = req.query;

    // Validate required field
    if (!clientUid) {
      return res.status(400).json({
        error: "clientUid est requis",
      });
    }

    // Get all notifications for client
    const notificationsSnapshot = await admin.firestore()
        .collection("scheduledNotifications")
        .where("clientUid", "==", clientUid)
        .orderBy("scheduleTime", "desc")
        .get();

    const notifications = [];
    notificationsSnapshot.forEach((doc) => {
      const notification = doc.data();
      notifications.push({
        notificationId: notification.notificationId,
        clientUid: notification.clientUid,
        title: notification.title,
        body: notification.body,
        type: notification.type,
        scheduleTime: notification.scheduleTime?.toDate().toISOString(),
        status: notification.status,
        createdAt: notification.createdAt?.toDate().toISOString(),
        updatedAt: notification.updatedAt?.toDate().toISOString(),
        sentAt: notification.sentAt?.toDate().toISOString() || null,
      });
    });

    console.log(`Retrieved ${notifications.length} notifications for client: ${clientUid}`);

    return res.status(200).json({
      notifications: notifications,
      count: notifications.length,
    });
  } catch (error) {
    console.error("Error getting scheduled notifications:", error);
    return res.status(500).json({
      error: "Erreur lors de la récupération des notifications",
      details: error.message,
    });
  }
});
