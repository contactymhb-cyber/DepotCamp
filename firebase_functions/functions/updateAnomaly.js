/**
 * Firebase Cloud Function: updateAnomaly
 *
 * Updates an existing anomaly and sends a push notification
 *
 * @body {string} anomalyId - The ID of the anomaly to update
 * @body {string} title - The new title (optional)
 * @body {string} imageUrl - The new image URL (optional)
 * @body {string} severityLevel - The new severity level (optional)
 *
 * @returns {Object} Success response
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");

// Initialize admin if not already initialized
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const messaging = admin.messaging();

exports.updateAnomaly = functions.https.onRequest(async (req, res) => {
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
    const {anomalyId, title, imageUrl, severityLevel} = req.body;

    if (!anomalyId) {
      return res.status(400).json({
        error: "Champ manquant",
        details: "anomalyId est requis",
      });
    }

    if (!title && !imageUrl && !severityLevel) {
      return res.status(400).json({
        error: "Données insuffisantes",
        details: "Au moins title, imageUrl ou severityLevel doit être fourni",
      });
    }

    // Validate severityLevel if provided
    if (severityLevel) {
      const validSeverities = ["majeur", "moyen", "mineur"];
      if (!validSeverities.includes(severityLevel)) {
        return res.status(400).json({
          error: "Niveau de sévérité invalide",
          details: "severityLevel doit être: majeur, moyen ou mineur",
        });
      }
    }

    // Get existing anomaly
    const anomalyRef = db.collection("anomalies").doc(anomalyId);
    const anomalyDoc = await anomalyRef.get();

    if (!anomalyDoc.exists) {
      return res.status(404).json({
        error: "Anomalie introuvable",
        details: `Anomalie avec l'ID ${anomalyId} n'existe pas`,
      });
    }

    const anomalyData = anomalyDoc.data();

    // Build update data
    const updateData = {
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    if (title) {
      updateData.title = title;
    }

    if (imageUrl) {
      updateData.imageUrl = imageUrl;
    }

    if (severityLevel) {
      updateData.severityLevel = severityLevel;
    }

    // Update anomaly
    await anomalyRef.update(updateData);

    console.log(`✅ Anomaly ${anomalyId} updated successfully`);

    // Send push notification to client
    try {
      // Get client's FCM token
      const fcmTokenDoc = await db
          .collection("fcmTokens")
          .doc(anomalyData.clientUid)
          .get();

      if (fcmTokenDoc.exists) {
        const fcmToken = fcmTokenDoc.data().token;

        if (fcmToken) {
          const notificationTitle = "❌ Anomalie Mise à Jour";
          const notificationBody = title || anomalyData.title;

          const message = {
            token: fcmToken,
            notification: {
              title: notificationTitle,
              body: notificationBody,
            },
            data: {
              type: "anomaly",
              anomalyId: anomalyId,
              clientUid: anomalyData.clientUid,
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
          console.log(`✅ Notification sent to client ${anomalyData.clientUid}`);
        } else {
          console.log(`No FCM token found for client ${anomalyData.clientUid}`);
        }
      } else {
        console.log(`No FCM token doc found for cl:${anomalyData.clientUid}`);
      }
    } catch (notificationError) {
      // Log error but don't fail the function
      console.error("Error sending notification:", notificationError);
    }

    return res.status(200).json({
      success: "Anomalie mise à jour avec succès",
    });
  } catch (error) {
    console.error("Error in updateAnomaly:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour de l'anomalie",
      details: error.message,
    });
  }
});
