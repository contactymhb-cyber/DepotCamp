/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.getClientNotifications = functions.https.onRequest(async (req, res) => {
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
    const {uid, email} = req.body;

    // Check if at least one identifier is provided
    if (!uid && !email) {
      return res.status(400).json({
        error: "Identifiant manquant",
        details: "L'UID ou l'email du client doit être fourni",
      });
    }

    let clientDoc;
    let clientEmail;
    let clientUid;

    // Fetch client information
    if (uid) {
      // Get client by UID
      clientDoc = await admin.firestore()
          .collection("clients")
          .doc(uid)
          .get();

      if (!clientDoc.exists) {
        return res.status(404).json({
          error: "Client non trouvé",
          details: `Aucun client trouvé avec l'UID: ${uid}`,
        });
      }

      clientEmail = clientDoc.data().email;
      clientUid = uid;
    } else {
      // Get client by email
      const clientSnapshot = await admin.firestore()
          .collection("clients")
          .where("email", "==", email)
          .limit(1)
          .get();

      if (clientSnapshot.empty) {
        return res.status(404).json({
          error: "Client non trouvé",
          details: `Aucun client trouvé avec l'email: ${email}`,
        });
      }

      clientDoc = clientSnapshot.docs[0];
      clientEmail = email;
      clientUid = clientDoc.id;
    }

    const clientData = clientDoc.data();
    const vehicleStatus = clientData.vehicleStatus;

    // Validate vehicleStatus
    if (!vehicleStatus) {
      console.warn(`Client ${clientUid} has no vehicleStatus`);
    }

    // Fetch all notifications
    const notificationsSnapshot = await admin.firestore()
        .collection("notifications")
        .orderBy("timestamp", "desc")
        .get();

    // Filter notifications based on criteria
    const notifications = [];

    for (const doc of notificationsSnapshot.docs) {
      const notificationData = doc.data();
      const target = notificationData.target;

      // Include notification if:
      // 1. Target is "all"
      // 2. Target is "individual" and client field matches clientEmail
      // 3. Target matches the client's vehicleStatus
      // Exclude notifications with target "support" (those are for admins only)
      if (
        target === "all" ||
        (target === "individual" && notificationData.client === clientEmail) ||
        (vehicleStatus && target === vehicleStatus)
      ) {
        // Prepare notification object
        const notification = {
          id: doc.id,
          ...notificationData,
          timestamp: notificationData.timestamp ?
            (notificationData.timestamp.toDate ? notificationData.timestamp.toDate() : notificationData.timestamp) :
            null,
        };

        // Check read status
        // For individual/chat notifications, readByClient is in the notification document
        // For group notifications, check notificationReadStatus collection
        if (target === "individual") {
          // Individual notification - readByClient is directly in the document
          notification.readByClient = notificationData.readByClient ?? false;
        } else {
          // Group notification - check notificationReadStatus collection
          const readStatusDoc = await admin.firestore()
              .collection("notificationReadStatus")
              .doc(`${doc.id}_${clientUid}`)
              .get();

          if (readStatusDoc.exists) {
            notification.readByClient = readStatusDoc.data().readByClient ?? false;
          } else {
            // If no read status document exists, default to false
            notification.readByClient = false;
          }
        }

        notifications.push(notification);
      }
    }

    return res.status(200).json({
      data: notifications,
    });
  } catch (error) {
    console.error("Error fetching client notifications:", error);
    return res.status(500).json({
      error: "Erreur lors de la récupération des notifications",
      details: error.message,
    });
  }
});
