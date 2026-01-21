const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.verifyAdmin = functions.https.onRequest(async (req, res) => {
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
    const {email} = req.body;

    if (!email) {
      return res.status(400).json({
        error: "email requis",
      });
    }

    // Check if user exists in admins collection
    const adminDoc = await admin.firestore()
        .collection("admins")
        .where("email", "==", email)
        .limit(1)
        .get();

    if (!adminDoc.empty && adminDoc.docs[0].data().email === email) {
      return res.status(200).json({
        isAdmin: true,
        message: "Utilisateur est administrateur",
        adminData: adminDoc.docs[0].data(),
      });
    } else {
      return res.status(403).json({
        isAdmin: false,
        message: "Accès refusé - Utilisateur n'est pas administrateur",
      });
    }
  } catch (error) {
    console.error("Error verifying admin:", error);
    return res.status(500).json({
      error: "Erreur de vérification",
      details: error.message,
    });
  }
});
