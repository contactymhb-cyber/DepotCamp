/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

/**
 * Scheduled function that runs every 1 minute to:
 * 1. Check for scheduled offers whose scheduleTime has arrived and activate them
 * 2. Send 4-hour reminder notifications for active offers
 * 3. Auto-reject expired offers (after 24h from activation)
 *
 * This function is automatically deployed and scheduled by Firebase.
 * No manual Cloud Scheduler setup needed.
 */
exports.checkOffersScheduler = functions.pubsub.schedule("every 1 minutes").onRun(async (context) => {
  console.log("🔄 Running checkOffersScheduler...");

  try {
    const now = admin.firestore.Timestamp.now();
    const fourHoursLater = new admin.firestore.Timestamp(
        now.seconds + (4 * 60 * 60), // 4 hours from now
        now.nanoseconds,
    );

    // ========== CHECK SCHEDULED OFFERS (NEW LOGIC) ==========
    // Query for pending offers that have scheduleTime <= now
    const scheduledOffersSnapshot = await admin.firestore().collection("clientsOffers")
        .where("status", "==", "pending")
        .where("scheduleTime", "<=", now)
        .get();

    console.log(`Found ${scheduledOffersSnapshot.size} scheduled offers ready to activate`);

    for (const doc of scheduledOffersSnapshot.docs) {
      const offer = doc.data();
      const offerRef = doc.ref;

      // Skip offers without scheduleTime (shouldn't happen with query, but safety check)
      if (!offer.scheduleTime) {
        console.log(`⚠️  Offer ${offer.offerId} has no scheduleTime, skipping`);
        continue;
      }

      try {
        console.log(`🔔 Auto-activating scheduled offer: ${offer.offerId}`);

        // Set activation time and 24-hour expiration
        const activatedAt = admin.firestore.Timestamp.now();
        const expiresAt = new admin.firestore.Timestamp(
            activatedAt.seconds + (24 * 60 * 60),
            activatedAt.nanoseconds,
        );

        await offerRef.update({
          status: "active",
          activatedAt,
          expiresAt,
        });

        // Save notification to history
        let historyNotificationId = null;
        try {
          const notificationRef = await admin.firestore()
              .collection("notifications")
              .add({
                title: offer.notificationTitle,
                message: offer.notificationBody,
                target: "individual",
                client: offer.clientUid,
                emailSent: false,
                fcmSent: false,
                chat: false,
                readByClient: false,
                type: "offer",
                offerId: offer.offerId,
                price: offer.price,
                timestamp: admin.firestore.FieldValue.serverTimestamp(),
              });

          historyNotificationId = notificationRef.id;

          await admin.firestore()
              .collection("notificationReadStatus")
              .doc(`${notificationRef.id}_${offer.clientUid}`)
              .set({
                notificationId: notificationRef.id,
                clientUid: offer.clientUid,
                readByClient: false,
                readAt: null,
              });
        } catch (saveError) {
          console.error("Error saving notification:", saveError);
        }

        // Send FCM notification
        const fcmTokensSnapshot = await admin.firestore()
            .collection("fcmTokens")
            .where("uid", "==", offer.clientUid)
            .get();

        const tokens = [];
        fcmTokensSnapshot.forEach((tokenDoc) => {
          if (tokenDoc.data().token) tokens.push(tokenDoc.data().token);
        });

        if (tokens.length > 0 && historyNotificationId) {
          const message = {
            notification: {
              title: offer.notificationTitle,
              body: offer.notificationBody,
            },
            data: {
              type: "offer",
              offerId: offer.offerId,
              clientUid: offer.clientUid,
              price: offer.price.toString(),
            },
            tokens,
          };

          try {
            const response = await admin.messaging().sendEachForMulticast(message);
            const fcmSuccess = response.successCount > 0;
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

          const reminderUrl = `https://${location}-${project}.cloudfunctions.net/sendOfferReminder`;
          const reminderTaskName = `offer-reminder-${offer.offerId}-${Date.now()}`;
          const reminderTask = {
            httpRequest: {
              httpMethod: "POST",
              url: reminderUrl,
              headers: {"Content-Type": "application/json"},
              body: Buffer.from(JSON.stringify({offerId: offer.offerId, clientUid: offer.clientUid})).toString("base64"),
            },
            scheduleTime: {seconds: activatedAt.seconds + (20 * 60 * 60)},
            name: tasksClient.taskPath(project, location, queue, reminderTaskName),
          };

          const expirationUrl = `https://${location}-${project}.cloudfunctions.net/rejectOffer`;
          const expirationTaskName = `offer-expire-${offer.offerId}-${Date.now()}`;
          const expirationTask = {
            httpRequest: {
              httpMethod: "POST",
              url: expirationUrl,
              headers: {"Content-Type": "application/json"},
              body: Buffer.from(JSON.stringify({offerId: offer.offerId, clientUid: offer.clientUid})).toString("base64"),
            },
            scheduleTime: {seconds: activatedAt.seconds + (24 * 60 * 60)},
            name: tasksClient.taskPath(project, location, queue, expirationTaskName),
          };

          await tasksClient.createTask({parent: queuePath, task: reminderTask});
          await tasksClient.createTask({parent: queuePath, task: expirationTask});

          await offerRef.update({
            reminderTaskName: reminderTaskName,
            expirationTaskName: expirationTaskName,
          });

          console.log(`✅ Reminder and expiration tasks created for offer ${offer.offerId}`);
        } catch (taskError) {
          console.error("⚠️  Error creating tasks:", taskError);
        }

        console.log(`✅ Scheduled offer ${offer.offerId} activated`);
      } catch (error) {
        console.error(`❌ Error activating scheduled offer ${offer.offerId}:`, error);
      }
    }

    // ========== CHECK ACTIVE OFFERS (EXISTING LOGIC) ==========
    const activeOffersSnapshot = await admin.firestore().collection("clientsOffers")
        .where("status", "==", "active")
        .get();

    console.log(`Found ${activeOffersSnapshot.size} active offers`);

    for (const doc of activeOffersSnapshot.docs) {
      const offer = doc.data();
      const offerRef = doc.ref;

      if (!offer.expiresAt) continue;

      // ========== AUTO-REJECT EXPIRED OFFERS ==========
      if (offer.expiresAt.seconds <= now.seconds) {
        console.log(`⏰ Auto-rejecting expired offer: ${offer.offerId}`);
        const actionTakenAt = admin.firestore.FieldValue.serverTimestamp();

        await offerRef.update({
          status: "rejected",
          actionTakenAt,
        });

        const historyId = admin.firestore().collection("clientsOffersHistory").doc().id;
        await admin.firestore().collection("clientsOffersHistory").doc(historyId).set({
          historyId,
          clientUid: offer.clientUid,
          offerId: offer.offerId,
          price: offer.price,
          notificationTitle: offer.notificationTitle,
          notificationBody: offer.notificationBody,
          status: "rejected",
          actionTakenAt,
          activatedAt: offer.activatedAt,
          expiresAt: offer.expiresAt,
        });

        console.log(`✅ Offer ${offer.offerId} auto-rejected and added to history`);
      // ========== SEND 4-HOUR REMINDER ==========
      } else if (
        !offer.reminderSentAt &&
          offer.expiresAt.seconds <= fourHoursLater.seconds &&
          offer.expiresAt.seconds > now.seconds
      ) {
        const hoursRemaining = (offer.expiresAt.seconds - now.seconds) / 3600;
        console.log(`📧 Sending 4h reminder for offer: ${offer.offerId} (${hoursRemaining.toFixed(1)}h remaining)`);

        const fcmTokensSnapshot = await admin.firestore().collection("fcmTokens")
            .where("uid", "==", offer.clientUid).get();

        const tokens = [];
        fcmTokensSnapshot.forEach((tokenDoc) => {
          if (tokenDoc.data().token) tokens.push(tokenDoc.data().token);
        });

        if (tokens.length > 0) {
          const message = {
            notification: {
              title: "⏰ Rappel: Offre expire bientôt!",
              body: `Votre offre de ${offer.price}€ expire dans ${Math.ceil(hoursRemaining)} heures!`,
            },
            data: {
              type: "offerReminder",
              offerId: offer.offerId,
              clientUid: offer.clientUid,
              price: offer.price.toString(),
            },
            tokens,
          };

          try {
            await admin.messaging().sendEachForMulticast(message);
            await offerRef.update({
              reminderSentAt: admin.firestore.FieldValue.serverTimestamp(),
            });
            console.log(`✅ Reminder sent successfully for offer ${offer.offerId}`);
          } catch (fcmError) {
            console.error(`FCM Error for offer ${offer.offerId}:`, fcmError);
          }
        }
      }
    }

    console.log(`✅ checkOffersScheduler completed: Scheduled: ${scheduledOffersSnapshot.size}, Active: ${activeOffersSnapshot.size}`);
    return null;
  } catch (error) {
    console.error("Error in checkOffersScheduler:", error);
    throw error;
  }
});
