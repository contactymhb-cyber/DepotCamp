/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * Scheduled function that runs every 1 minute to:
 * 1. Check for notifications whose scheduleTime has arrived
 * 2. Send FCM notifications
 * 3. Update status to "sent" or "failed"
 * 4. Auto-cancel notifications that are >5 minutes past scheduleTime
 *
 * This function runs as a fallback in case Cloud Tasks fail
 * This function is automatically deployed and scheduled by Firebase.
 * No manual Cloud Scheduler setup needed.
 */
exports.checkScheduledNotificationsScheduler = functions.pubsub.schedule("every 1 minutes").onRun(async (context) => {
  console.log("🔄 Running checkScheduledNotificationsScheduler...");

  try {
    const now = admin.firestore.Timestamp.now();
    const fiveMinutesAgo = admin.firestore.Timestamp.fromMillis(now.toMillis() - 300000); // 5 minutes ago

    // Query notifications that are pending and scheduled for now or earlier
    const notificationsSnapshot = await admin.firestore()
        .collection("scheduledNotifications")
        .where("status", "==", "pending")
        .where("scheduleTime", "<=", now)
        .get();

    console.log(`Found ${notificationsSnapshot.size} notifications to process`);

    let sentCount = 0;
    let cancelledCount = 0;
    let failedCount = 0;

    for (const doc of notificationsSnapshot.docs) {
      const notification = doc.data();
      const notificationRef = doc.ref;

      try {
        // Check if notification is more than 5 minutes past schedule time - auto cancel
        if (notification.scheduleTime.seconds < fiveMinutesAgo.seconds) {
          console.log(`⏰ Auto-cancelling notification ${notification.notificationId} - more than 5 minutes past schedule time`);
          await notificationRef.update({
            status: "cancelled",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
          cancelledCount++;
          continue;
        }

        // Get FCM tokens for client
        const fcmTokensSnapshot = await admin.firestore()
            .collection("fcmTokens")
            .where("uid", "==", notification.clientUid)
            .get();

        const tokens = [];
        fcmTokensSnapshot.forEach((tokenDoc) => {
          if (tokenDoc.data().token) {
            tokens.push(tokenDoc.data().token);
          }
        });

        if (tokens.length === 0) {
          console.log(`⚠️  No FCM tokens found for client: ${notification.clientUid}, notification: ${notification.notificationId}`);
          // Mark as failed
          await notificationRef.update({
            status: "failed",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
          failedCount++;
          continue;
        }

        // Save notification to history FIRST (so we have the ID for FCM)
        let historyNotificationId = null;
        try {
          const historyNotificationRef = await admin.firestore()
              .collection("notifications")
              .add({
                title: notification.title,
                message: notification.body,
                target: "individual",
                client: notification.clientUid,
                emailSent: false,
                fcmSent: false, // Will update after FCM sent
                chat: false,
                readByClient: false,
                type: notification.type, // Use the specific type (lavage, photoshoot, etc.)
                scheduledNotificationId: notification.notificationId,
                timestamp: admin.firestore.FieldValue.serverTimestamp(),
              });

          historyNotificationId = historyNotificationRef.id;

          // Create read status entry
          await admin.firestore()
              .collection("notificationReadStatus")
              .doc(`${historyNotificationRef.id}_${notification.clientUid}`)
              .set({
                notificationId: historyNotificationRef.id,
                clientUid: notification.clientUid,
                readByClient: false,
                readAt: null,
              });

          console.log(`Notification saved to history: ${historyNotificationRef.id}`);
        } catch (saveError) {
          console.error("Error saving notification to history:", saveError);
          // Don't fail the whole operation if saving notification fails
        }

        // Send FCM notification with history notificationId
        const message = {
          notification: {
            title: notification.title,
            body: notification.body,
          },
          data: {
            type: notification.type,
            scheduledNotificationId: notification.notificationId,
            notificationId: historyNotificationId || "", // History notification ID for marking as read
            clientUid: notification.clientUid,
          },
          tokens: tokens,
        };

        const response = await admin.messaging().sendEachForMulticast(message);

        console.log(`📧 Sent notification ${notification.notificationId} to ${tokens.length} tokens`);
        console.log(`✅ Success: ${response.successCount}, ❌ Failures: ${response.failureCount}`);

        const fcmSuccess = response.successCount > 0;

        // Update notification status to sent
        await notificationRef.update({
          status: "sent",
          sentAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Update history notification with FCM status
        if (historyNotificationId) {
          try {
            await admin.firestore()
                .collection("notifications")
                .doc(historyNotificationId)
                .update({fcmSent: fcmSuccess});
          } catch (updateError) {
            console.error("Error updating history notification FCM status:", updateError);
          }
        }

        console.log(`✅ Notification ${notification.notificationId} marked as sent`);
        sentCount++;
      } catch (error) {
        console.error(`❌ Error sending notification ${notification.notificationId}:`, error);

        // Mark notification as failed
        await notificationRef.update({
          status: "failed",
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        failedCount++;
      }
    }

    console.log(`✅ checkScheduledNotificationsScheduler completed: Total: ${notificationsSnapshot.size}, Sent: ${sentCount}, Failed: ${failedCount}, Cancelled: ${cancelledCount}`);
    return null;
  } catch (error) {
    console.error("❌ Error in checkScheduledNotificationsScheduler:", error);
    throw error;
  }
});
