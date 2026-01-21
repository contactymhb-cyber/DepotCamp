/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const https = require("https");

exports.changePassword = functions.https.onRequest(async (req, res) => {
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
    const {uid, newPassword, oldPassword} = req.body;

    // Validate required fields
    if (!uid || !newPassword || !oldPassword) {
      return res.status(400).json({
        error: "Champs requis manquants",
        details: "UID, ancien mot de passe et nouveau mot de passe sont requis",
      });
    }

    // Validate new password length
    if (newPassword.length < 6) {
      return res.status(400).json({
        error: "Mot de passe trop court",
        details: "Le nouveau mot de passe doit contenir au moins 6 caractères",
      });
    }

    // Get user record and email for password verification
    let userRecord;
    try {
      userRecord = await admin.auth().getUser(uid);
      console.log("User found:", userRecord.email);
    } catch (error) {
      if (error.code === "auth/user-not-found") {
        return res.status(404).json({
          error: "Utilisateur introuvable",
          details: `Aucun utilisateur trouvé avec l'UID: ${uid}`,
        });
      }
      throw error;
    }

    // Check if user has an email (required for password verification)
    if (!userRecord.email) {
      return res.status(400).json({
        error: "Email manquant",
        details: "L'utilisateur doit avoir une adresse email pour changer le mot de passe",
      });
    }

    // Verify old password using Firebase Auth REST API
    const apiKey = "AIzaSyA2BnJqHuCrv4Il3VqPi0WmNesdQRWuXsE";
    if (!apiKey) {
      console.error("Firebase API key not configured");
      return res.status(500).json({
        error: "Configuration manquante",
        details: "Clé API Firebase non configurée",
      });
    }

    try {
      const verifyPasswordResult = await verifyPassword(userRecord.email, oldPassword, apiKey);
      if (!verifyPasswordResult.success) {
        return res.status(403).json({
          error: "Ancien mot de passe incorrect",
          details: "L'ancien mot de passe fourni est incorrect",
        });
      }
    } catch (verifyError) {
      console.error("Password verification error:", verifyError);
      if (verifyError.message.includes("INVALID_PASSWORD") || verifyError.message.includes("EMAIL_NOT_FOUND")) {
        return res.status(403).json({
          error: "Ancien mot de passe incorrect",
          details: "L'ancien mot de passe fourni est incorrect",
        });
      }
      if (verifyError.message.includes("USER_DISABLED")) {
        return res.status(403).json({
          error: "Compte désactivé",
          details: "Ce compte utilisateur a été désactivé",
        });
      }
      throw verifyError;
    }

    // Update password after successful verification
    await admin.auth().updateUser(uid, {
      password: newPassword,
    });

    console.log("Password updated successfully for user:", uid);

    return res.status(200).json({
      success: true,
      message: "Mot de passe modifié avec succès",
      uid: uid,
    });
  } catch (error) {
    console.error("Error changing password:", error);

    if (error.code === "auth/invalid-uid") {
      return res.status(400).json({
        error: "UID invalide",
        details: "Le format de l'UID est incorrect",
      });
    }
    if (error.code === "auth/weak-password") {
      return res.status(400).json({
        error: "Mot de passe faible",
        details: "Le nouveau mot de passe n'est pas assez sécurisé",
      });
    }

    return res.status(500).json({
      error: "Erreur lors du changement de mot de passe",
      details: error.message,
    });
  }
});

/**
 * Helper function to verify password using Firebase Auth REST API
 * @param {string} email - User's email address
 * @param {string} password - Password to verify
 * @param {string} apiKey - Firebase API key
 * @return {Promise<Object>} Promise that resolves with verification result
 */
async function verifyPassword(email, password, apiKey) {
  return new Promise((resolve, reject) => {
    const data = JSON.stringify({
      email: email,
      password: password,
      returnSecureToken: true,
    });

    const options = {
      hostname: "identitytoolkit.googleapis.com",
      port: 443,
      path: `/v1/accounts:signInWithPassword?key=${apiKey}`,
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Content-Length": data.length,
      },
    };

    const req = https.request(options, (res) => {
      let responseData = "";

      res.on("data", (chunk) => {
        responseData += chunk;
      });

      res.on("end", () => {
        try {
          const parsedData = JSON.parse(responseData);

          if (res.statusCode === 200 && parsedData.localId) {
            resolve({success: true, data: parsedData});
          } else {
            reject(new Error((parsedData.error && parsedData.error.message) || "Password verification failed"));
          }
        } catch (parseError) {
          reject(new Error("Failed to parse response"));
        }
      });
    });

    req.on("error", (error) => {
      reject(error);
    });

    req.write(data);
    req.end();
  });
}
