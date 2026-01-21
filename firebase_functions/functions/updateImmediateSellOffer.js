/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.updateImmediateSellOffer = functions.https.onRequest(async (req, res) => {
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
    const {email, newPrice} = req.body;

    // Validate required fields
    if (!email || newPrice === undefined || newPrice === null) {
      return res.status(400).json({
        error: "Email et nouveau prix sont requis",
      });
    }

    // Validate price format
    const price = parseFloat(newPrice);
    if (isNaN(price) || price < 0) {
      return res.status(400).json({
        error: "Prix invalide",
        details: "Le prix doit être un nombre positif",
      });
    }

    // Find client by email
    const clientsSnapshot = await admin.firestore()
        .collection("clients")
        .where("email", "==", email)
        .limit(1)
        .get();

    if (clientsSnapshot.empty) {
      return res.status(404).json({
        error: "Client introuvable",
        details: `Aucun client trouvé avec l'email: ${email}`,
      });
    }

    // Update offer price
    const clientDoc = clientsSnapshot.docs[0];
    await clientDoc.ref.update({
      offerPrice: price,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(`Offer price updated to ${price} for client: ${email}`);

    return res.status(200).json({
      success: "Prix d'offre mis à jour avec succès",
      offerPrice: price,
    });
  } catch (error) {
    console.error("Error updating offer price:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour du prix d'offre",
      details: error.message,
    });
  }
});
