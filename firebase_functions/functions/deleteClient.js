/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.deleteClient = functions.https.onRequest(async (req, res) => {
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
    let {uid, email} = req.body;

    // Validate that at least one field is provided
    if (!uid && !email) {
      return res.status(400).json({
        error: "Au moins un UID ou email est requis",
      });
    }

    // If only email is provided, find the uid
    if (!uid && email) {
      const clientsSnapshot = await admin.firestore()
          .collection("clients")
          .where("email", "==", email)
          .limit(1)
          .get();

      if (clientsSnapshot.empty) {
        return res.status(404).json({
          error: "Client introuvable avec cet email",
          email: email,
        });
      }

      uid = clientsSnapshot.docs[0].id;
    }

    // Verify client exists
    const clientDoc = await admin.firestore()
        .collection("clients")
        .doc(uid)
        .get();

    if (!clientDoc.exists) {
      return res.status(404).json({
        error: "Client introuvable",
        uid: uid,
      });
    }

    // Get client email if not provided
    if (!email) {
      email = clientDoc.data().email;
    }

    // 1. Delete from Authentication
    try {
      await admin.auth().deleteUser(uid);
      console.log("User deleted from Authentication:", uid);
    } catch (authError) {
      if (authError.code !== "auth/user-not-found") {
        throw authError;
      }
      console.log("User not found in Authentication, continuing with Firestore deletion");
    }

    // 2. Delete from clients collection
    await admin.firestore()
        .collection("clients")
        .doc(uid)
        .delete();
    console.log("Client deleted from clients collection:", uid);

    // 3. Delete from fcmTokens collection
    try {
      await admin.firestore()
          .collection("fcmTokens")
          .doc(uid)
          .delete();
      console.log("FCM token deleted:", uid);
    } catch (error) {
      console.log("FCM token not found or already deleted:", uid);
    }

    // 4. Delete from chat collection
    try {
      await admin.firestore()
          .collection("chat")
          .doc(uid)
          .delete();
      console.log("Chat document deleted:", uid);
    } catch (error) {
      console.log("Chat document not found or already deleted:", uid);
    }

    // 5. Delete notifications for this client
    try {
      // Delete individual notifications sent to this client
      const notificationsSnapshot = await admin.firestore()
          .collection("notifications")
          .where("client", "==", email)
          .get();

      const batch = admin.firestore().batch();
      notificationsSnapshot.forEach((doc) => {
        batch.delete(doc.ref);
      });

      await batch.commit();
      console.log(`Deleted ${notificationsSnapshot.size} notifications for client:`, email);
    } catch (error) {
      console.log("Error deleting notifications:", error.message);
    }

    return res.status(200).json({
      success: "Client et toutes ses données supprimés avec succès",
      email: email,
    });
  } catch (error) {
    console.error("Error deleting client:", error);
    return res.status(500).json({
      error: "Échec de la suppression du client",
      details: error.message,
    });
  }
});
