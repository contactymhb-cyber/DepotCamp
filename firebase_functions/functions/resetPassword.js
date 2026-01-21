/* eslint-disable max-len */
const {sendEmail} = require("./sendEmail");
const functions = require("firebase-functions");
const admin = require("firebase-admin");

exports.resetPassword = functions.https.onRequest(async (req, res) => {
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
    const {email} = req.body;

    // Validate required field
    if (!email) {
      return res.status(400).json({
        error: "Email requis",
        details: "L'adresse email est requise",
      });
    }

    // Validate email format
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({
        error: "Email invalide",
        details: "Le format de l'email est incorrect",
      });
    }

    // Check if user exists
    try {
      const userRecord = await admin.auth().getUserByEmail(email);
      console.log("User found:", userRecord.uid);
    } catch (error) {
      if (error.code === "auth/user-not-found") {
        return res.status(404).json({
          error: "Utilisateur introuvable",
          details: `Aucun utilisateur trouvé avec l'email: ${email}`,
        });
      }
      throw error;
    }

    // Generate password reset link
    const resetLink = await admin.auth().generatePasswordResetLink(email, {
      // Optional: Add your custom action code settings
      url: "https://depotcamp.fr/reset-password", // Redirect URL after reset
    });

    // You can either:
    // 1. Send the link via your own email service (recommended for custom templates)
    // 2. Or use Firebase's built-in email service (simpler but less customizable)


    const emailSubject = "Réinitialisation de votre mot de passe DepotCamp";
    const emailBody = `
      <!DOCTYPE html>
      <html>
      <head>
        <style>
          body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; background-color: #f5f5f5; }
          .container { max-width: 600px; margin: 20px auto; background-color: white; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
          .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; }
          .header h1 { margin: 0; font-size: 24px; font-weight: 600; }
          .content { padding: 30px; }
          .button { display: inline-block; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 14px 30px; text-decoration: none; border-radius: 6px; margin: 20px 0; font-weight: 600; }
          .warning { background-color: #fff3cd; border-left: 4px solid #ffc107; padding: 15px; margin: 20px 0; border-radius: 4px; }
          .footer { background-color: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; font-size: 14px; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>🔐 Réinitialisation de mot de passe</h1>
          </div>
          
          <div class="content">
            <p>Bonjour,</p>
            <p>Vous avez demandé la réinitialisation de votre mot de passe DepotCamp. Cliquez sur le bouton ci-dessous pour créer un nouveau mot de passe :</p>
            
            <center>
              <a href="${resetLink}" class="button" style="color: white;">
                Réinitialiser mon mot de passe
              </a>
            </center>
            
            <div class="warning">
              <strong>⚠️ Important</strong><br>
              • Ce lien expirera dans 1 heure<br>
              • Si vous n'avez pas demandé cette réinitialisation, ignorez cet email<br>
              • Pour des raisons de sécurité, ne partagez pas ce lien
            </div>
            
            <p style="color: #666; font-size: 14px;">
              Si le bouton ne fonctionne pas, copiez et collez ce lien dans votre navigateur :<br>
              <span style="word-break: break-all; color: #667eea;">${resetLink}</span>
            </p>
          </div>
          
          <div class="footer">
            <p>Cet email a été envoyé suite à une demande de réinitialisation.</p>
            <p>© 2024 DepotCamp - Tous droits réservés</p>
          </div>
        </div>
      </body>
      </html>
    `;

    const emailResult = await sendEmail(email, emailSubject, emailBody);

    if (!emailResult.success) {
      console.error("Failed to send reset email:", emailResult.error);
      return res.status(500).json({
        error: "Erreur d'envoi",
        details: "Impossible d'envoyer l'email de réinitialisation",
      });
    }

    console.log("Password reset email sent to:", email);

    return res.status(200).json({
      success: true,
      message: "Email de réinitialisation envoyé avec succès",
      email: email,
    });
  } catch (error) {
    console.error("Error sending reset email:", error);

    if (error.code === "auth/invalid-email") {
      return res.status(400).json({
        error: "Email invalide",
        details: "L'adresse email n'est pas valide",
      });
    }
    if (error.code === "auth/user-disabled") {
      return res.status(403).json({
        error: "Compte désactivé",
        details: "Ce compte utilisateur a été désactivé",
      });
    }

    return res.status(500).json({
      error: "Erreur lors de la réinitialisation",
      details: error.message,
    });
  }
});
