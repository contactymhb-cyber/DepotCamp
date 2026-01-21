/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.notifyGroup = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow POST requests
  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {title, message, group} = req.body;

    // Validate required fields
    if (!title || !message || !group) {
      return res.status(400).json({
        error: "Titre, message et groupe sont requis",
      });
    }

    // Validate group value
    const validGroups = ["all", "enVente", "vendu"];
    if (!validGroups.includes(group)) {
      return res.status(400).json({
        error: "Groupe invalide. Doit être: all, enVente ou vendu",
      });
    }

    const tokens = [];
    const tokenToUid = new Map(); // Track which token belongs to which user
    const targetClientUids = []; // Track all client UIDs for read status

    if (group === "all") {
      // Get all FCM tokens (excluding admins)
      const tokensSnapshot = await admin.firestore()
          .collection("fcmTokens")
          .where("isAdmin", "==", false)
          .get();

      tokensSnapshot.forEach((doc) => {
        const data = doc.data();
        if (data.token) {
          tokens.push(data.token);
          tokenToUid.set(data.token, doc.id);
          targetClientUids.push(doc.id);
        }
      });
    } else {
      // Get clients with specific vehicleStatus
      const vehicleStatus = group; // enVente or vendu
      const clientsSnapshot = await admin.firestore()
          .collection("clients")
          .where("vehicleStatus", "==", vehicleStatus)
          .get();

      // Get UIDs of matching clients
      const uids = [];
      clientsSnapshot.forEach((doc) => {
        uids.push(doc.id);
        targetClientUids.push(doc.id);
      });

      // Get FCM tokens for these UIDs
      if (uids.length > 0) {
        for (const uid of uids) {
          const tokenDoc = await admin.firestore()
              .collection("fcmTokens")
              .doc(uid)
              .get();

          if (tokenDoc.exists) {
            const data = tokenDoc.data();
            if (data.token && !data.isAdmin) {
              tokens.push(data.token);
              tokenToUid.set(data.token, uid);
            }
          }
        }
      }
    }

    // Check if there are tokens to send to
    if (tokens.length === 0) {
      return res.status(200).json({
        warning: "Aucun appareil trouvé pour le groupe spécifié",
        group: group,
        totalSent: 0,
        totalFailed: 0,
      });
    }

    // Prepare multicast message for new FCM API
    const multicastMessage = {
      tokens: tokens,
      notification: {
        title: title,
        body: message,
      },
      data: {
        group: group,
        timestamp: Date.now().toString(),
      },
    };

    // Send notifications using sendMulticast
    const response = await admin.messaging().sendEachForMulticast(multicastMessage);


    // Process results
    let successCount = 0;
    let failureCount = 0;
    const invalidTokens = [];

    response.responses.forEach((resp, index) => {
      if (resp.success) {
        successCount++;
      } else {
        failureCount++;
        console.error(`Error sending to token ${tokens[index]}:`, resp.error);

        // Check for invalid tokens
        if (resp.error && (
          resp.error.code === "messaging/invalid-registration-token" ||
            resp.error.code === "messaging/registration-token-not-registered"
        )) {
          invalidTokens.push(tokens[index]);
        }
      }
    });

    // Remove invalid tokens from database
    if (invalidTokens.length > 0) {
      const deletePromises = invalidTokens.map((token) => {
        const uid = tokenToUid.get(token);
        if (uid) {
          console.log(`Removing invalid token for user ${uid}`);
          return admin.firestore().collection("fcmTokens").doc(uid).delete();
        }
        return Promise.resolve();
      });
      await Promise.all(deletePromises);
    }

    // eslint-disable-next-line max-len
    console.log(`Notifications sent: ${successCount} successful, ${failureCount} failed`);

    // Save notification to Firestore
    const notificationRef = await admin.firestore()
        .collection("notifications")
        .add({
          title: title,
          message: message,
          target: group, // will be: all, enVente, or vendu
          successCount: successCount,
          failureCount: failureCount,
          totalTargeted: tokens.length,
          chat: false,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
        });

    // Create read status entries for all target clients
    const readStatusPromises = targetClientUids.map((clientUid) =>
      admin.firestore()
          .collection("notificationReadStatus")
          .doc(`${notificationRef.id}_${clientUid}`)
          .set({
            notificationId: notificationRef.id,
            clientUid: clientUid,
            readByClient: false,
            readAt: null,
          }),
    );
    await Promise.all(readStatusPromises);

    return res.status(200).json({
      success: "Notifications envoyées",
      group: group,
      totalSent: successCount,
      totalFailed: failureCount,
      totalTokens: tokens.length,
      invalidTokensRemoved: invalidTokens.length,
    });
  } catch (error) {
    console.error("Error sending notifications:", error);
    return res.status(500).json({
      error: "Erreur lors de l'envoi des notifications",
      details: error.message || error.toString() || "Unknown error",
      code: error.code,
    });
  }
});
