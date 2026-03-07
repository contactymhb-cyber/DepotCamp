/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

// Validation functions (same as in createClient)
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
};

exports.updateClient = functions.https.onRequest(async (req, res) => {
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
      email,
      firstName,
      lastName,
      phone,
      password,
      vehicleStatus,
      vehicleBrand,
      vehicleModel,
      vehiclePlate,
      sellPrice,
      offerPrice,
      isModeHivernage,
      isModeChargeComplete,
      isModeTestEtancheite,
      lockNonScheduledVisitors,
      referralPlate1,
      referralPlate2,
      referralPlate3,
      marketPrice,
    } = req.body;

    // Email is required to identify the client
    if (!email) {
      return res.status(400).json({
        error: "Email obligatoire manquant",
        details: "L'email est requis pour identifier le client à mettre à jour",
      });
    }

    // Define updatable fields
    const updatableFields = [
      "firstName", "lastName", "phone", "password",
      "vehicleStatus", "vehicleBrand", "vehicleModel", "vehiclePlate",
      "sellPrice", "offerPrice", "marketPrice",
      "isModeHivernage", "isModeChargeComplete", "isModeTestEtancheite",
      "lockNonScheduledVisitors",
      "referralPlate1", "referralPlate2", "referralPlate3",
    ];

    // Check if at least one updatable field is provided
    const providedFields = updatableFields.filter((field) => req.body[field] !== undefined);
    if (providedFields.length === 0) {
      return res.status(400).json({
        error: "Aucun champ à mettre à jour",
        details: "Au moins un champ modifiable doit être fourni",
        updatableFields: updatableFields,
      });
    }

    // Validate field formats if provided
    const fieldsToValidate = {
      firstName: "Prénom invalide (2-50 caractères, lettres uniquement)",
      lastName: "Nom invalide (2-50 caractères, lettres uniquement)",
      phone: "Numéro de téléphone français invalide",
      vehiclePlate: "Plaque d'immatriculation invalide",
    };

    const invalidFields = [];
    const errorDetails = [];

    for (const [field, errorMessage] of Object.entries(fieldsToValidate)) {
      if (req.body[field] !== undefined && !validators[field](req.body[field])) {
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

    // Check if client exists
    let userRecord;
    try {
      userRecord = await admin.auth().getUserByEmail(email);
    } catch (authError) {
      if (authError.code === "auth/user-not-found") {
        return res.status(404).json({
          error: "Client non trouvé",
          details: "Aucun client trouvé avec cet email",
        });
      }
      throw authError;
    }

    // Check in Firestore
    const clientDoc = await admin.firestore()
        .collection("clients")
        .doc(userRecord.uid)
        .get();

    if (!clientDoc.exists) {
      return res.status(404).json({
        error: "Client non trouvé dans la base de données",
        details: "Le client existe dans l'authentification mais pas dans la base de données",
      });
    }

    // Prepare updates for Firebase Auth
    const authUpdates = {};
    let authUpdateNeeded = false;

    if (firstName !== undefined || lastName !== undefined) {
      const newFirstName = firstName || clientDoc.data().firstName;
      const newLastName = lastName || clientDoc.data().lastName;
      authUpdates.displayName = `${newFirstName} ${newLastName}`;
      authUpdateNeeded = true;
    }

    if (phone !== undefined) {
      authUpdates.phoneNumber = phone.startsWith("+33") ? phone : `+33${phone.replace(/^0/, "")}`;
      authUpdateNeeded = true;
    }

    if (password !== undefined) {
      authUpdates.password = password;
      authUpdateNeeded = true;
    }

    // Update Firebase Auth if needed
    if (authUpdateNeeded) {
      try {
        await admin.auth().updateUser(userRecord.uid, authUpdates);
        console.log("Successfully updated user in Firebase Auth:", userRecord.uid);
      } catch (error) {
        console.error("Error updating user in Firebase Auth:", error);
        return res.status(400).json({
          error: "Échec de la mise à jour de l'utilisateur",
          details: error.message,
        });
      }
    }

    // Prepare Firestore updates
    const firestoreUpdates = {
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    // Explicitly add each updatable field if provided
    if (firstName !== undefined) firestoreUpdates.firstName = firstName;
    if (lastName !== undefined) firestoreUpdates.lastName = lastName;
    if (phone !== undefined) firestoreUpdates.phone = phone;
    if (password !== undefined) firestoreUpdates.password = password;
    if (vehicleStatus !== undefined) firestoreUpdates.vehicleStatus = vehicleStatus;
    if (vehicleBrand !== undefined) firestoreUpdates.vehicleBrand = vehicleBrand;
    if (vehicleModel !== undefined) firestoreUpdates.vehicleModel = vehicleModel;
    if (vehiclePlate !== undefined) firestoreUpdates.vehiclePlate = vehiclePlate;
    if (sellPrice !== undefined) firestoreUpdates.sellPrice = sellPrice;
    if (offerPrice !== undefined) firestoreUpdates.offerPrice = offerPrice;
    if (isModeHivernage !== undefined) firestoreUpdates.isModeHivernage = isModeHivernage;
    if (isModeChargeComplete !== undefined) firestoreUpdates.isModeChargeComplete = isModeChargeComplete;
    if (isModeTestEtancheite !== undefined) firestoreUpdates.isModeTestEtancheite = isModeTestEtancheite;
    if (lockNonScheduledVisitors !== undefined) firestoreUpdates.lockNonScheduledVisitors = lockNonScheduledVisitors;
    if (referralPlate1 !== undefined) firestoreUpdates.referralPlate1 = referralPlate1;
    if (referralPlate3 !== undefined) firestoreUpdates.referralPlate3 = referralPlate3;
    if (marketPrice !== undefined) firestoreUpdates.marketPrice = marketPrice;

    // Update Firestore document
    try {
      await admin.firestore()
          .collection("clients")
          .doc(userRecord.uid)
          .update(firestoreUpdates);
      console.log("Client document updated in Firestore");
    } catch (error) {
      console.error("Error updating Firestore document:", error);

      // If Firestore fails and we updated Auth, we should log this inconsistency
      // In production, you might want to implement a rollback mechanism
      return res.status(500).json({
        error: "Échec de la mise à jour du document client",
        details: error.message,
        warning: authUpdateNeeded ? "Les informations d'authentification ont été mises à jour mais pas la base de données" : undefined,
      });
    }

    // Return success response
    return res.status(200).json({
      success: "Client mis à jour avec succès",
      data: {
        uid: userRecord.uid,
        email: email,
        updatedFields: providedFields,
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
