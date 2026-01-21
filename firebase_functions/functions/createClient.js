/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {sendEmail} = require("./sendEmail");

// Validation functions
const validators = {
  firstName: (value) => {
    if (!value || value.trim().length < 2) return false;
    if (value.trim().length > 50) return false;
    return /^[a-zA-ZÀ-ÿ\s'-]+$/.test(value);
  },
  lastName: (value) => {
    if (!value || value.trim().length < 2) return false;
    if (value.trim().length > 50) return false;
    return /^[a-zA-ZÀ-ÿ\s'-]+$/.test(value);
  },
  email: (value) => {
    if (!value || value.trim().length === 0) return false;
    const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    return emailRegex.test(value.trim());
  },
  phone: (value) => {
    if (!value) return false;
    const cleaned = value.replace(/[\s.-]/g, "");
    // French phone format
    const phoneRegex = /^(?:(?:\+33|0033)[67]\d{8}|0[67]\d{8})$/;
    return phoneRegex.test(cleaned);
  },
  vehiclePlate: (value) => {
    if (!value) return false;
    const cleaned = value.toUpperCase().replace(/[\s-]/g, "");
    // French plate formats
    const newFormat = /^[A-Z]{2}\d{3}[A-Z]{2}$/;
    const oldFormat = /^\d{1,4}[A-Z]{2,3}\d{2}$/;
    return newFormat.test(cleaned) || oldFormat.test(cleaned);
  },
  vehicleLocationLat: (value) => {
    const lat = parseFloat(value);
    return !isNaN(lat) && lat >= -90 && lat <= 90;
  },
  vehicleLocationLng: (value) => {
    const lng = parseFloat(value);
    return !isNaN(lng) && lng >= -180 && lng <= 180;
  },
};

exports.createClient = functions.https.onRequest(async (req, res) => {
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
    // Extract data from request body
    const {
      firstName,
      lastName,
      email,
      phone,
      password,
      vehicleStatus,
      vehicleBrand,
      vehicleModel,
      vehiclePlate,
      vehicleLocationLat,
      vehicleLocationLng,
      sellPrice = null,
      offerPrice = null,
      isModeHivernage = false,
      isModeChargeComplete = false,
      isModeTestEtancheite = false,
      lockNonScheduledVisitors = false,
      referralPlate1 = null,
      referralPlate2 = null,
      referralPlate3 = null,
    } = req.body;

    // Validate required fields
    const requiredFields = [
      "firstName", "lastName", "email", "phone", "password",
      "vehicleStatus", "vehicleBrand", "vehicleModel", "vehiclePlate", "vehicleLocationLat", "vehicleLocationLng",
    ];

    const missingFields = requiredFields.filter((field) => !req.body[field]);
    if (missingFields.length > 0) {
      return res.status(400).json({
        error: "Champs obligatoires manquants",
        fields: missingFields,
        details: `Les champs suivants sont requis: ${missingFields.join(", ")}`,
      });
    }

    // Validate field formats
    const fieldsToValidate = {
      firstName: "Prénom invalide (2-50 caractères, lettres uniquement)",
      lastName: "Nom invalide (2-50 caractères, lettres uniquement)",
      email: "Email invalide",
      phone: "Numéro de téléphone français invalide",
      vehiclePlate: "Plaque d'immatriculation invalide",
      vehicleLocationLat: "Latitude invalide (doit être entre -90 et 90)",
      vehicleLocationLng: "Longitude invalide (doit être entre -180 et 180)",
    };

    const invalidFields = [];
    const errorDetails = [];

    for (const [field, errorMessage] of Object.entries(fieldsToValidate)) {
      if (!validators[field](req.body[field])) {
        invalidFields.push(field);
        errorDetails.push(`${field}: ${errorMessage}`);
      }
    }

    if (invalidFields.length > 0) {
      return res.status(400).json({
        error: `Les champs suivants sont invalides: ${invalidFields.join(", ")}`,
        fields: invalidFields,
        details: errorDetails.join("; "),
      });
    }

    // Check if user already exists with email
    try {
      // Check in Authentication
      const existingAuthUser = await admin.auth().getUserByEmail(email);
      if (existingAuthUser) {
        return res.status(409).json({
          error: "Un utilisateur existe déjà avec cet email",
          details: "Cet email est déjà enregistré dans le système",
        });
      }
    } catch (authError) {
      // User doesn't exist in Auth, continue checking Firestore
      if (authError.code !== "auth/user-not-found") {
        throw authError;
      }
    }

    // Check in Firestore
    const existingClientSnapshot = await admin.firestore()
        .collection("clients")
        .where("email", "==", email)
        .limit(1)
        .get();

    if (!existingClientSnapshot.empty) {
      return res.status(409).json({
        error: "Un utilisateur existe déjà avec cet email",
        details: "Cet email est déjà enregistré dans la base de données",
      });
    }

    // Step 1: Create Firebase Auth user
    let userRecord;
    try {
      userRecord = await admin.auth().createUser({
        email: email,
        password: password,
        displayName: `${firstName} ${lastName}`,
        emailVerified: false,
      });
      console.log("Successfully created new user:", userRecord.uid);
    } catch (error) {
      console.error("Error creating user:", error);
      return res.status(400).json({
        error: "Échec de la création de l'utilisateur",
        details: error.message,
      });
    }

    // Step 2: Create Firestore document
    const clientData = {
      uid: userRecord.uid,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      password: password,
      vehicleStatus: vehicleStatus,
      vehicleBrand: vehicleBrand,
      vehicleModel: vehicleModel,
      vehiclePlate: vehiclePlate,
      vehicleLocationLat: vehicleLocationLat || null,
      vehicleLocationLng: vehicleLocationLng || null,
      sellPrice: sellPrice,
      offerPrice: offerPrice,
      isModeHivernage: isModeHivernage,
      isModeChargeComplete: isModeChargeComplete,
      isModeTestEtancheite: isModeTestEtancheite,
      lockNonScheduledVisitors: lockNonScheduledVisitors,
      referralPlate1: referralPlate1,
      referralPlate2: referralPlate2,
      referralPlate3: referralPlate3,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    try {
      await admin.firestore()
          .collection("clients")
          .doc(userRecord.uid)
          .set(clientData);
      console.log("Client document created in Firestore");
    } catch (error) {
      console.error("Error creating Firestore document:", error);
      // If Firestore fails, delete the created auth user to maintain consistency
      await admin.auth().deleteUser(userRecord.uid);
      return res.status(500).json({
        error: "Échec de la création du document client",
        details: error.message,
      });
    }

    // Step 3: Send email notification
    const emailSubject = "Bienvenue chez DepotCamp - Votre compte a été créé";
    const emailBody = `
        <!DOCTYPE html>
        <html>
        <head>
          <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { background-color: #3F67BD; color: white; padding: 20px; text-align: center; }
            .content { padding: 20px; background-color: #f4f4f4; }
            .credentials { background-color: white; padding: 15px; margin: 20px 0; border-radius: 5px; }
            .footer { text-align: center; padding: 20px; color: #666; font-size: 12px; }
            .warning { color: #ff6b6b; font-weight: bold; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <h1>Bienvenue chez DepotCamp!</h1>
            </div>
            <div class="content">
              <p>Bonjour ${firstName} ${lastName},</p>
              <p>Votre compte DepotCamp a été créé avec succès. Vous pouvez maintenant vous connecter avec les identifiants suivants sur l'application mobile:</p>

              <div class="credentials">
                <p><strong>Email:</strong> ${email}</p>
                <p><strong>Mot de passe:</strong> ${password}</p>
              </div>

              <h3>Informations de votre véhicule:</h3>
              <ul>
                <li>Marque: ${vehicleBrand}</li>
                <li>Modèle: ${vehicleModel}</li>
                <li>Plaque: ${vehiclePlate}</li>
              </ul>

              <p>Si vous avez des questions, n'hésitez pas à nous contacter.</p>

              <p>Cordialement,<br>L'équipe DepotCamp</p>
            </div>
            <div class="footer">
              <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
            </div>
          </div>
        </body>
        </html>
      `;
    const emailResult = await sendEmail(email, emailSubject, emailBody);

    if (!emailResult.success) {
      console.error("Email sending failed:", emailResult.error);
      // Email failure shouldn't break the whole process, just log it
      // You might want to implement a retry mechanism or queue system here
    }

    // Return success response
    return res.status(201).json({
      success: "Client créé avec succès",
      data: {
        uid: userRecord.uid,
        email: email,
        firstName: firstName,
        lastName: lastName,
      },
    });
  } catch (error) {
    console.error("Unexpected error:", error);
    return res.status(500).json({
      error: "Erreur interne du serveur",
      details: error.message,
    });
  }
});
