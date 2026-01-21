const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.updateReferrals = functions.https.onRequest(async (req, res) => {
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
    return res.status(405).json({error: "Method not allowed"});
  }

  try {
    const {uid, referrals} = req.body;

    // Validate required fields
    if (!uid || !Array.isArray(referrals)) {
      return res.status(400).json({
        error: "UID and referrals array are required",
      });
    }

    // Validate referrals array length
    if (referrals.length > 3) {
      return res.status(400).json({
        error: "Referrals array cannot exceed 3 items",
      });
    }

    // Get client reference
    const clientRef = admin.firestore().collection("clients").doc(uid);
    const clientDoc = await clientRef.get();

    if (!clientDoc.exists) {
      return res.status(404).json({
        error: "Client not found",
      });
    }

    // Prepare update object
    const updateData = {
      referralPlate1: referrals[0] || null,
      referralPlate2: referrals[1] || null,
      referralPlate3: referrals[2] || null,
      referralsUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    // Force update all referral fields
    await clientRef.update(updateData);

    return res.status(200).json({
      success: true,
      message: "Referrals updated successfully",
      uid: uid,
      referrals: {
        referralPlate1: updateData.referralPlate1,
        referralPlate2: updateData.referralPlate2,
        referralPlate3: updateData.referralPlate3,
      },
    });
  } catch (error) {
    console.error("Error updating referrals:", error);
    return res.status(500).json({
      error: "Error updating referrals",
      details: error.message,
    });
  }
});
