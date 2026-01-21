const functions = require("firebase-functions");
const admin = require("firebase-admin");

// Initialize Firebase Admin if not already initialized
if (!admin.apps.length) {
  admin.initializeApp();
}

exports.getAllClients = functions.https.onRequest(async (req, res) => {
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
    // Get all clients from Firestore
    const clientsSnapshot = await admin.firestore()
        .collection("clients")
        .get();

    // Check if collection is empty
    if (clientsSnapshot.empty) {
      return res.status(200).json({
        data: [],
      });
    }

    // Map documents to array
    const clients = [];
    clientsSnapshot.forEach((doc) => {
      const clientData = doc.data();
      // Remove timestamps for cleaner output
      delete clientData.createdAt;
      delete clientData.updatedAt;
      clients.push(clientData);
    });

    return res.status(200).json({
      data: clients,
    });
  } catch (error) {
    console.error("Error fetching clients:", error);
    return res.status(500).json({
      error: "Erreur lors de la récupération des clients",
      details: error.message,
    });
  }
});
