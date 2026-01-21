/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {sendEmail} = require("./sendEmail");

exports.updateSellPrice = functions.https.onRequest(async (req, res) => {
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
    const {uid, newPrice} = req.body;

    // Validate required fields
    if (!uid || newPrice === undefined || newPrice === null) {
      return res.status(400).json({
        error: "UID et nouveau prix sont requis",
      });
    }

    // Validate price format
    const price = parseFloat(newPrice);
    if (isNaN(price) || price < 0) {
      return res.status(400).json({
        error: "Prix invalide",
        details: "Le prix doit être un nombre positif",
      });
    }

    // Get client document
    const clientRef = admin.firestore().collection("clients").doc(uid);
    const clientDoc = await clientRef.get();

    if (!clientDoc.exists) {
      return res.status(404).json({
        error: "Client introuvable",
        details: `Aucun client trouvé avec l'UID: ${uid}`,
      });
    }

    const clientData = clientDoc.data();
    const currentSellPrice = parseFloat(clientData.sellPrice || 0);

    // Validate price change
    if (price > currentSellPrice) {
      return res.status(400).json({
        error: "Vous ne pouvez que diminuer le prix, pas l'augmenter",
      });
    }

    // If prices are equal, return success without updating
    if (price === currentSellPrice) {
      return res.status(200).json({
        success: "Prix de vente inchangé",
        sellPrice: price,
      });
    }

    // Update sell price (price is less than current)
    await clientRef.update({
      sellPrice: price,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(
        `Sell price updated from ${currentSellPrice} to ${price} for client: ${uid}`,
    );

    // Send email notification
    const clientName = `${clientData.firstName} ${clientData.lastName}`;
    const vehicleInfo = `${clientData.vehicleBrand} ${clientData.vehicleModel}`;
    const vehiclePlate = clientData.vehiclePlate;

    const emailSubject = `Baisse de prix📉 demandée par ${clientName} du vendeur + ${vehiclePlate} immatriculation`;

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
          .alert-box { background-color: #fff3cd; border-left: 4px solid #ffc107; padding: 15px; margin: 20px 0; border-radius: 5px; }
          .vehicle-info { background-color: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0; }
          .vehicle-info h3 { color: #495057; margin-top: 0; font-size: 16px; }
          .info-row { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid #dee2e6; }
          .info-row:last-child { border-bottom: none; }
          .label { font-weight: 600; color: #6c757d; }
          .value { color: #212529; }
          .price-change { background-color: #e7f5ff; border: 2px solid #339af0; padding: 20px; border-radius: 8px; margin: 20px 0; text-align: center; }
          .old-price { color: #868e96; text-decoration: line-through; font-size: 18px; }
          .new-price { color: #fa5252; font-size: 28px; font-weight: bold; margin: 10px 0; }
          .footer { background-color: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; font-size: 14px; }
          .timestamp { color: #868e96; font-size: 12px; margin-top: 20px; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>📉 Notification de Baisse de Prix</h1>
          </div>
          
          <div class="content">
            <div class="alert-box">
              <strong>⚠️ Attention</strong><br>
              Une demande de baisse de prix net vendeur a été effectuée sur le véhicule appartenant à <strong>${clientName}</strong>.
            </div>
            
            <div class="vehicle-info">
              <h3>📋 Informations du Véhicule</h3>
              <div class="info-row">
                <span class="label">Propriétaire:</span>
                <span class="value">${clientName}</span>
              </div>
              <div class="info-row">
                <span class="label">Véhicule:</span>
                <span class="value">${vehicleInfo}</span>
              </div>
              <div class="info-row">
                <span class="label">Immatriculation:</span>
                <span class="value">${vehiclePlate}</span>
              </div>
            </div>
            
            <div class="price-change">
              <div class="old-price">Ancien prix: ${currentSellPrice.toLocaleString(
      "fr-FR",
  )}€</div>
              <div class="new-price">Nouveau prix net vendeur: ${price.toLocaleString(
      "fr-FR",
  )}€</div>
              <div style="color: #fa5252; font-weight: 600; margin-top: 10px;">
                Baisse de ${(currentSellPrice - price).toLocaleString(
      "fr-FR",
  )}€ (-${((1 - price / currentSellPrice) * 100).toFixed(1)}%)
              </div>
            </div>
            
            <p style="margin-top: 20px;">
              Cette modification a été effectuée via l'application DepotCamp et est effective immédiatement.
            </p>
            
            <div class="timestamp">
              Date de modification: ${new Date().toLocaleString("fr-FR", {
    dateStyle: "full",
    timeStyle: "short",
    timeZone: "Europe/Paris",
  })}
            </div>
          </div>
          
          <div class="footer">
            <p>Cet email a été envoyé automatiquement depuis DepotCamp.</p>
            <p style="margin: 5px 0;">© 2025 DepotCamp - Tous droits réservés</p>
          </div>
        </div>
      </body>
      </html>
    `;

    // Send email to multiple recipients
    const recipients = ["ayoub.khatab@gmail.com", "sohaib.el.khatab@gmail.com", "info@depotcamp.fr", "application@depotcamp.fr"];
    const emailResult = await sendEmail(recipients, emailSubject, emailBody);

    if (!emailResult.success) {
      console.error("Failed to send price update email:", emailResult.error);
      // Continue even if email fails - don't break the main process
    }

    return res.status(200).json({
      success: "Prix de vente mis à jour avec succès",
      sellPrice: price,
      previousPrice: currentSellPrice,
    });
  } catch (error) {
    console.error("Error updating sell price:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour du prix de vente",
      details: error.message,
    });
  }
});
