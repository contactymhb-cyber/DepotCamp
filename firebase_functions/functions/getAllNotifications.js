/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.getAllNotifications = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "GET");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow GET requests
  if (req.method !== "GET") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    // Get all notifications from Firestore
    const notificationsSnapshot = await admin.firestore()
        .collection("notifications")
        .orderBy("timestamp", "desc")
        .get();

    // Check if collection is empty
    if (notificationsSnapshot.empty) {
      return res.status(200).json({
        data: [],
      });
    }

    // Map documents to array
    const notifications = [];
    notificationsSnapshot.forEach((doc) => {
      const notificationData = doc.data();
      notifications.push({
        id: doc.id,
        ...notificationData,
        timestamp: notificationData.timestamp.toDate() || notificationData.timestamp,
      });
    });

    return res.status(200).json({
      data: notifications,
    });
  } catch (error) {
    console.error("Error fetching notifications:", error);
    return res.status(500).json({
      error: "Erreur lors de la récupération des notifications",
    });
  }
});
