/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {sendEmail} = require("./sendEmail"); // Import sendEmail function

exports.notifyClient = functions.https.onRequest(async (req, res) => {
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
    const {email, title, message, sendEmail: shouldSendEmail} = req.body;

    // Validate required fields
    if (!email || !title || !message) {
      return res.status(400).json({
        error: "Email, titre et message sont requis",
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
        error: "Client non trouvé",
      });
    }

    // Get client UID
    const clientDoc = clientsSnapshot.docs[0];
    const uid = clientDoc.id;

    // Get FCM token for this client
    const tokenDoc = await admin.firestore()
        .collection("fcmTokens")
        .doc(uid)
        .get();

    if (!tokenDoc.exists) {
      return res.status(404).json({
        error: "Token FCM non trouvé pour ce client. Assurez-vous que le client a l'application installée",
      });
    }

    const token = tokenDoc.data().token;

    // Send email if requested (do this first so we can track if it was sent)
    let emailSent = false;
    if (shouldSendEmail === true) {
      try {
        await sendEmail({
          from: "noreply@bymycamp.fr",
          to: email,
          subject: title,
          text: message,
          html: `<p>${message}</p>`,
        });
        emailSent = true;
      } catch (emailError) {
        console.error("Error sending email:", emailError);
        // Continue execution even if email fails
      }
    }

    // Try to send FCM notification using the new API
    let fcmSuccess = false;
    try {
      // Prepare notification message for new FCM API
      const fcmMessage = {
        token: token,
        notification: {
          title: title,
          body: message,
        },
        data: {
          type: "individual",
          email: email,
          timestamp: Date.now().toString(),
        },
      };

      // Send notification using new API
      const response = await admin.messaging().send(fcmMessage);
      console.log("Successfully sent notification:", response);
      fcmSuccess = true;
    } catch (fcmError) {
      console.error("Error sending FCM notification:", fcmError);

      // Handle specific FCM errors
      if (fcmError.code === "messaging/invalid-registration-token" ||
          fcmError.code === "messaging/registration-token-not-registered") {
        // Remove invalid token from database
        await admin.firestore().collection("fcmTokens").doc(uid).delete();
        console.log(`Removed invalid FCM token for user ${uid}`);
      }

      // If only FCM failed but email was requested and sent, still consider it a partial success
      if (!emailSent) {
        return res.status(500).json({
          error: "Erreur lors de l'envoi de la notification",
          details: fcmError.message || "Token FCM invalide ou expiré",
          code: fcmError.code,
        });
      }
    }

    // Save notification to Firestore
    const notificationRef = await admin.firestore()
        .collection("notifications")
        .add({
          title: title,
          message: message,
          target: "individual",
          client: email,
          emailSent: emailSent,
          fcmSent: fcmSuccess,
          chat: false,
          readByClient: false,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
        });

    // Create read status entry for this client
    await admin.firestore()
        .collection("notificationReadStatus")
        .doc(`${notificationRef.id}_${uid}`)
        .set({
          notificationId: notificationRef.id,
          clientUid: uid,
          readByClient: false,
          readAt: null,
        });

    // Return appropriate response based on what succeeded
    if (fcmSuccess || emailSent) {
      return res.status(200).json({
        success: "Notification envoyée avec succès",
        email: email,
        emailSent: emailSent,
        fcmSent: fcmSuccess,
      });
    } else {
      return res.status(500).json({
        error: "Échec de l'envoi de la notification",
        details: "Ni FCM ni email n'ont pu être envoyés",
      });
    }
  } catch (error) {
    console.error("Error in notifyClient function:", error);
    return res.status(500).json({
      error: "Erreur lors de l'envoi de la notification",
      details: error.message,
    });
  }
});
