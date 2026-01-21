/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.getAllClientOffers = functions.https.onRequest(async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");
  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "GET");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }
  if (req.method !== "GET") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {clientUid} = req.query;

    if (!clientUid) {
      return res.status(400).json({error: "clientUid requis"});
    }

    const offersSnapshot = await admin.firestore().collection("clientsOffers")
        .where("clientUid", "==", clientUid)
        .orderBy("createdAt", "desc")
        .get();

    const offers = [];
    offersSnapshot.forEach((doc) => {
      const offer = doc.data();
      offers.push({
        offerId: offer.offerId,
        clientUid: offer.clientUid,
        price: offer.price,
        notificationTitle: offer.notificationTitle,
        notificationBody: offer.notificationBody,
        status: offer.status,
        createdAt: offer.createdAt?.toDate().toISOString(),
        activatedAt: offer.activatedAt?.toDate().toISOString(),
        expiresAt: offer.expiresAt?.toDate().toISOString(),
        actionTakenAt: offer.actionTakenAt?.toDate().toISOString(),
        reminderSentAt: offer.reminderSentAt?.toDate().toISOString(),
        scheduleTime: offer.scheduleTime?.toDate().toISOString(),
      });
    });

    return res.status(200).json({offers});
  } catch (error) {
    console.error("Error:", error);
    return res.status(500).json({error: "Erreur serveur", details: error.message});
  }
});
