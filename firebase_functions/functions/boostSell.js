/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {sendEmail} = require("./sendEmail");

/**
 * Cloud Function to boost (reduce) a client's sell price
 * by a configurable percentage and round to nearest 100
 */
exports.boostSell = functions.https.onRequest(async (req, res) => {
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
    const {uid} = req.body;

    if (!uid) {
      return res.status(400).json({error: "UID requis"});
    }

    // Get price gauge configuration from main document
    const gaugeDoc = await admin.firestore()
        .collection("config")
        .doc("priceGauge")
        .get();

    if (!gaugeDoc.exists) {
      return res.status(500).json({
        error: "Configuration de la jauge de prix introuvable",
      });
    }

    const gaugeData = gaugeDoc.data();
    const boostPercentage = gaugeData.boostPercentage || 10;

    // Get levels from subcollection
    const levelsSnapshot = await admin.firestore()
        .collection("config")
        .doc("priceGauge")
        .collection("levels")
        .orderBy("order")
        .get();

    if (levelsSnapshot.empty) {
      return res.status(500).json({
        error: "Aucun niveau de prix configuré",
      });
    }

    // Get lowest price level minimum (first level after ordering by order)
    const lowestLevelDoc = levelsSnapshot.docs[0];
    const minimumPrice = lowestLevelDoc.data().minPrice || 0;

    // Get client document
    const clientRef = admin.firestore().collection("clients").doc(uid);
    const clientDoc = await clientRef.get();

    if (!clientDoc.exists) {
      return res.status(404).json({error: "Client introuvable"});
    }

    const clientData = clientDoc.data();
    const currentSellPrice = parseFloat(clientData.sellPrice || 0);

    if (currentSellPrice <= 0) {
      return res.status(400).json({error: "Prix de vente invalide"});
    }

    // Calculate boosted price
    const reductionAmount = currentSellPrice * (boostPercentage / 100);
    const reducedPrice = currentSellPrice - reductionAmount;
    const roundedPrice = Math.round(reducedPrice / 100) * 100;

    // Check if boosted price is below minimum
    if (roundedPrice < minimumPrice) {
      return res.status(400).json({
        error: "Prix trop bas",
        details: `Le prix après boost (${roundedPrice}€) serait inférieur au minimum autorisé (${minimumPrice}€). Boost impossible.`,
        minimumPrice: minimumPrice,
        currentPrice: currentSellPrice,
        attemptedPrice: roundedPrice,
      });
    }

    if (roundedPrice === currentSellPrice) {
      return res.status(400).json({
        error: "Aucun changement de prix",
        details: "Le prix après boost est identique au prix actuel",
      });
    }

    // Update sell price
    await clientRef.update({
      sellPrice: roundedPrice,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Create audit log
    await clientRef.collection("priceHistory").add({
      action: "boost_sell_price",
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
      clientUid: uid,
      previousPrice: currentSellPrice,
      newPrice: roundedPrice,
      boostPercentage: boostPercentage,
      reduction: currentSellPrice - roundedPrice,
    });

    console.log(`✅ Price boosted from ${currentSellPrice}€ to ${roundedPrice}€ for ${uid}`);

    // Send email notification
    const clientName = `${clientData.firstName} ${clientData.lastName}`;
    const vehicleInfo = `${clientData.vehicleBrand} ${clientData.vehicleModel}`;
    const vehiclePlate = clientData.vehiclePlate;

    const emailSubject = `⚡ BOOST Prix - ${clientName} - ${vehiclePlate}`;
    const emailBody = `
      <!DOCTYPE html>
      <html>
      <head>
        <style>
          body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
          .container { max-width: 600px; margin: 20px auto; background: white; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
          .header { background: linear-gradient(135deg, #ffd700 0%, #ffa500 100%); color: white; padding: 30px; text-align: center; }
          .header h1 { margin: 0; font-size: 24px; }
          .content { padding: 30px; }
          .price-box { background: #fff3cd; padding: 20px; border-radius: 8px; margin: 20px 0; text-align: center; }
          .old-price { text-decoration: line-through; color: #868e96; font-size: 18px; }
          .new-price { color: #fa5252; font-size: 32px; font-weight: bold; margin: 10px 0; }
          .info-row { padding: 10px 0; border-bottom: 1px solid #dee2e6; }
          .footer { background: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; font-size: 14px; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>⚡ BOOST de Prix Activé</h1>
          </div>
          <div class="content">
            <p><strong>${clientName}</strong> a activé le BOOST sur son véhicule.</p>
            <div class="info-row"><strong>Véhicule:</strong> ${vehicleInfo}</div>
            <div class="info-row"><strong>Immatriculation:</strong> ${vehiclePlate}</div>
            <div class="price-box">
              <div class="old-price">${currentSellPrice.toLocaleString("fr-FR")}€</div>
              <div style="font-size: 24px;">⬇️</div>
              <div class="new-price">${roundedPrice.toLocaleString("fr-FR")}€</div>
              <div style="margin-top: 10px;">Réduction: ${(currentSellPrice - roundedPrice).toLocaleString("fr-FR")}€ (-${((1 - roundedPrice / currentSellPrice) * 100).toFixed(1)}%)</div>
            </div>
            <p>Date: ${new Date().toLocaleString("fr-FR")}</p>
          </div>
          <div class="footer">
            <p>© 2025 DepotCamp - Tous droits réservés</p>
          </div>
        </div>
      </body>
      </html>
    `;

    const recipients = ["ayoub.khatab@gmail.com", "sohaib.el.khatab@gmail.com", "info@depotcamp.fr", "application@depotcamp.fr"];
    await sendEmail(recipients, emailSubject, emailBody);

    return res.status(200).json({
      success: "Prix boosté avec succès",
      previousPrice: currentSellPrice,
      newPrice: roundedPrice,
      reduction: currentSellPrice - roundedPrice,
      reductionPercentage: ((currentSellPrice - roundedPrice) / currentSellPrice * 100).toFixed(2),
      boostPercentage: boostPercentage,
    });
  } catch (error) {
    console.error("Error boosting sell price:", error);
    return res.status(500).json({
      error: "Erreur lors du boost du prix",
      details: error.message,
    });
  }
});

