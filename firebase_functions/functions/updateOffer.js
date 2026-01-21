/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

/**
 * Update an existing offer
 * Can update price, title, body, and scheduleTime
 * Can only update pending offers
 */
exports.updateOffer = functions.https.onRequest(async (req, res) => {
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
    const {offerId, clientUid, price, notificationTitle, notificationBody, scheduleTime} = req.body;

    // Validate required fields
    if (!offerId || !clientUid) {
      return res.status(400).json({error: "offerId et clientUid sont requis"});
    }

    // Get offer
    const offerRef = admin.firestore().collection("clientsOffers").doc(offerId);
    const offerDoc = await offerRef.get();

    if (!offerDoc.exists) {
      return res.status(404).json({error: "Offre non trouvée"});
    }

    const offer = offerDoc.data();

    // Verify offer belongs to client
    if (offer.clientUid !== clientUid) {
      return res.status(403).json({error: "Cette offre n'appartient pas à ce client"});
    }

    // Check if offer can be updated - only pending offers
    if (offer.status !== "pending") {
      return res.status(400).json({
        error: `Impossible de modifier une offre avec le statut "${offer.status}". Seules les offres en attente peuvent être modifiées.`,
      });
    }

    // Prepare update data
    const updateData = {};

    if (price !== undefined) {
      if (typeof price !== "number" || price <= 0) {
        return res.status(400).json({error: "Le prix doit être un nombre positif"});
      }
      updateData.price = price;
    }

    if (notificationTitle !== undefined) {
      if (!notificationTitle || notificationTitle.trim().length === 0) {
        return res.status(400).json({error: "Le titre de la notification ne peut pas être vide"});
      }
      updateData.notificationTitle = notificationTitle.trim();
    }

    if (notificationBody !== undefined) {
      if (!notificationBody || notificationBody.trim().length === 0) {
        return res.status(400).json({error: "Le corps de la notification ne peut pas être vide"});
      }
      updateData.notificationBody = notificationBody.trim();
    }

    // Handle scheduleTime update
    let scheduleTimestamp = null;
    let scheduleTimeChanged = false;

    if (scheduleTime !== undefined) {
      if (scheduleTime === null) {
        // Remove schedule
        updateData.scheduleTime = null;
        scheduleTimeChanged = true;
      } else {
        // Update schedule
        scheduleTimestamp = admin.firestore.Timestamp.fromDate(new Date(scheduleTime));
        const now = admin.firestore.Timestamp.now();
        const oneMinuteFromNow = now.seconds + 60; // 1 minute from now

        if (scheduleTimestamp.seconds < oneMinuteFromNow) {
          return res.status(400).json({
            error: "La date de planification doit être au moins 1 minute dans le futur",
          });
        }
        updateData.scheduleTime = scheduleTimestamp;
        scheduleTimeChanged = true;
      }
    }

    // Update offer
    await offerRef.update(updateData);

    console.log(`Offer updated: ${offerId}`);

    // If scheduleTime changed, manage Cloud Tasks
    if (scheduleTimeChanged) {
      try {
        const tasksClient = new CloudTasksClient();
        const project = process.env.GCLOUD_PROJECT || process.env.GCP_PROJECT;
        const location = "us-central1";
        const queue = "default";
        const queuePath = tasksClient.queuePath(project, location, queue);

        // Cancel old activation task if exists
        if (offer.activationTaskName) {
          try {
            const oldTaskPath = tasksClient.taskPath(project, location, queue, offer.activationTaskName);
            await tasksClient.deleteTask({name: oldTaskPath});
            console.log(`✅ Cancelled old activation task: ${offer.activationTaskName}`);
          } catch (deleteError) {
            console.log(`⚠️  Old activation task may not exist: ${deleteError.message}`);
          }
        }

        // Create new activation task if scheduleTime is set
        if (scheduleTimestamp) {
          const activationUrl = `https://${location}-${project}.cloudfunctions.net/triggerOfferActivation`;
          const newActivationTaskName = `offer-activate-${offerId}-${Date.now()}`;

          const activationTask = {
            httpRequest: {
              httpMethod: "POST",
              url: activationUrl,
              headers: {"Content-Type": "application/json"},
              body: Buffer.from(JSON.stringify({
                offerId: offerId,
                clientUid: clientUid,
              })).toString("base64"),
            },
            scheduleTime: {seconds: scheduleTimestamp.seconds},
            name: tasksClient.taskPath(project, location, queue, newActivationTaskName),
          };

          await tasksClient.createTask({parent: queuePath, task: activationTask});
          console.log(`✅ New activation task created for ${new Date(scheduleTimestamp.seconds * 1000).toISOString()}`);

          await offerRef.update({activationTaskName: newActivationTaskName});
        } else {
          // Clear task name if schedule was removed
          await offerRef.update({activationTaskName: null});
        }
      } catch (taskError) {
        console.error("⚠️  Error managing activation task:", taskError);
      }
    }

    return res.status(200).json({
      success: "Offre mise à jour avec succès",
      offerId: offerId,
    });
  } catch (error) {
    console.error("Error updating offer:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour de l'offre",
      details: error.message,
    });
  }
});
