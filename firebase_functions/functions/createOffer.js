/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

exports.createOffer = functions.https.onRequest(async (req, res) => {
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
    const {clientUid, price, notificationTitle, notificationBody, scheduleTime} = req.body;

    // Validate required fields
    if (!clientUid) {
      return res.status(400).json({error: "L'UID du client est requis"});
    }

    if (!price || typeof price !== "number" || price <= 0) {
      return res.status(400).json({error: "Le prix doit être un nombre positif"});
    }

    if (!notificationTitle || notificationTitle.trim().length === 0) {
      return res.status(400).json({error: "Le titre de la notification est requis"});
    }

    if (!notificationBody || notificationBody.trim().length === 0) {
      return res.status(400).json({error: "Le corps de la notification est requis"});
    }

    // Validate scheduleTime if provided
    let scheduleTimestamp = null;
    if (scheduleTime) {
      scheduleTimestamp = admin.firestore.Timestamp.fromDate(new Date(scheduleTime));
      const now = admin.firestore.Timestamp.now();
      const oneMinuteFromNow = now.seconds + 60; // 1 minute from now

      if (scheduleTimestamp.seconds < oneMinuteFromNow) {
        return res.status(400).json({
          error: "La date de planification doit être au moins 1 minute dans le futur",
        });
      }
    }

    // Check if client exists
    const clientDoc = await admin.firestore().collection("clients").doc(clientUid).get();
    if (!clientDoc.exists) {
      return res.status(404).json({error: "Client non trouvé"});
    }

    // Check max 6 active/pending offers
    const offersSnapshot = await admin.firestore()
        .collection("clientsOffers")
        .where("clientUid", "==", clientUid)
        .where("status", "in", ["pending", "active"])
        .get();

    if (offersSnapshot.size >= 6) {
      return res.status(400).json({
        error: "Le client a déjà 6 offres actives/en attente",
      });
    }

    // Create new offer
    const offerRef = admin.firestore().collection("clientsOffers").doc();
    const offerData = {
      offerId: offerRef.id,
      clientUid: clientUid,
      price: price,
      notificationTitle: notificationTitle.trim(),
      notificationBody: notificationBody.trim(),
      status: "pending",
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      activatedAt: null,
      expiresAt: null,
      actionTakenAt: null,
      reminderSentAt: null,
      scheduleTime: scheduleTimestamp,
      activationTaskName: null,
      reminderTaskName: null,
      expirationTaskName: null,
    };

    await offerRef.set(offerData);

    console.log(`Offer created: ${offerRef.id} for client: ${clientUid}`);

    // If scheduleTime provided, create Cloud Task for activation
    if (scheduleTimestamp) {
      try {
        const tasksClient = new CloudTasksClient();
        const project = process.env.GCLOUD_PROJECT || process.env.GCP_PROJECT;
        const location = "us-central1";
        const queue = "default";
        const queuePath = tasksClient.queuePath(project, location, queue);

        const activationUrl = `https://${location}-${project}.cloudfunctions.net/triggerOfferActivation`;
        const activationTaskName = `offer-activate-${offerRef.id}`;

        const activationTask = {
          httpRequest: {
            httpMethod: "POST",
            url: activationUrl,
            headers: {"Content-Type": "application/json"},
            body: Buffer.from(JSON.stringify({
              offerId: offerRef.id,
              clientUid: clientUid,
            })).toString("base64"),
          },
          scheduleTime: {seconds: scheduleTimestamp.seconds},
          name: tasksClient.taskPath(project, location, queue, activationTaskName),
        };

        await tasksClient.createTask({parent: queuePath, task: activationTask});
        console.log(`✅ Activation task created for ${new Date(scheduleTimestamp.seconds * 1000).toISOString()}`);

        await offerRef.update({activationTaskName: activationTaskName});
      } catch (taskError) {
        console.error("⚠️  Error creating activation task:", taskError);
        // Don't fail offer creation if task creation fails
      }
    }

    return res.status(201).json({
      success: "Offre créée avec succès",
      offerId: offerRef.id,
      scheduled: scheduleTimestamp !== null,
    });
  } catch (error) {
    console.error("Error creating offer:", error);
    return res.status(500).json({
      error: "Erreur lors de la création de l'offre",
      details: error.message,
    });
  }
});
