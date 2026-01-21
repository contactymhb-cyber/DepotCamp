/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {CloudTasksClient} = require("@google-cloud/tasks");

/**
 * Cancel a scheduled notification (set status to cancelled)
 * Can only cancel pending notifications
 */
exports.cancelScheduledNotification = functions.https.onRequest(async (req, res) => {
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
    const {notificationId, clientUid} = req.body;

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

    // Check if notification can be cancelled
    if (notification.status !== "pending") {
      return res.status(400).json({
        error: `Impossible d'annuler une notification avec le statut "${notification.status}". Seules les notifications en attente peuvent être annulées.`,
      });
    }

    // Cancel notification (set status to cancelled)
    await notificationRef.update({
      status: "cancelled",
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(`Scheduled notification cancelled: ${notificationId}`);

    // Cancel associated Cloud Tasks
    try {
      const tasksClient = new CloudTasksClient();
      const project = process.env.GCLOUD_PROJECT || process.env.GCP_PROJECT;
      const location = "us-central1"; // Change if your functions are in a different region
      const queue = "default";

      // Cancel trigger task
      if (notification.triggerTaskName) {
        try {
          const triggerTaskPath = tasksClient.taskPath(project, location, queue, notification.triggerTaskName);
          await tasksClient.deleteTask({name: triggerTaskPath});
          console.log(`✅ Cancelled trigger task: ${notification.triggerTaskName}`);
        } catch (deleteError) {
          console.log(`⚠️  Trigger task may not exist or already executed: ${deleteError.message}`);
        }
      }

      // Cancel auto-cancel task
      if (notification.cancelTaskName) {
        try {
          const cancelTaskPath = tasksClient.taskPath(project, location, queue, notification.cancelTaskName);
          await tasksClient.deleteTask({name: cancelTaskPath});
          console.log(`✅ Cancelled auto-cancel task: ${notification.cancelTaskName}`);
        } catch (deleteError) {
          console.log(`⚠️  Cancel task may not exist or already executed: ${deleteError.message}`);
        }
      }
    } catch (taskError) {
      console.error("⚠️  Error cancelling Cloud Tasks:", taskError);
      // Don't fail the whole operation if task cancellation fails
    }

    return res.status(200).json({
      success: "Notification annulée avec succès",
      notificationId: notificationId,
    });
  } catch (error) {
    console.error("Error cancelling scheduled notification:", error);
    return res.status(500).json({
      error: "Erreur lors de l'annulation de la notification",
      details: error.message,
    });
  }
});
