/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

/**
 * Create a scheduled notification for a client
 * Maximum 4 total notifications per client (all statuses)
 */
exports.createScheduledNotification = functions.https.onRequest(async (req, res) => {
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
    const {clientUid, title, body, type, scheduleTime} = req.body;

    // Validate required fields
    if (!clientUid || !title || !body || !type || !scheduleTime) {
      return res.status(400).json({
        error: "Tous les champs sont requis: clientUid, title, body, type, scheduleTime",
      });
    }

    // Validate type
    const validTypes = ["lavage", "photoshoot", "vehicleOnline", "newVisite"];
    if (!validTypes.includes(type)) {
      return res.status(400).json({
        error: `Type invalide. Types valides: ${validTypes.join(", ")}`,
      });
    }

    // Validate scheduleTime is in future
    const scheduleTimestamp = admin.firestore.Timestamp.fromDate(new Date(scheduleTime));
    const now = admin.firestore.Timestamp.now();

    if (scheduleTimestamp.seconds <= now.seconds) {
      return res.status(400).json({
        error: "La date de planification doit être dans le futur",
      });
    }

    // Check if client exists
    const clientDoc = await admin.firestore().collection("clients").doc(clientUid).get();
    if (!clientDoc.exists) {
      return res.status(404).json({error: "Client non trouvé"});
    }

    // Check maximum 4 notifications per client (all statuses)
    const notificationsSnapshot = await admin.firestore()
        .collection("scheduledNotifications")
        .where("clientUid", "==", clientUid)
        .get();

    if (notificationsSnapshot.size >= 4) {
      return res.status(400).json({
        error: "Maximum 4 notifications par client. Supprimez une notification existante pour en créer une nouvelle.",
      });
    }

    // Create notification
    const notificationRef = admin.firestore().collection("scheduledNotifications").doc();
    const notificationData = {
      notificationId: notificationRef.id,
      clientUid: clientUid,
      title: title.trim(),
      body: body.trim(),
      type: type,
      scheduleTime: scheduleTimestamp,
      status: "pending",
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      sentAt: null,
    };

    await notificationRef.set(notificationData);

    console.log(`Scheduled notification created: ${notificationRef.id} for client: ${clientUid}, type: ${type}`);

    // Schedule Cloud Tasks to trigger notification at exact time
    try {
      const tasksClient = new CloudTasksClient();
      const project = process.env.GCLOUD_PROJECT || process.env.GCP_PROJECT;
      const location = "us-central1"; // Change if your functions are in a different region
      const queue = "default";

      const queuePath = tasksClient.queuePath(project, location, queue);

      // Get the function URL
      const triggerUrl = `https://${location}-${project}.cloudfunctions.net/triggerScheduledNotification`;
      const cancelUrl = `https://${location}-${project}.cloudfunctions.net/autoCancelScheduledNotification`;

      // Schedule trigger task at exact schedule time
      const triggerTask = {
        httpRequest: {
          httpMethod: "POST",
          url: triggerUrl,
          headers: {
            "Content-Type": "application/json",
          },
          body: Buffer.from(JSON.stringify({
            notificationId: notificationRef.id,
            clientUid: clientUid,
          })).toString("base64"),
        },
        scheduleTime: {
          seconds: scheduleTimestamp.seconds,
        },
        name: tasksClient.taskPath(project, location, queue, `trigger-${notificationRef.id}`),
      };

      // Schedule auto-cancel task 5 minutes after schedule time
      const cancelTask = {
        httpRequest: {
          httpMethod: "POST",
          url: cancelUrl,
          headers: {
            "Content-Type": "application/json",
          },
          body: Buffer.from(JSON.stringify({
            notificationId: notificationRef.id,
            clientUid: clientUid,
          })).toString("base64"),
        },
        scheduleTime: {
          seconds: scheduleTimestamp.seconds + 300, // 5 minutes after schedule time
        },
        name: tasksClient.taskPath(project, location, queue, `cancel-${notificationRef.id}`),
      };

      // Create both tasks
      await tasksClient.createTask({parent: queuePath, task: triggerTask});
      console.log(`✅ Trigger task created for notification ${notificationRef.id} at ${new Date(scheduleTimestamp.seconds * 1000).toISOString()}`);

      await tasksClient.createTask({parent: queuePath, task: cancelTask});
      console.log(`✅ Auto-cancel task created for notification ${notificationRef.id} at ${new Date((scheduleTimestamp.seconds + 300) * 1000).toISOString()}`);

      // Store task names in notification document for later cancellation
      await notificationRef.update({
        triggerTaskName: `trigger-${notificationRef.id}`,
        cancelTaskName: `cancel-${notificationRef.id}`,
      });
    } catch (taskError) {
      console.error("⚠️  Error creating Cloud Tasks:", taskError);
      // Don't fail the whole operation if task creation fails
      // The notification is still created and can be sent manually or by the periodic scheduler
    }

    return res.status(201).json({
      success: "Notification planifiée créée avec succès",
      notificationId: notificationRef.id,
      scheduleTime: scheduleTime,
    });
  } catch (error) {
    console.error("Error creating scheduled notification:", error);
    return res.status(500).json({
      error: "Erreur lors de la création de la notification",
      details: error.message,
    });
  }
});
