/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.markChatAsReadBySupport = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    return res.status(204).send("");
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Method not allowed"});
  }

  try {
    const {uid} = req.body;

    if (!uid) {
      return res.status(400).json({error: "uid is required"});
    }

    const db = admin.firestore();
    const chatRef = db.collection("chat").doc(uid);

    // Update metadata - mark as read by support
    await chatRef.update({
      readBySupport: true,
      unreadCountForSupport: 0,
    });

    // Mark all unread client messages as read by support
    const unreadMessages = await chatRef
        .collection("messages")
        .where("isSenderClient", "==", true)
        .where("isReadBySupport", "==", false)
        .get();

    const batch = db.batch();
    unreadMessages.forEach((doc) => {
      batch.update(doc.ref, {isReadBySupport: true});
    });

    await batch.commit();

    return res.status(200).json({
      success: true,
      message: `Marked chat ${uid} as read by support`,
      updatedMessages: unreadMessages.size,
    });
  } catch (error) {
    console.error("Error marking chat as read by support:", error);
    return res.status(500).json({
      error: "Error marking chat as read by support",
      details: error.message,
    });
  }
});
