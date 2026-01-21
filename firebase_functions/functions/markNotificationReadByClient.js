/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.markNotificationReadByClient = functions.https.onRequest(async (req, res) => {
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
    const {notificationId, clientUid} = req.body;

    // Validate required fields
    if (!notificationId || !clientUid) {
      return res.status(400).json({
        error: "notificationId et clientUid sont requis",
      });
    }

    const db = admin.firestore();

    // Get the notification document
    const notificationDoc = await db.collection("notifications").doc(notificationId).get();

    if (!notificationDoc.exists) {
      return res.status(404).json({
        error: "Notification non trouvée",
      });
    }

    const notificationData = notificationDoc.data();
    const target = notificationData.target;

    // Verify client has permission to mark this notification as read
    if (target === "individual") {
      // For individual notifications, verify the client matches
      const clientDoc = await db.collection("clients").doc(clientUid).get();
      if (!clientDoc.exists) {
        return res.status(404).json({
          error: "Client non trouvé",
        });
      }
      const clientEmail = clientDoc.data().email;

      if (notificationData.client !== clientEmail) {
        return res.status(403).json({
          error: "Vous n'avez pas la permission de marquer cette notification comme lue",
        });
      }

      // Update readByClient in the notification document
      await notificationDoc.ref.update({
        readByClient: true,
      });
    } else if (target === "all" || target === "enVente" || target === "vendu") {
      // For group notifications, just verify the client exists
      const clientDoc = await db.collection("clients").doc(clientUid).get();
      if (!clientDoc.exists) {
        return res.status(404).json({
          error: "Client non trouvé",
        });
      }

      // For group notifications with vehicleStatus target, verify client has matching status
      if (target === "enVente" || target === "vendu") {
        const clientData = clientDoc.data();
        if (clientData.vehicleStatus !== target) {
          return res.status(403).json({
            error: "Cette notification n'était pas destinée à ce client",
          });
        }
      }
    } else if (target === "support") {
      // Support notifications are not for clients
      return res.status(403).json({
        error: "Cette notification est destinée au support, pas aux clients",
      });
    } else {
      return res.status(400).json({
        error: "Type de notification invalide",
      });
    }

    // Update or create the notificationReadStatus document
    const readStatusDocId = `${notificationId}_${clientUid}`;
    await db.collection("notificationReadStatus")
        .doc(readStatusDocId)
        .set({
          notificationId: notificationId,
          clientUid: clientUid,
          readByClient: true,
          readAt: admin.firestore.FieldValue.serverTimestamp(),
        }, {merge: true});

    return res.status(200).json({
      success: "Notification marquée comme lue",
      notificationId: notificationId,
      clientUid: clientUid,
    });
  } catch (error) {
    console.error("Error marking notification as read:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour de la notification",
      details: error.message,
    });
  }
});

