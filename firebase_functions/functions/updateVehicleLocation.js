const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.updateVehicleLocation = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {email, lat, lng} = req.body;

    // Validate required fields
    if (!email || lat === undefined || lng === undefined) {
      return res.status(400).json({
        error: "Champs requis manquants",
        details: "Email, latitude et longitude sont requis",
      });
    }

    // Validate coordinates
    const latitude = parseFloat(lat);
    const longitude = parseFloat(lng);

    if (isNaN(latitude) || latitude < -90 || latitude > 90) {
      return res.status(400).json({
        error: "Latitude invalide",
        details: "La latitude doit être entre -90 et 90",
      });
    }

    if (isNaN(longitude) || longitude < -180 || longitude > 180) {
      return res.status(400).json({
        error: "Longitude invalide",
        details: "La longitude doit être entre -180 et 180",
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

    // Update vehicle location
    const clientDoc = clientsSnapshot.docs[0];
    await clientDoc.ref.update({
      vehicleLocationLat: latitude,
      vehicleLocationLng: longitude,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(`Vehicle location updated for client: ${email}`);

    return res.status(200).json({
      success: true,
      message: "Emplacement du véhicule mis à jour avec succès",
      data: {
        email: email,
        lat: latitude,
        lng: longitude,
      },
    });
  } catch (error) {
    console.error("Error updating vehicle location:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour de l'emplacement",
      details: error.message,
    });
  }
});
