/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {sendEmail} = require("./sendEmail");

exports.createAdmin = functions.https.onRequest(async (req, res) => {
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
    const {email, password, name} = req.body;

    // Validate required fields
    if (!email || !password || !name) {
      return res.status(400).json({
        error: "Champs requis manquants",
        details: "Email, mot de passe et nom sont requis",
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

    // Validate password length
    if (password.length < 6) {
      return res.status(400).json({
        error: "Mot de passe trop court",
        details: "Le mot de passe doit contenir au moins 6 caractères",
      });
    }

    // Check if admin already exists in Firestore
    const existingAdminQuery = await admin.firestore()
        .collection("admins")
        .where("email", "==", email)
        .limit(1)
        .get();

    if (!existingAdminQuery.empty) {
      return res.status(409).json({
        error: "Administrateur déjà existant",
        details: `Un administrateur avec l'email ${email} existe déjà`,
      });
    }

    // Create user in Firebase Auth
    let userRecord;
    try {
      userRecord = await admin.auth().createUser({
        email: email,
        password: password,
        displayName: name,
        emailVerified: false,
      });
      console.log("Admin user created in Auth:", userRecord.uid);
    } catch (authError) {
      console.error("Error creating auth user:", authError);

      if (authError.code === "auth/email-already-exists") {
        return res.status(409).json({
          error: "Email déjà utilisé",
          details: "Un utilisateur avec cet email existe déjà",
        });
      }
      if (authError.code === "auth/invalid-email") {
        return res.status(400).json({
          error: "Email invalide",
          details: "L'adresse email n'est pas valide",
        });
      }
      if (authError.code === "auth/weak-password") {
        return res.status(400).json({
          error: "Mot de passe faible",
          details: "Le mot de passe n'est pas assez sécurisé",
        });
      }

      return res.status(400).json({
        error: "Erreur de création d'utilisateur",
        details: authError.message,
      });
    }

    // Create admin document in Firestore
    try {
      await admin.firestore()
          .collection("admins")
          .doc(userRecord.uid)
          .set({
            uid: userRecord.uid,
            email: email,
            name: name,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            active: true,
          });
      console.log("Admin document created in Firestore");
    } catch (firestoreError) {
      console.error("Error creating admin document:", firestoreError);

      // Rollback: delete the created auth user
      await admin.auth().deleteUser(userRecord.uid);

      return res.status(500).json({
        error: "Erreur de création du document administrateur",
        details: "L'utilisateur n'a pas pu être créé. Veuillez réessayer.",
      });
    }

    // Set custom claims for admin role
    try {
      await admin.auth().setCustomUserClaims(userRecord.uid, {
        admin: true,
        role: "admin",
      });
      console.log("Admin custom claims set");
    } catch (claimsError) {
      console.error("Error setting custom claims:", claimsError);
      // Don't fail the whole operation for this
    }

    // Send welcome email to admin
    const emailSubject = "Bienvenue sur DepotCamp Backoffice - Compte Administrateur";
    const emailBody = `
      <!DOCTYPE html>
      <html>
      <head>
        <style>
          body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; background-color: #f5f5f5; }
          .container { max-width: 600px; margin: 20px auto; background-color: white; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
          .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 40px 30px; text-align: center; }
          .header h1 { margin: 0; font-size: 28px; font-weight: 600; }
          .header .subtitle { margin-top: 10px; font-size: 16px; opacity: 0.95; }
          .admin-badge { display: inline-block; background: rgba(255,255,255,0.2); padding: 5px 15px; border-radius: 20px; margin-top: 15px; font-size: 14px; }
          .content { padding: 30px; }
          .welcome-text { font-size: 16px; color: #555; margin-bottom: 25px; }
          .credentials-box { background: linear-gradient(135deg, #667eea15 0%, #764ba215 100%); border: 2px solid #667eea30; padding: 25px; border-radius: 10px; margin: 25px 0; }
          .credentials-box h3 { margin-top: 0; color: #667eea; font-size: 18px; }
          .credential-item { background: white; padding: 15px; border-radius: 6px; margin: 10px 0; border-left: 3px solid #667eea; }
          .label { font-size: 12px; color: #666; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 5px; }
          .value { font-size: 16px; font-weight: 600; color: #333; font-family: 'Courier New', monospace; }
          .access-info { background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0; }
          .access-info h4 { color: #495057; margin-top: 0; }
          .access-info ul { margin: 10px 0; padding-left: 20px; }
          .access-info li { margin: 8px 0; color: #666; }
          .security-note { background: #fff3cd; border-left: 4px solid #ffc107; padding: 15px; margin: 20px 0; border-radius: 4px; }
          .security-note strong { color: #856404; }
          .button { display: inline-block; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 12px 30px; text-decoration: none; border-radius: 6px; margin-top: 20px; font-weight: 600; }
          .footer { background-color: #f8f9fa; padding: 25px; text-align: center; color: #6c757d; font-size: 14px; border-top: 1px solid #dee2e6; }
          .footer .support { margin-top: 10px; font-size: 12px; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>🎉 Bienvenue sur DepotCamp Backoffice</h1>
            <div class="subtitle">Votre compte administrateur a été créé avec succès</div>
            <div class="admin-badge">👨‍💼 ADMINISTRATEUR</div>
          </div>
          
          <div class="content">
            <div class="welcome-text">
              Bonjour <strong>${name}</strong>,<br><br>
              Nous sommes heureux de vous accueillir en tant qu'administrateur de DepotCamp Backoffice. 
              Votre compte a été configuré avec succès et vous pouvez maintenant accéder à toutes les fonctionnalités d'administration.
            </div>
            
            <div class="credentials-box">
              <h3>🔐 Vos Identifiants de Connexion</h3>
              <div class="credential-item">
                <div class="label">Adresse Email</div>
                <div class="value">${email}</div>
              </div>
              <div class="credential-item">
                <div class="label">Mot de Passe</div>
                <div class="value">${password}</div>
              </div>
            </div>
            
            <div class="access-info">
              <h4>📋 Vos Privilèges Administrateur</h4>
              <ul>
                <li>Gestion complète des clients</li>
                <li>Envoi de notifications push et email</li>
                <li>Gestion des prix des véhicules</li>
              </ul>
            </div>
            
            <center>
              <a href="https://depotcamp-dev.netlify.app/" class="button" style="color: white;">
                Accéder au Backoffice →
              </a>
            </center>
          </div>
          
          <div class="footer">
            <strong>DepotCamp Backoffice</strong><br>
            <div class="support">
              Besoin d'aide ? Contactez le support technique<br>
              📧 support@depotcamp.fr | 📱 04.32.44.25.29
            </div>
            <div style="margin-top: 15px; font-size: 11px; color: #999;">
              © 2025 DepotCamp - Tous droits réservés
            </div>
          </div>
        </div>
      </body>
      </html>
    `;

    const emailResult = await sendEmail(email, emailSubject, emailBody);

    if (!emailResult.success) {
      console.error("Failed to send admin welcome email:", emailResult.error);
      // Don't fail the operation if email fails
    }

    return res.status(201).json({
      success: true,
      message: "Administrateur créé avec succès",
      data: {
        uid: userRecord.uid,
        email: email,
        name: name,
      },
    });
  } catch (error) {
    console.error("Unexpected error:", error);
    return res.status(500).json({
      error: "Erreur serveur",
      details: "Une erreur inattendue s'est produite",
    });
  }
});
