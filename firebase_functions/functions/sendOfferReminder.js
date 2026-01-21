/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * HTTP endpoint triggered by Cloud Tasks 20 hours after activation
 * (4 hours before expiration) to send reminder notification
 */
exports.sendOfferReminder = functions.https.onRequest(async (req, res) => {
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
    const {offerId, clientUid} = req.body;

    if (!offerId || !clientUid) {
      return res.status(400).json({error: "offerId et clientUid requis"});
    }

    console.log(`⏰ Sending reminder for offer ${offerId} to client ${clientUid}`);

    // Get offer document
    const offerRef = admin.firestore().collection("clientsOffers").doc(offerId);
    const offerDoc = await offerRef.get();

    if (!offerDoc.exists) {
      console.log(`❌ Offer ${offerId} not found`);
      return res.status(404).json({error: "Offre non trouvée"});
    }

    const offer = offerDoc.data();

    // Verify offer belongs to client
    if (offer.clientUid !== clientUid) {
      return res.status(403).json({error: "Offre ne correspond pas au client"});
    }

    // Only send reminder if offer is still active
    if (offer.status !== "active") {
      console.log(`⚠️  Offer ${offerId} is ${offer.status}, no reminder needed`);
      return res.status(200).json({message: `Offre ${offer.status}, pas de rappel`});
    }

    // Get FCM tokens
    const fcmTokensSnapshot = await admin.firestore()
        .collection("fcmTokens")
        .where("uid", "==", clientUid)
        .get();

    const tokens = [];
    fcmTokensSnapshot.forEach((doc) => {
      if (doc.data().token) tokens.push(doc.data().token);
    });

    if (tokens.length === 0) {
      console.log(`⚠️  No FCM tokens for client ${clientUid}`);
      await offerRef.update({
        reminderSentAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return res.status(200).json({message: "Aucun token FCM, rappel marqué comme envoyé"});
    }

    // Send reminder notification
    const reminderMessage = {
      notification: {
        title: "⏰ Rappel: Offre expire bientôt!",
        body: `Votre offre de ${offer.price}€ expire dans 4 heures. Ne manquez pas cette opportunité!`,
      },
      data: {
        type: "offerReminder",
        offerId: offerId,
        clientUid: clientUid,
        price: offer.price.toString(),
        expiresAt: offer.expiresAt.toDate().toISOString(),
      },
      tokens: tokens,
    };

    try {
      const response = await admin.messaging().sendEachForMulticast(reminderMessage);
      console.log(`📧 Reminder sent to ${response.successCount} devices`);

      // Update reminderSentAt
      await offerRef.update({
        reminderSentAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.log(`✅ Reminder sent for offer ${offerId}`);

      return res.status(200).json({
        success: true,
        message: "Rappel envoyé avec succès",
        successCount: response.successCount,
      });
    } catch (fcmError) {
      console.error("FCM Error sending reminder:", fcmError);
      return res.status(500).json({
        error: "Erreur lors de l'envoi du rappel",
        details: fcmError.message,
      });
    }
  } catch (error) {
    console.error("❌ Error sending offer reminder:", error);
    return res.status(500).json({
      error: "Erreur lors de l'envoi du rappel",
      details: error.message,
    });
  }
});
