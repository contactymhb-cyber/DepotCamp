/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.sendMessage = functions.https.onRequest(async (req, res) => {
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
    // Extract parameters (with new attachment fields)
    const {
      message,
      isSenderClient,
      clientUid,
      senderUid,
      type = "text",
      attachmentUrl,
      attachmentFileName,
      attachmentFileSize,
      thumbnailUrl,
    } = req.body;

    // ========================================
    // VALIDATION
    // ========================================

    // Validate required basic fields
    if (isSenderClient === undefined || !clientUid || !senderUid) {
      return res.status(400).json({
        error: "isSenderClient, clientUid, et senderUid sont requis",
      });
    }

    // Validate message type
    const validTypes = ["text", "image", "video", "file"];
    if (!validTypes.includes(type)) {
      return res.status(400).json({
        error: `Type de message invalide. Doit être l'un de: ${validTypes.join(", ")}`,
      });
    }

    // Validate message content based on type
    if (type === "text" && !message?.trim()) {
      return res.status(400).json({
        error: "Le message est requis pour les messages texte",
      });
    }

    // Validate attachment fields for non-text messages
    if (type !== "text") {
      if (!attachmentUrl) {
        return res.status(400).json({
          error: "attachmentUrl est requis pour les messages non-texte",
        });
      }

      if (!attachmentFileName) {
        return res.status(400).json({
          error: "attachmentFileName est requis quand une pièce jointe est présente",
        });
      }

      if (!attachmentFileSize) {
        return res.status(400).json({
          error: "attachmentFileSize est requis quand une pièce jointe est présente",
        });
      }

      // Validate Firebase Storage URLs
      const storageUrlPattern = /^https:\/\/firebasestorage\.googleapis\.com\/.+/;
      if (!storageUrlPattern.test(attachmentUrl)) {
        return res.status(400).json({
          error: "attachmentUrl doit être une URL Firebase Storage valide",
        });
      }

      if (thumbnailUrl && !storageUrlPattern.test(thumbnailUrl)) {
        return res.status(400).json({
          error: "thumbnailUrl doit être une URL Firebase Storage valide",
        });
      }

      // Validate file size (max 50MB)
      const maxSize = 50 * 1024 * 1024;
      if (attachmentFileSize > maxSize) {
        return res.status(400).json({
          error: "La taille du fichier dépasse la limite maximale (50MB)",
        });
      }

      if (attachmentFileSize < 0) {
        return res.status(400).json({
          error: "La taille du fichier doit être un nombre positif",
        });
      }
    }

    // ========================================
    // DATABASE OPERATIONS
    // ========================================

    const db = admin.firestore();
    const chatRef = db.collection("chat").doc(clientUid);

    // Calculate unread counts
    let unreadCountForClient = 0;
    let unreadCountForSupport = 0;

    if (!isSenderClient) {
      // If support sends, count unread messages for client
      const unreadForClientQuery = await chatRef
          .collection("messages")
          .where("isSenderClient", "==", false)
          .where("isReadByClient", "==", false)
          .get();
      unreadCountForClient = unreadForClientQuery.size + 1; // +1 for the new message
    } else {
      // If client sends, count unread messages for support
      const unreadForSupportQuery = await chatRef
          .collection("messages")
          .where("isSenderClient", "==", true)
          .where("isReadBySupport", "==", false)
          .get();
      unreadCountForSupport = unreadForSupportQuery.size + 1; // +1 for the new message
    }

    // Get client data
    const clientDoc = await db.collection("clients").doc(clientUid).get();
    const clientEmail = clientDoc.data().email;
    const clientName = clientDoc.data().firstName || "Client";

    // Prepare lastMessage text based on message type
    let lastMessage;
    if (type === "text") {
      lastMessage = message;
    } else if (message && message.trim()) {
      // Has caption
      lastMessage = message;
    } else {
      // No caption - show attachment type
      const typeLabels = {
        image: "📷 Photo",
        video: "🎥 Vidéo",
        file: "📎 Fichier",
      };
      lastMessage = typeLabels[type] || "Pièce jointe";
    }

    // Update or create metadata
    const metadataDocRef = db.collection("chat").doc(clientUid);
    const metadataSnap = await metadataDocRef.get();

    if (!metadataSnap.exists) {
      await metadataDocRef.set({
        uid: clientUid,
        dateCreated: admin.firestore.FieldValue.serverTimestamp(),
        lastMessage: lastMessage,
        lastMessageDate: admin.firestore.FieldValue.serverTimestamp(),
        readByClient: isSenderClient,
        readBySupport: !isSenderClient,
        unreadCountForClient: isSenderClient ? 0 : 1,
        unreadCountForSupport: isSenderClient ? 1 : 0,
      });
    } else {
      const existingData = metadataSnap.data();
      await metadataDocRef.update({
        lastMessage: lastMessage,
        lastMessageDate: admin.firestore.FieldValue.serverTimestamp(),
        readByClient: isSenderClient ? true : false,
        readBySupport: !isSenderClient ? true : false,
        unreadCountForClient: isSenderClient ? existingData.unreadCountForClient || 0 : unreadCountForClient,
        unreadCountForSupport: isSenderClient ? unreadCountForSupport : existingData.unreadCountForSupport || 0,
      });
    }

    // Create message document with attachment fields
    const messageData = {
      sender: senderUid,
      senderName: isSenderClient ? clientName : "Support",
      isSenderClient,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
      message: message || "",
      isReadByClient: isSenderClient ? true : false,
      isReadBySupport: !isSenderClient ? true : false,
      type: type,
      attachmentUrl: attachmentUrl || null,
      attachmentFileName: attachmentFileName || null,
      attachmentFileSize: attachmentFileSize || null,
      thumbnailUrl: thumbnailUrl || null,
    };

    const messageRef = await chatRef.collection("messages").add(messageData);

    // ========================================
    // FCM NOTIFICATIONS
    // ========================================

    let notificationsSent = 0;
    const fcmErrors = [];

    // Prepare notification body based on message type
    let notificationBody;
    if (type === "text") {
      notificationBody = message;
    } else if (message && message.trim()) {
      // Has caption
      notificationBody = message;
    } else {
      // No caption - show attachment type
      const typeLabels = {
        image: "a envoyé une photo",
        video: "a envoyé une vidéo",
        file: "a envoyé un fichier",
      };
      notificationBody = typeLabels[type] || "a envoyé une pièce jointe";
    }

    if (isSenderClient) {
      // Client sends message - notify all admins
      const adminTokensSnapshot = await db.collection("fcmTokens")
          .where("isAdmin", "==", true)
          .get();

      const title = `Nouveau message de ${clientName}`;

      for (const tokenDoc of adminTokensSnapshot.docs) {
        try {
          const token = tokenDoc.data().token;

          const fcmMessage = {
            token,
            notification: {
              title: title,
              body: notificationBody,
            },
            data: {
              type: "chat",
              chatId: clientUid,
              messageId: messageRef.id,
              messageType: type,
              timestamp: Date.now().toString(),
              click_action: "FLUTTER_NOTIFICATION_CLICK",
              route: "/chat",
              fromClient: "true",
              clientEmail: clientEmail,
            },
            android: {
              priority: "high",
              notification: {
                channelId: "chat_messages",
                sound: "default",
              },
            },
            apns: {
              payload: {
                aps: {
                  sound: "default",
                },
              },
            },
          };

          await admin.messaging().send(fcmMessage);
          notificationsSent++;
        } catch (fcmError) {
          console.error(`Erreur envoi FCM à l'admin ${tokenDoc.id}:`, fcmError);
          fcmErrors.push({adminId: tokenDoc.id, error: fcmError.code});

          if (
            fcmError.code === "messaging/invalid-registration-token" ||
            fcmError.code === "messaging/registration-token-not-registered"
          ) {
            await db.collection("fcmTokens").doc(tokenDoc.id).delete();
            console.log(`Token FCM supprimé pour l'admin ${tokenDoc.id}`);
          }
        }
      }

      // Save notification for support
      await db.collection("notifications").add({
        title: title,
        message: notificationBody,
        target: "support",
        client: clientEmail,
        emailSent: false,
        fcmSent: notificationsSent > 0,
        fcmSentCount: notificationsSent,
        chat: true,
        readBySupport: false,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
      });
    } else {
      // Support sends message - notify the client
      try {
        const tokenDoc = await db.collection("fcmTokens").doc(clientUid).get();

        if (tokenDoc.exists && tokenDoc.data().token && !tokenDoc.data().isAdmin) {
          const token = tokenDoc.data().token;
          const title = "Nouveau message du support";

          // For support messages, show friendly notification text
          let supportNotificationBody;
          if (type === "text") {
            supportNotificationBody = message;
          } else if (message && message.trim()) {
            supportNotificationBody = message;
          } else {
            const typeLabels = {
              image: "vous a envoyé une photo",
              video: "vous a envoyé une vidéo",
              file: "vous a envoyé un fichier",
            };
            supportNotificationBody = typeLabels[type] || "vous a envoyé une pièce jointe";
          }

          const fcmMessage = {
            token,
            notification: {
              title: title,
              body: supportNotificationBody,
            },
            data: {
              type: "chat",
              chatId: clientUid,
              messageId: messageRef.id,
              messageType: type,
              timestamp: Date.now().toString(),
              click_action: "FLUTTER_NOTIFICATION_CLICK",
              route: "/chat",
            },
            android: {
              priority: "high",
              notification: {
                channelId: "chat_messages",
                sound: "default",
              },
            },
            apns: {
              payload: {
                aps: {
                  sound: "default",
                  badge: unreadCountForClient,
                },
              },
            },
          };

          await admin.messaging().send(fcmMessage);
          notificationsSent = 1;

          // Save notification for individual client
          const notificationRef = await db.collection("notifications").add({
            title: title,
            message: supportNotificationBody,
            target: "individual",
            client: clientEmail,
            emailSent: false,
            fcmSent: true,
            chat: true,
            readByClient: false,
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
          });

          // Create read status entry for this client
          await db.collection("notificationReadStatus").doc(`${notificationRef.id}_${clientUid}`).set({
            notificationId: notificationRef.id,
            clientUid: clientUid,
            readByClient: false,
            readAt: null,
          });
        }
      } catch (fcmError) {
        console.error("Erreur envoi FCM:", fcmError);
        if (
          fcmError.code === "messaging/invalid-registration-token" ||
          fcmError.code === "messaging/registration-token-not-registered"
        ) {
          await db.collection("fcmTokens").doc(clientUid).delete();
          console.log(`Token FCM supprimé pour le client ${clientUid}`);
        }

        // Still save notification even if FCM failed
        const notificationRef = await db.collection("notifications").add({
          title: "Nouveau message du support",
          message: notificationBody,
          target: "individual",
          client: clientEmail,
          emailSent: false,
          fcmSent: false,
          chat: true,
          readByClient: false,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Create read status entry for this client
        await db.collection("notificationReadStatus").doc(`${notificationRef.id}_${clientUid}`).set({
          notificationId: notificationRef.id,
          clientUid: clientUid,
          readByClient: false,
          readAt: null,
        });
      }
    }

    return res.status(200).json({
      success: "Message envoyé avec succès",
      messageId: messageRef.id,
      chatId: clientUid,
      messageType: type,
      hasAttachment: type !== "text",
      notificationsSent,
      unreadCountForClient,
      unreadCountForSupport,
      ...(fcmErrors.length > 0 && {fcmErrors}),
    });
  } catch (error) {
    console.error("Erreur sendMessage:", error);
    return res.status(500).json({
      error: "Erreur lors de l'envoi du message",
      details: error.message,
    });
  }
});
