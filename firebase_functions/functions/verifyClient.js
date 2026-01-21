/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.verifyClient = functions.https.onRequest(async (req, res) => {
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
    const {uid} = req.body;

    // Validate required field
    if (!uid || typeof uid !== "string" || uid.trim().length === 0) {
      return res.status(400).json({
        error: "UID invalide",
        details: "Un UID valide est requis",
      });
    }

    const trimmedUid = uid.trim();

    // Check if client exists in Firestore
    const clientRef = admin.firestore().collection("clients").doc(trimmedUid);
    const clientDoc = await clientRef.get();

    if (!clientDoc.exists) {
      return res.status(404).json({
        error: "Client non trouvé",
        details: `Aucun client trouvé avec l'UID: ${trimmedUid}`,
        isClient: false,
      });
    }

    const clientData = clientDoc.data();

    // Verify it's a valid client document
    if (!clientData.email || !clientData.firstName || !clientData.lastName) {
      return res.status(422).json({
        error: "Document client invalide",
        details: "Le document client est incomplet ou corrompu",
        isClient: false,
      });
    }

    // Client verified successfully
    return res.status(200).json({
      success: "Client vérifié avec succès",
      isClient: true,
      clientInfo: {
        uid: trimmedUid,
        email: clientData.email,
        name: `${clientData.firstName} ${clientData.lastName}`,
        vehiclePlate: clientData.vehiclePlate || null,
        vehicleStatus: clientData.vehicleStatus || null,
      },
    });
  } catch (error) {
    console.error("Error verifying client:", error);

    // Handle specific Firebase errors
    if (error.code === "permission-denied") {
      return res.status(403).json({
        error: "Accès refusé",
        details: "Permission insuffisante pour accéder aux données client",
      });
    }

    return res.status(500).json({
      error: "Erreur lors de la vérification du client",
      details: error.message,
    });
  }
});
