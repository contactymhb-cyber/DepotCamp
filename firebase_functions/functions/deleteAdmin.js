/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.deleteAdmin = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "DELETE");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow DELETE requests
  if (req.method !== "DELETE") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {email} = req.body;

    // Validate required field
    if (!email) {
      return res.status(400).json({
        error: "Email requis",
        details: "L'email de l'administrateur est requis",
      });
    }

    // Find admin by email in Firestore
    const adminsSnapshot = await admin.firestore()
        .collection("admins")
        .where("email", "==", email)
        .limit(1)
        .get();

    if (adminsSnapshot.empty) {
      return res.status(404).json({
        error: "Administrateur introuvable",
        details: `Aucun administrateur trouvé avec l'email: ${email}`,
      });
    }

    const adminDoc = adminsSnapshot.docs[0];
    const uid = adminDoc.id;
    const adminData = adminDoc.data();
    const adminName = adminData.name || "Admin";

    // Delete from Firebase Authentication
    try {
      await admin.auth().deleteUser(uid);
      console.log("Admin deleted from Authentication:", uid);
    } catch (authError) {
      if (authError.code !== "auth/user-not-found") {
        throw authError;
      }
      console.log("Admin not found in Authentication, continuing with Firestore deletion");
    }

    // Delete from Firestore admins collection
    await admin.firestore()
        .collection("admins")
        .doc(uid)
        .delete();
    console.log("Admin document deleted from Firestore:", uid);

    return res.status(200).json({
      success: true,
      message: "Administrateur supprimé avec succès",
      data: {
        uid: uid,
        email: email,
        name: adminName,
      },
    });
  } catch (error) {
    console.error("Error deleting admin:", error);
    return res.status(500).json({
      error: "Erreur lors de la suppression de l'administrateur",
      details: error.message,
    });
  }
});
