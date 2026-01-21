/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

exports.activateOffer = functions.https.onRequest(async (req, res) => {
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
    const {clientUid, offerId} = req.body;

    if (!clientUid || !offerId) {
      return res.status(400).json({error: "clientUid et offerId requis"});
    }

    const offerRef = admin.firestore().collection("clientsOffers").doc(offerId);
    const offerDoc = await offerRef.get();

    if (!offerDoc.exists) {
      return res.status(404).json({error: "Offre non trouvée"});
    }

    const offer = offerDoc.data();
    if (offer.clientUid !== clientUid) {
      return res.status(403).json({error: "Offre ne correspond pas au client"});
    }

    if (offer.status !== "pending") {
      return res.status(400).json({error: "Seules les offres en attente peuvent être activées"});
    }

    // Cancel scheduled tasks if they exist (manual activation overrides scheduling)
    try {
      const tasksClient = new CloudTasksClient();
      const project = process.env.GCLOUD_PROJECT || process.env.GCP_PROJECT;
      const location = "us-central1";
      const queue = "default";

      if (offer.activationTaskName) {
        try {
          const taskPath = tasksClient.taskPath(project, location, queue, offer.activationTaskName);
          await tasksClient.deleteTask({name: taskPath});
          console.log(`✅ Cancelled activation task: ${offer.activationTaskName}`);
        } catch (deleteError) {
          console.log(`⚠️  Activation task may not exist: ${deleteError.message}`);
        }
      }

      if (offer.reminderTaskName) {
        try {
          const taskPath = tasksClient.taskPath(project, location, queue, offer.reminderTaskName);
          await tasksClient.deleteTask({name: taskPath});
          console.log(`✅ Cancelled reminder task: ${offer.reminderTaskName}`);
        } catch (deleteError) {
          console.log(`⚠️  Reminder task may not exist: ${deleteError.message}`);
        }
      }

      if (offer.expirationTaskName) {
        try {
          const taskPath = tasksClient.taskPath(project, location, queue, offer.expirationTaskName);
          await tasksClient.deleteTask({name: taskPath});
          console.log(`✅ Cancelled expiration task: ${offer.expirationTaskName}`);
        } catch (deleteError) {
          console.log(`⚠️  Expiration task may not exist: ${deleteError.message}`);
        }
      }
    } catch (taskError) {
      console.error("⚠️  Error cancelling tasks:", taskError);
    }

    // Set activation time and 24-hour expiration
    // Note: The checkOffersScheduler function runs every 15 minutes to:
    // 1. Send reminder notification at 4 hours before expiration
    // 2. Auto-reject offer at expiration if no action taken
    const activatedAt = admin.firestore.Timestamp.now();
    const expiresAt = new admin.firestore.Timestamp(
        activatedAt.seconds + (24 * 60 * 60), // 24 hours from now
        activatedAt.nanoseconds,
    );

    await offerRef.update({
      status: "active",
      activatedAt,
      expiresAt,
      activationTaskName: null,
      reminderTaskName: null,
      expirationTaskName: null,
    });

    const fcmTokensSnapshot = await admin.firestore().collection("fcmTokens")
        .where("uid", "==", clientUid).get();

    const tokens = [];
    fcmTokensSnapshot.forEach((doc) => {
      if (doc.data().token) tokens.push(doc.data().token);
    });

    // Save notification to history FIRST (so we have the ID for FCM)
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
            fcmSent: false, // Will update after FCM sent
            chat: false,
            readByClient: false,
            type: "offer",
            offerId: offerId,
            price: offer.price,
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
          });

      historyNotificationId = notificationRef.id;

      // Create read status entry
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
      // Don't fail the whole operation if saving notification fails
    }

    // Send FCM with history notificationId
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
        console.log(`FCM sent to ${response.successCount} devices`);

        // Update notification with FCM status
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

    // Create reminder and expiration tasks for this activation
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
      success: "Offre activée et notification envoyée",
      notificationId: historyNotificationId,
    });
  } catch (error) {
    console.error("Error:", error);
    return res.status(500).json({error: "Erreur serveur", details: error.message});
  }
});
