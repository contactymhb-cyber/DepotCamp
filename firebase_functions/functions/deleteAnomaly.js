/**
 * Firebase Cloud Function: deleteAnomaly
 *
 * Deletes an anomaly (does not send notification)
 *
 * @body {string} anomalyId - The ID of the anomaly to delete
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

exports.deleteAnomaly = functions.https.onRequest(async (req, res) => {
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
    const {anomalyId} = req.body;

    if (!anomalyId) {
      return res.status(400).json({
        error: "Champ manquant",
        details: "anomalyId est requis",
      });
    }

    // Check if anomaly exists
    const anomalyRef = db.collection("anomalies").doc(anomalyId);
    const anomalyDoc = await anomalyRef.get();

    if (!anomalyDoc.exists) {
      return res.status(404).json({
        error: "Anomalie introuvable",
        details: `Anomalie avec l'ID ${anomalyId} n'existe pas`,
      });
    }

    // Delete anomaly
    await anomalyRef.delete();

    console.log(`✅ Anomaly ${anomalyId} deleted successfully`);

    return res.status(200).json({
      success: "Anomalie supprimée avec succès",
    });
  } catch (error) {
    console.error("Error in deleteAnomaly:", error);
    return res.status(500).json({
      error: "Erreur lors de la suppression de l'anomalie",
      details: error.message,
    });
  }
});
