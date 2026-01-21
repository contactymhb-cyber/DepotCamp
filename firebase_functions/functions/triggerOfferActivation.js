/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

/**
 * HTTP endpoint triggered by Cloud Tasks at the exact scheduled time
 * to activate an offer and send notification
 */
exports.triggerOfferActivation = functions.https.onRequest(async (req, res) => {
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

    console.log(`🔔 Triggering offer activation ${offerId} for client ${clientUid}`);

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

    // Check if offer is still pending
    if (offer.status !== "pending") {
      console.log(`⚠️  Offer ${offerId} status is ${offer.status}, skipping`);
      return res.status(200).json({message: `Offre déjà ${offer.status}`});
    }

    // Set activation time and 24-hour expiration
    const activatedAt = admin.firestore.Timestamp.now();
    const expiresAt = new admin.firestore.Timestamp(
        activatedAt.seconds + (24 * 60 * 60), // 24 hours from now
        activatedAt.nanoseconds,
    );

    // Update offer to active
    await offerRef.update({
      status: "active",
      activatedAt,
      expiresAt,
    });

    console.log(`✅ Offer ${offerId} activated, expires at ${new Date(expiresAt.seconds * 1000).toISOString()}`);

    // Save notification to history FIRST
    let historyNotificationId = null;
    try {
      const notificationRef = await admin.firestore()
          .collection("notifications")
          .add({
            title: offer.notificationTitle,
            message: offer.notificationBody,
            target: "individual",
            client: clientUid,
            emailSent: false,
            fcmSent: false,
            chat: false,
            readByClient: false,
            type: "offer",
            offerId: offerId,
            price: offer.price,
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
          });

      historyNotificationId = notificationRef.id;

      await admin.firestore()
          .collection("notificationReadStatus")
          .doc(`${notificationRef.id}_${clientUid}`)
          .set({
            notificationId: notificationRef.id,
            clientUid: clientUid,
            readByClient: false,
            readAt: null,
          });

      console.log(`Notification saved to history: ${notificationRef.id}`);
    } catch (saveError) {
      console.error("Error saving notification to history:", saveError);
    }

    // Get FCM tokens and send notification
    const fcmTokensSnapshot = await admin.firestore()
        .collection("fcmTokens")
        .where("uid", "==", clientUid)
        .get();

    const tokens = [];
    fcmTokensSnapshot.forEach((doc) => {
      if (doc.data().token) tokens.push(doc.data().token);
    });

    let fcmSuccess = false;
    if (tokens.length > 0 && historyNotificationId) {
      const message = {
        notification: {
          title: offer.notificationTitle,
          body: offer.notificationBody,
        },
        data: {
          type: "offer",
          offerId,
          clientUid,
          price: offer.price.toString(),
        },
        tokens,
      };

      try {
        const response = await admin.messaging().sendEachForMulticast(message);
        fcmSuccess = response.successCount > 0;
        console.log(`📧 Sent to ${response.successCount} devices`);

        if (historyNotificationId) {
          await admin.firestore()
              .collection("notifications")
              .doc(historyNotificationId)
              .update({fcmSent: fcmSuccess});
        }
      } catch (fcmError) {
        console.error("FCM Error:", fcmError);
      }
    }

    // Create reminder and expiration tasks
    try {
      const tasksClient = new CloudTasksClient();
      const project = process.env.GCLOUD_PROJECT || process.env.GCP_PROJECT;
      const location = "us-central1";
      const queue = "default";
      const queuePath = tasksClient.queuePath(project, location, queue);

      // Reminder task (20h after activation = 4h before expiration)
      const reminderUrl = `https://${location}-${project}.cloudfunctions.net/sendOfferReminder`;
      const reminderTaskName = `offer-reminder-${offerId}-${Date.now()}`;
      const reminderTask = {
        httpRequest: {
          httpMethod: "POST",
          url: reminderUrl,
          headers: {"Content-Type": "application/json"},
          body: Buffer.from(JSON.stringify({offerId, clientUid})).toString("base64"),
        },
        scheduleTime: {seconds: activatedAt.seconds + (20 * 60 * 60)},
        name: tasksClient.taskPath(project, location, queue, reminderTaskName),
      };

      // Expiration task (24h after activation) - calls rejectOffer
      const expirationUrl = `https://${location}-${project}.cloudfunctions.net/rejectOffer`;
      const expirationTaskName = `offer-expire-${offerId}-${Date.now()}`;
      const expirationTask = {
        httpRequest: {
          httpMethod: "POST",
          url: expirationUrl,
          headers: {"Content-Type": "application/json"},
          body: Buffer.from(JSON.stringify({offerId, clientUid})).toString("base64"),
        },
        scheduleTime: {seconds: activatedAt.seconds + (24 * 60 * 60)},
        name: tasksClient.taskPath(project, location, queue, expirationTaskName),
      };

      await tasksClient.createTask({parent: queuePath, task: reminderTask});
      console.log(`✅ Reminder task created for ${new Date((activatedAt.seconds + 20 * 60 * 60) * 1000).toISOString()}`);

      await tasksClient.createTask({parent: queuePath, task: expirationTask});
      console.log(`✅ Expiration task created for ${new Date((activatedAt.seconds + 24 * 60 * 60) * 1000).toISOString()}`);

      await offerRef.update({
        reminderTaskName: reminderTaskName,
        expirationTaskName: expirationTaskName,
      });
    } catch (taskError) {
      console.error("⚠️  Error creating reminder/expiration tasks:", taskError);
    }

    return res.status(200).json({
      success: true,
      message: "Offre activée et notification envoyée",
      offerId: offerId,
    });
  } catch (error) {
    console.error("❌ Error triggering offer activation:", error);
    return res.status(500).json({
      error: "Erreur lors de l'activation de l'offre",
      details: error.message,
    });
  }
});
