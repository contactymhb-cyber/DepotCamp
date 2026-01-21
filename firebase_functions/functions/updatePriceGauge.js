/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * Cloud Function to update price gauge configuration
 * Only accessible by admins
 */
exports.updatePriceGauge = functions.https.onRequest(async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {adminUid, boostPercentage, levels, minPrice, maxPrice} = req.body;

    // Validate admin UID is provided
    if (!adminUid) {
      return res.status(400).json({error: "UID administrateur requis"});
    }

    // Verify admin status
    const adminDoc = await admin.firestore()
        .collection("admins")
        .doc(adminUid)
        .get();

    if (!adminDoc.exists) {
      return res.status(403).json({
        error: "Accès refusé",
        details: "Utilisateur n'est pas administrateur",
      });
    }

    const adminData = adminDoc.data();
    const adminEmail = adminData.email;

    // At least one field must be provided
    if (boostPercentage === undefined && !levels && minPrice === undefined && maxPrice === undefined) {
      return res.status(400).json({
        error: "Au moins un champ doit être fourni",
        details: "boostPercentage, levels, minPrice ou maxPrice requis",
      });
    }

    // Get current gauge configuration
    const gaugeRef = admin.firestore().collection("config").doc("priceGauge");
    const gaugeDoc = await gaugeRef.get();

    const currentConfig = gaugeDoc.exists ? gaugeDoc.data() : {};
    const updateData = {};
    const changes = {};
    const updatedFields = [];

    // Update boost percentage if provided
    if (boostPercentage !== undefined) {
      // Validate boost percentage
      if (typeof boostPercentage !== "number" || boostPercentage < 1 || boostPercentage > 50) {
        return res.status(400).json({
          error: "Pourcentage de boost invalide",
          details: "Doit être un nombre entre 1 et 50",
        });
      }

      updateData.boostPercentage = boostPercentage;
      updatedFields.push("boostPercentage");

      if (currentConfig.boostPercentage) {
        changes.boostPercentage = {
          from: currentConfig.boostPercentage,
          to: boostPercentage,
        };
      }
    }

    // Update minPrice if provided (gauge scale minimum)
    if (minPrice !== undefined) {
      // Validate minPrice
      if (typeof minPrice !== "number" || minPrice < 0) {
        return res.status(400).json({
          error: "Prix minimum invalide",
          details: "minPrice doit être un nombre >= 0",
        });
      }

      updateData.minPrice = minPrice;
      updatedFields.push("minPrice");

      if (currentConfig.minPrice !== undefined) {
        changes.minPrice = {
          from: currentConfig.minPrice,
          to: minPrice,
        };
      }
    }

    // Update maxPrice if provided (gauge scale maximum)
    if (maxPrice !== undefined) {
      // Validate maxPrice
      if (typeof maxPrice !== "number" || maxPrice <= 0) {
        return res.status(400).json({
          error: "Prix maximum invalide",
          details: "maxPrice doit être un nombre > 0",
        });
      }

      // Validate maxPrice > minPrice (use provided or existing minPrice)
      const effectiveMinPrice = minPrice !== undefined ? minPrice : (currentConfig.minPrice || 0);
      if (maxPrice <= effectiveMinPrice) {
        return res.status(400).json({
          error: "Prix maximum invalide",
          details: "maxPrice doit être supérieur à minPrice",
        });
      }

      updateData.maxPrice = maxPrice;
      updatedFields.push("maxPrice");

      if (currentConfig.maxPrice !== undefined) {
        changes.maxPrice = {
          from: currentConfig.maxPrice,
          to: maxPrice,
        };
      }
    }

    // Update levels if provided
    if (levels) {
      // Validate levels array
      if (!Array.isArray(levels) || levels.length !== 6) {
        return res.status(400).json({
          error: "Niveaux invalides",
          details: "Doit être un tableau de 6 niveaux",
        });
      }

      // Validate each level
      const requiredNames = ["lowest", "low", "medium", "average", "good", "excellent"];
      for (let i = 0; i < levels.length; i++) {
        const level = levels[i];

        if (!level.name || !requiredNames.includes(level.name)) {
          return res.status(400).json({
            error: `Niveau ${i + 1} invalide`,
            details: "Nom de niveau invalide",
          });
        }

        if (level.order !== i + 1) {
          return res.status(400).json({
            error: `Niveau ${i + 1} invalide`,
            details: "L'ordre doit être séquentiel de 1 à 6",
          });
        }

        if (typeof level.minPrice !== "number" || level.minPrice < 0) {
          return res.status(400).json({
            error: `Niveau ${level.name} invalide`,
            details: "minPrice doit être >= 0",
          });
        }

        if (typeof level.maxPrice !== "number" || level.maxPrice <= level.minPrice) {
          return res.status(400).json({
            error: `Niveau ${level.name} invalide`,
            details: "maxPrice doit être > minPrice",
          });
        }

        if (!level.message || level.message.length > 500) {
          return res.status(400).json({
            error: `Niveau ${level.name} invalide`,
            details: "Message requis (max 500 caractères)",
          });
        }

        if (!level.colorCode || !/^#[0-9A-F]{6}$/i.test(level.colorCode)) {
          return res.status(400).json({
            error: `Niveau ${level.name} invalide`,
            details: "colorCode doit être un code hexadécimal valide (#RRGGBB)",
          });
        }

        // Note: Overlap validation removed as price levels are now only used
        // for displaying messages and coloring zones (decorative purposes).
        // The needle position is determined by gauge's minPrice/maxPrice.
      }

      // Delete all existing levels first
      const existingLevels = await gaugeRef.collection("levels").get();
      const deleteBatch = admin.firestore().batch();
      existingLevels.docs.forEach((doc) => {
        deleteBatch.delete(doc.ref);
      });
      await deleteBatch.commit();

      // Create new levels with auto-generated IDs
      const batch = admin.firestore().batch();
      for (const level of levels) {
        const levelRef = gaugeRef.collection("levels").doc(); // Auto-generated ID
        batch.set(levelRef, {
          name: level.name,
          order: level.order,
          minPrice: level.minPrice,
          maxPrice: level.maxPrice,
          message: level.message,
          colorCode: level.colorCode,
        });
      }
      await batch.commit();

      updatedFields.push("levels");

      // Track level changes for history
      changes.levels = {
        updated: true,
      };
    }

    // Add metadata
    updateData.updatedAt = admin.firestore.FieldValue.serverTimestamp();
    updateData.updatedBy = adminEmail;

    // Update main document
    if (gaugeDoc.exists) {
      await gaugeRef.update(updateData);
    } else {
      // Create new document
      await gaugeRef.set({
        ...updateData,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    // Create history entry in subcollection
    const historyEntry = {
      adminEmail: adminEmail,
      adminUid: adminUid,
      updatedFields: updatedFields,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    };

    // Add changes as separate fields to avoid array issues
    if (Object.keys(changes).length > 0) {
      historyEntry.changesDescription = JSON.stringify(changes);
    }

    await gaugeRef.collection("history").add(historyEntry);

    console.log(`✅ Price gauge updated by ${adminEmail}. Fields: ${updatedFields.join(", ")}`);

    return res.status(200).json({
      success: "Configuration mise à jour avec succès",
      updatedFields: updatedFields,
    });
  } catch (error) {
    console.error("Error updating price gauge:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour",
      details: error.message,
    });
  }
});

