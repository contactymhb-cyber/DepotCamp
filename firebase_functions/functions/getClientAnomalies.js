/**
 * Firebase Cloud Function: getClientAnomalies
 *
 * Fetches all anomalies for a specific client
 *
 * @query {string} clientUid - The UID of the client
 *
 * @returns {Array} List of anomalies
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");

// Initialize Firebase Admin if not already initialized
if (!admin.apps.length) {
  admin.initializeApp();
}

exports.getClientAnomalies = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "GET");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow GET requests
  if (req.method !== "GET") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    // Get clientUid from query parameters
    const clientUid = req.query.clientUid;

    if (!clientUid) {
      return res.status(400).json({
        error: "Paramètre manquant",
        details: "clientUid est requis",
      });
    }

    // Fetch anomalies for the client
    const anomaliesSnapshot = await admin.firestore()
        .collection("anomalies")
        .where("clientUid", "==", clientUid)
        .orderBy("createdAt", "desc")
        .get();

    // Check if collection is empty
    if (anomaliesSnapshot.empty) {
      return res.status(200).json({
        data: [],
        count: 0,
      });
    }

    // Map documents to array
    const anomalies = [];
    anomaliesSnapshot.forEach((doc) => {
      const anomalyData = doc.data();
      anomalies.push({
        id: doc.id,
        ...anomalyData,
        // Convert Firestore Timestamp to ISO string for JSON serialization
        createdAt: anomalyData.createdAt?.toDate().toISOString() || null,
        updatedAt: anomalyData.updatedAt?.toDate().toISOString() || null,
      });
    });

    return res.status(200).json({
      data: anomalies,
      count: anomalies.length,
    });
  } catch (error) {
    console.error("Error fetching anomalies:", error);
    return res.status(500).json({
      error: "Erreur lors de la récupération des anomalies",
      details: error.message,
    });
  }
});

