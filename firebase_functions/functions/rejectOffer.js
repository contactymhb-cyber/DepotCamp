/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {sendEmail} = require("./sendEmail");

exports.rejectOffer = functions.https.onRequest(async (req, res) => {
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
    const {clientUid, offerId} = req.body;

    if (!clientUid || !offerId) {
      return res.status(400).json({error: "clientUid et offerId requis"});
    }

    const offerRef = admin.firestore().collection("clientsOffers").doc(offerId);
    const offerDoc = await offerRef.get();

    if (!offerDoc.exists) {
      return res.status(404).json({error: "Offre non trouvée"});
    }

    const offer = offerDoc.data();
    if (offer.clientUid !== clientUid) {
      return res.status(403).json({error: "Offre ne correspond pas au client"});
    }

    if (offer.status !== "active") {
      return res.status(400).json({error: "Seules les offres actives peuvent être rejetées"});
    }

    const actionTakenAt = admin.firestore.FieldValue.serverTimestamp();

    await offerRef.update({
      status: "rejected",
      actionTakenAt,
    });

    const historyId = admin.firestore().collection("clientsOffersHistory").doc().id;
    await admin.firestore().collection("clientsOffersHistory").doc(historyId).set({
      historyId,
      clientUid: offer.clientUid,
      offerId: offer.offerId,
      price: offer.price,
      notificationTitle: offer.notificationTitle,
      notificationBody: offer.notificationBody,
      status: "rejected",
      actionTakenAt,
      activatedAt: offer.activatedAt,
      expiresAt: offer.expiresAt,
    });

    // Get client data for email
    const clientRef = admin.firestore().collection("clients").doc(clientUid);
    const clientDoc = await clientRef.get();
    const clientData = clientDoc.data();
    const clientName = `${clientData.firstName || ""} ${clientData.lastName || ""}`.trim();
    const vehiclePlate = clientData.vehiclePlate || "N/A";
    const vehicleBrand = clientData.vehicleBrand || "N/A";
    const vehicleModel = clientData.vehicleModel || "N/A";

    // Send email notification
    const emailSubject = `❌ Offre rejetée par ${clientName} - ${vehiclePlate}`;

    const emailBody = `
      <!DOCTYPE html>
      <html>
      <head>
        <style>
          body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; background-color: #f5f5f5; }
          .container { max-width: 600px; margin: 20px auto; background-color: white; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
          .header { background: linear-gradient(135deg, #dc3545 0%, #c82333 100%); color: white; padding: 30px; text-align: center; }
          .header h1 { margin: 0; font-size: 24px; font-weight: 600; }
          .header .icon { font-size: 40px; margin-bottom: 10px; }
          .content { padding: 30px; }
          .alert-box { background-color: #f8d7da; border-left: 4px solid #dc3545; padding: 15px; margin: 20px 0; border-radius: 5px; }
          .alert-box strong { color: #721c24; }
          .vehicle-card { background-color: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0; border: 1px solid #dee2e6; }
          .vehicle-card h3 { color: #495057; margin-top: 0; font-size: 18px; border-bottom: 2px solid #dee2e6; padding-bottom: 10px; }
          .info-row { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px solid #e9ecef; }
          .info-row:last-child { border-bottom: none; }
          .label { font-weight: 600; color: #6c757d; }
          .value { color: #212529; font-weight: 500; }
          .price-box { background: linear-gradient(135deg, #6c757d 0%, #495057 100%); color: white; padding: 25px; border-radius: 10px; margin: 25px 0; text-align: center; box-shadow: 0 4px 15px rgba(108, 117, 125, 0.4); }
          .price-label { font-size: 14px; text-transform: uppercase; letter-spacing: 1px; opacity: 0.9; }
          .price-amount { font-size: 36px; font-weight: bold; margin: 10px 0; }
          .euro-sign { font-size: 28px; }
          .action-required { background-color: #fff3cd; border: 2px solid #ffc107; padding: 20px; border-radius: 8px; margin: 20px 0; text-align: center; }
          .action-required .title { color: #856404; font-weight: bold; font-size: 16px; margin-bottom: 8px; }
          .action-required .description { color: #856404; font-size: 14px; }
          .footer { background-color: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; font-size: 14px; }
          .timestamp { color: #868e96; font-size: 12px; margin-top: 20px; padding-top: 20px; border-top: 1px solid #dee2e6; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <div class="icon">🚫</div>
            <h1>Offre Rejetée par le Client</h1>
          </div>
          
          <div class="content">
            <div class="alert-box">
              <strong>❌ Offre Refusée</strong><br>
              Le client <strong>${clientName}</strong> a décliné votre offre de rachat.
            </div>
            
            <div class="vehicle-card">
              <h3>🚗 Détails du Véhicule</h3>
              <div class="info-row">
                <span class="label">Propriétaire:</span>
                <span class="value">${clientName}</span>
              </div>
              <div class="info-row">
                <span class="label">Email:</span>
                <span class="value">${clientData.email || "N/A"}</span>
              </div>
              <div class="info-row">
                <span class="label">Téléphone:</span>
                <span class="value">${clientData.phoneNumber || "N/A"}</span>
              </div>
              <div class="info-row">
                <span class="label">Marque:</span>
                <span class="value">${vehicleBrand}</span>
              </div>
              <div class="info-row">
                <span class="label">Modèle:</span>
                <span class="value">${vehicleModel}</span>
              </div>
              <div class="info-row">
                <span class="label">Immatriculation:</span>
                <span class="value">${vehiclePlate}</span>
              </div>
              <div class="info-row">
                <span class="label">Statut:</span>
                <span class="value" style="color: #dc3545; font-weight: bold;">OFFRE REJETÉE</span>
              </div>
            </div>
            
            <div class="price-box">
              <div class="price-label">Prix de l'Offre Rejetée</div>
              <div class="price-amount">
                ${offer.price.toLocaleString("fr-FR")}<span class="euro-sign">€</span>
              </div>
            </div>
            
            <div class="action-required">
              <div class="title">💡 Information</div>
              <div class="description">
                Le client a décliné l'offre. Vous pouvez envisager de créer une nouvelle offre avec des conditions différentes si nécessaire.
              </div>
            </div>
            
            <div class="timestamp">
              <strong>Date de rejet:</strong> ${new Date().toLocaleString("fr-FR", {
    dateStyle: "full",
    timeStyle: "short",
    timeZone: "Europe/Paris",
  })}<br>
              <strong>ID de l'offre:</strong> ${offer.offerId}
            </div>
          </div>
          
          <div class="footer">
            <p>Cet email a été envoyé automatiquement depuis DepotCamp.</p>
            <p style="margin: 5px 0;">© 2024 DepotCamp - Tous droits réservés</p>
          </div>
        </div>
      </body>
      </html>
    `;

    // Send email to multiple recipients
    const recipients = ["ayoub.khatab@gmail.com", "info@depotcamp.fr", "application@depotcamp.fr"];
    const emailResult = await sendEmail(recipients, emailSubject, emailBody);

    if (!emailResult.success) {
      console.error("Failed to send offer rejection notification:", emailResult.error);
      // Continue even if email fails
    } else {
      console.log(`Offer rejection email sent successfully for offer ${offer.offerId}`);
    }

    return res.status(200).json({success: "Offre rejetée avec succès"});
  } catch (error) {
    console.error("Error:", error);
    return res.status(500).json({error: "Erreur serveur", details: error.message});
  }
});
