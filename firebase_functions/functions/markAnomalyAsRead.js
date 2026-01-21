/**
 * Firebase Cloud Function: markAnomalyAsRead
 *
 * Marks an anomaly as read by the client
 *
 * @body {string} anomalyId - The ID of the anomaly to mark as read
 * @body {string} clientUid - The UID of the client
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

exports.markAnomalyAsRead = functions.https.onRequest(async (req, res) => {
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
    const {anomalyId, clientUid} = req.body;

    if (!anomalyId || !clientUid) {
      return res.status(400).json({
        error: "Champs requis manquants: anomalyId, clientUid",
      });
    }

    // Get anomaly
    const anomalyRef = db.collection("anomalies").doc(anomalyId);
    const anomalyDoc = await anomalyRef.get();

    if (!anomalyDoc.exists) {
      return res.status(404).json({
        error: `Anomalie avec l'ID ${anomalyId} introuvable`,
      });
    }

    const anomalyData = anomalyDoc.data();

    // Verify the anomaly belongs to the client
    if (anomalyData.clientUid !== clientUid) {
      return res.status(403).json({
        error: "Cette anomalie n'appartient pas à ce client",
      });
    }

    // Update anomaly as read
    await anomalyRef.update({
      readByClient: true,
    });

    console.log(`✅ Anomaly ${anomalyId} marked as read by client ${clientUid}`);

    return res.status(200).json({
      success: "Anomalie marquée comme lue avec succès",
    });
  } catch (error) {
    console.error("Error in markAnomalyAsRead:", error);
    return res.status(500).json({
      error: "Erreur lors du marquage de l'anomalie comme lue",
      details: error.message,
    });
  }
});
