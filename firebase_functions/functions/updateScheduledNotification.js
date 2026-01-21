/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

/**
 * Update a scheduled notification
 * Can only edit if status is "pending" and scheduleTime hasn't passed
 */
exports.updateScheduledNotification = functions.https.onRequest(async (req, res) => {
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
    const {notificationId, clientUid, title, body, type, scheduleTime} = req.body;

    // Validate required fields
    if (!notificationId || !clientUid) {
      return res.status(400).json({
        error: "notificationId et clientUid sont requis",
      });
    }

    // Get notification
    const notificationRef = admin.firestore().collection("scheduledNotifications").doc(notificationId);
    const notificationDoc = await notificationRef.get();

    if (!notificationDoc.exists) {
      return res.status(404).json({error: "Notification non trouvée"});
    }

    const notification = notificationDoc.data();

    // Verify notification belongs to client
    if (notification.clientUid !== clientUid) {
      return res.status(403).json({error: "Cette notification n'appartient pas à ce client"});
    }

    // Check if notification can be edited
    if (notification.status !== "pending") {
      return res.status(400).json({
        error: `Impossible de modifier une notification avec le statut "${notification.status}". Seules les notifications en attente peuvent être modifiées.`,
      });
    }

    // Check if schedule time hasn't passed
    const now = admin.firestore.Timestamp.now();
    if (notification.scheduleTime.seconds <= now.seconds) {
      return res.status(400).json({
        error: "Impossible de modifier une notification dont la date de planification est dépassée",
      });
    }

    // Prepare update data
    const updateData = {
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    // Update fields if provided
    if (title !== undefined) {
      updateData.title = title.trim();
    }

    if (body !== undefined) {
      updateData.body = body.trim();
    }

    if (type !== undefined) {
      const validTypes = ["lavage", "photoshoot", "vehicleOnline", "newVisite"];
      if (!validTypes.includes(type)) {
        return res.status(400).json({
          error: `Type invalide. Types valides: ${validTypes.join(", ")}`,
        });
      }
      updateData.type = type;
    }

    let scheduleTimestamp = null;
    if (scheduleTime !== undefined) {
      scheduleTimestamp = admin.firestore.Timestamp.fromDate(new Date(scheduleTime));
      if (scheduleTimestamp.seconds <= now.seconds) {
        return res.status(400).json({
          error: "La nouvelle date de planification doit être dans le futur",
        });
      }
      updateData.scheduleTime = scheduleTimestamp;
    }

    // Update notification
    await notificationRef.update(updateData);

    console.log(`Scheduled notification updated: ${notificationId}`);

    // If schedule time changed, cancel old tasks and create new ones
    if (scheduleTimestamp !== null) {
      try {
        const tasksClient = new CloudTasksClient();
        const project = process.env.GCLOUD_PROJECT || process.env.GCP_PROJECT;
        const location = "us-central1"; // Change if your functions are in a different region
        const queue = "default";

        const queuePath = tasksClient.queuePath(project, location, queue);

        // Cancel old tasks
        if (notification.triggerTaskName) {
          try {
            const oldTriggerTaskPath = tasksClient.taskPath(project, location, queue, notification.triggerTaskName);
            await tasksClient.deleteTask({name: oldTriggerTaskPath});
            console.log(`✅ Cancelled old trigger task: ${notification.triggerTaskName}`);
          } catch (deleteError) {
            console.log(`⚠️  Old trigger task may not exist: ${deleteError.message}`);
          }
        }

        if (notification.cancelTaskName) {
          try {
            const oldCancelTaskPath = tasksClient.taskPath(project, location, queue, notification.cancelTaskName);
            await tasksClient.deleteTask({name: oldCancelTaskPath});
            console.log(`✅ Cancelled old cancel task: ${notification.cancelTaskName}`);
          } catch (deleteError) {
            console.log(`⚠️  Old cancel task may not exist: ${deleteError.message}`);
          }
        }

        // Create new tasks with new schedule time
        const triggerUrl = `https://${location}-${project}.cloudfunctions.net/triggerScheduledNotification`;
        const cancelUrl = `https://${location}-${project}.cloudfunctions.net/autoCancelScheduledNotification`;

        const newTriggerTaskName = `trigger-${notificationId}-${Date.now()}`;
        const newCancelTaskName = `cancel-${notificationId}-${Date.now()}`;

        // Schedule trigger task at new schedule time
        const triggerTask = {
          httpRequest: {
            httpMethod: "POST",
            url: triggerUrl,
            headers: {
              "Content-Type": "application/json",
            },
            body: Buffer.from(JSON.stringify({
              notificationId: notificationId,
              clientUid: clientUid,
            })).toString("base64"),
          },
          scheduleTime: {
            seconds: scheduleTimestamp.seconds,
          },
          name: tasksClient.taskPath(project, location, queue, newTriggerTaskName),
        };

        // Schedule auto-cancel task 5 minutes after new schedule time
        const cancelTask = {
          httpRequest: {
            httpMethod: "POST",
            url: cancelUrl,
            headers: {
              "Content-Type": "application/json",
            },
            body: Buffer.from(JSON.stringify({
              notificationId: notificationId,
              clientUid: clientUid,
            })).toString("base64"),
          },
          scheduleTime: {
            seconds: scheduleTimestamp.seconds + 300,
          },
          name: tasksClient.taskPath(project, location, queue, newCancelTaskName),
        };

        // Create both new tasks
        await tasksClient.createTask({parent: queuePath, task: triggerTask});
        console.log(`✅ New trigger task created for notification ${notificationId} at ${new Date(scheduleTimestamp.seconds * 1000).toISOString()}`);

        await tasksClient.createTask({parent: queuePath, task: cancelTask});
        console.log(`✅ New auto-cancel task created for notification ${notificationId} at ${new Date((scheduleTimestamp.seconds + 300) * 1000).toISOString()}`);

        // Update task names in notification document
        await notificationRef.update({
          triggerTaskName: newTriggerTaskName,
          cancelTaskName: newCancelTaskName,
        });
      } catch (taskError) {
        console.error("⚠️  Error managing Cloud Tasks:", taskError);
        // Don't fail the whole operation if task management fails
      }
    }

    return res.status(200).json({
      success: "Notification mise à jour avec succès",
      notificationId: notificationId,
    });
  } catch (error) {
    console.error("Error updating scheduled notification:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour de la notification",
      details: error.message,
    });
  }
});
