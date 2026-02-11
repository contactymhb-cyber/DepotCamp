/**
 * Firebase Cloud Function: addAnomaly
 *
 * Creates a new anomaly for a client and sends a push notification
 *
 * @body {string} clientUid - The UID of the client
 * @body {string} clientEmail - The email of the client
 * @body {string} title - The title of the anomaly
 * @body {string} imageUrl - The Firebase Storage URL of the anomaly image
 * @body {string} severityLevel - The severity level (majeur, moyen, mineur)
 * @body {string} createdBy - The admin email who created the anomaly
 *
 * @returns {Object} Success response with anomaly ID
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");

// Initialize admin if not already initialized
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const messaging = admin.messaging();

exports.addAnomaly = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow POST requests
  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    // Validate required fields
    const {clientUid, clientEmail, title, imageUrl, severityLevel,
      createdBy} = req.body;

    if (!clientUid || !clientEmail || !title || !imageUrl ||
        !severityLevel) {
      return res.status(400).json({
        error: "Champs manquants",
        details: "clientUid, clientEmail, title, imageUrl, " +
          "severityLevel sont requis",
      });
    }

    // Validate severityLevel
    const validSeverities = ["majeur", "moyen", "mineur"];
    if (!validSeverities.includes(severityLevel)) {
      return res.status(400).json({
        error: "Niveau de sévérité invalide",
        details: "severityLevel doit être: majeur, moyen ou mineur",
      });
    }

    // Check if client has less than 20 anomalies
    const existingAnomalies = await db
        .collection("anomalies")
        .where("clientUid", "==", clientUid)
        .get();

    if (existingAnomalies.size >= 20) {
      return res.status(400).json({
        error: "Limite atteinte",
        details: "Le client a atteint la limite maximale de 20 anomalies",
      });
    }

    // Create anomaly document
    const anomalyData = {
      title,
      imageUrl,
      clientEmail,
      clientUid,
      severityLevel,
      readByClient: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      createdBy: createdBy || "Admin",
    };

    const anomalyRef = await db.collection("anomalies").add(anomalyData);

    console.log(`✅ Anomaly created with ID: ${anomalyRef.id}`);

    // Send push notification to client
    try {
      // Get client's FCM token
      const fcmTokenDoc = await db.collection("fcmTokens").doc(clientUid).get();

      if (fcmTokenDoc.exists) {
        const fcmToken = fcmTokenDoc.data().token;

        if (fcmToken) {
          const message = {
            token: fcmToken,
            notification: {
              title: "❌ Anomalie Détectée",
              body: title,
            },
            data: {
              type: "anomaly",
              anomalyId: anomalyRef.id,
              clientUid: clientUid,
            },
            android: {
              priority: "high",
              notification: {
                sound: "default",
                channelId: "depotcamp_channel",
              },
            },
            apns: {
              payload: {
                aps: {
                  sound: "default",
                  badge: 1,
                },
              },
            },
          };

          await messaging.send(message);
          console.log(`✅ Notification sent to client ${clientUid}`);
        } else {
          console.log(`⚠️ No FCM token found for client ${clientUid}`);
        }
      } else {
        console.log(`⚠️ No FCM token document found for client ${clientUid}`);
      }
    } catch (notificationError) {
      // Log error but don't fail the function
      console.error("Error sending notification:", notificationError);
    }

    return res.status(200).json({
      success: "Anomalie créée avec succès",
      anomalyId: anomalyRef.id,
    });
  } catch (error) {
    console.error("Error in addAnomaly:", error);
    return res.status(500).json({
      error: "Erreur lors de la création de l'anomalie",
      details: error.message,
    });
  }
});
