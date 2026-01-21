/* eslint-disable require-jsdoc */
/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {sendEmail} = require("./sendEmail");

exports.setMode = functions.https.onRequest(async (req, res) => {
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
    const {uid, isModeHivernage, isModeChargeComplete, isModeTestEtancheite, lockNonScheduledVisitors} = req.body;

    // Validate required fields
    if (!uid) {
      return res.status(400).json({
        error: "L'UID est requis",
      });
    }

    // Check at least one mode is provided
    if (isModeHivernage === undefined &&
        isModeChargeComplete === undefined &&
        isModeTestEtancheite === undefined &&
        lockNonScheduledVisitors === undefined) {
      return res.status(400).json({
        error: "Au moins un mode doit être spécifié",
      });
    }

    // Get client reference
    const clientRef = admin.firestore().collection("clients").doc(uid);
    const clientDoc = await clientRef.get();

    if (!clientDoc.exists) {
      return res.status(404).json({
        error: "Client non trouvé",
      });
    }

    const clientData = clientDoc.data();
    const updateData = {};
    const emailsToSend = [];

    // Check hivernage mode
    if (isModeHivernage !== undefined) {
      if (clientData.isModeHivernage === true) {
        return res.status(400).json({
          error: "Le mode hivernage ne peut pas être modifié une fois activé",
        });
      }
      if (isModeHivernage === true) {
        updateData.isModeHivernage = true;
        updateData.modeHivernageSetAt = admin.firestore.FieldValue.serverTimestamp();
        emailsToSend.push("hivernage");
      }
    }

    // Check chargeComplete mode
    if (isModeChargeComplete !== undefined) {
      const lastSetTime = clientData.modeChargeCompleteSetAt;
      if (lastSetTime && clientData.isModeChargeComplete === true) {
        const timeDiff = Date.now() - lastSetTime.toDate().getTime();
        const hoursDiff = timeDiff / (1000 * 60 * 60);

        if (hoursDiff < 120) {
          return res.status(400).json({
            error: `Le mode charge complète ne peut pas être modifié pendant 120 heures après activation. Temps restant: ${Math.ceil(120 - hoursDiff)} heures`,
          });
        }
      }

      updateData.isModeChargeComplete = isModeChargeComplete;
      if (isModeChargeComplete === true) {
        updateData.modeChargeCompleteSetAt = admin.firestore.FieldValue.serverTimestamp();
        emailsToSend.push("chargeComplete");
      }
    }

    // Check testEtancheite mode
    if (isModeTestEtancheite !== undefined) {
      const lastSetTime = clientData.modeTestEtancheiteSetAt;
      if (lastSetTime && clientData.isModeTestEtancheite === true) {
        const timeDiff = Date.now() - lastSetTime.toDate().getTime();
        const hoursDiff = timeDiff / (1000 * 60 * 60);

        if (hoursDiff < 48) {
          return res.status(400).json({
            error: `Le mode test étanchéité ne peut pas être modifié pendant 48 heures après activation. Temps restant: ${Math.ceil(48 - hoursDiff)} heures`,
          });
        }
      }

      updateData.isModeTestEtancheite = isModeTestEtancheite;
      if (isModeTestEtancheite === true) {
        updateData.modeTestEtancheiteSetAt = admin.firestore.FieldValue.serverTimestamp();
        emailsToSend.push("testEtancheite");
      }
    }

    // Check lockNonScheduledVisitors mode
    if (lockNonScheduledVisitors !== undefined) {
      updateData.lockNonScheduledVisitors = lockNonScheduledVisitors;
      // Send email notification for both enabling and disabling
      emailsToSend.push(lockNonScheduledVisitors ? "lockVisitorsOn" : "lockVisitorsOff");
    }

    // Update Firestore
    updateData.updatedAt = admin.firestore.FieldValue.serverTimestamp();
    await clientRef.update(updateData);

    // Send emails
    const clientName = `${clientData.firstName} ${clientData.lastName}`;
    const vehiclePlate = clientData.vehiclePlate;

    for (const mode of emailsToSend) {
      let emailSubject = "";
      let emailBody = "";

      switch (mode) {
        case "hivernage":
          emailSubject = `Hivernage❄️ demandé par ${clientName} + ${vehiclePlate} immatriculation`;
          emailBody = generateEmailTemplate(
              "Demande de Mode d'Hivernage",
              "❄️",
              "Une demande de mode d'hivernage a été effectuée sur le véhicule",
              "permanent (ne se redécochera plus)",
              "#00c6fb 0%, #005bea 100%",
              clientData,
              "HIVERNAGE",
              true,
          );
          break;
        case "chargeComplete":
          emailSubject = `Mode charge Complete ⚡️ demandé par ${clientName} + ${vehiclePlate} immatriculation`;
          emailBody = generateEmailTemplate(
              "Demande de Mode Charge Complete",
              "⚡",
              "Une demande de mode de charge complete a été effectuée sur le véhicule",
              "120 heures",
              "#f093fb 0%, #f5576c 100%",
              clientData,
              "CHARGE COMPLÈTE",
              false,
              120,
          );
          break;
        case "testEtancheite":
          emailSubject = `Test étanchéité 💦 demandé (${vehiclePlate} + ${clientName})`;
          emailBody = generateEmailTemplate(
              "Demande de mode de Test d'Étanchéité",
              "💦",
              "Une demande de mode de test d'étanchéité a été effectuée sur le véhicule",
              "48 heures",
              "#4facfe 0%, #00f2fe 100%",
              clientData,
              "TEST ÉTANCHÉITÉ",
              false,
              48,
          );
          break;
        case "lockVisitorsOn":
          emailSubject = `🔒 Verrouillage visiteurs activé - ${clientName} (${vehiclePlate})`;
          emailBody = generateLockVisitorsEmailTemplate(
              "Verrouillage des Visiteurs Non-Programmés Activé",
              "🔒",
              "Le verrouillage des visiteurs non-programmés a été activé sur le véhicule",
              true,
              "#fa709a 0%, #fee140 100%",
              clientData,
          );
          break;
        case "lockVisitorsOff":
          emailSubject = `🔓 Verrouillage visiteurs désactivé - ${clientName} (${vehiclePlate})`;
          emailBody = generateLockVisitorsEmailTemplate(
              "Verrouillage des Visiteurs Non-Programmés Désactivé",
              "🔓",
              "Le verrouillage des visiteurs non-programmés a été désactivé sur le véhicule",
              false,
              "#30cfd0 0%, #330867 100%",
              clientData,
          );
          break;
      }

      const emailResult = await sendEmail(
          ["ayoub.khatab@gmail.com", "sohaib.el.khatab@gmail.com", "atelier@depotcamp.fr", "application@depotcamp.fr"],
          emailSubject,
          emailBody,
      );

      if (!emailResult.success) {
        console.error(`Failed to send ${mode} notification:`, emailResult.error);
      }
    }

    return res.status(200).json({
      success: "Modes mis à jour avec succès",
      uid: uid,
      updates: updateData,
    });
  } catch (error) {
    console.error("Error updating modes:", error);
    return res.status(500).json({
      error: "Erreur lors de la mise à jour des modes",
      details: error.message,
    });
  }
});

function generateEmailTemplate(title, icon, description, duration, gradient, clientData, modeName, isPermanent, hours = null) {
  const clientName = `${clientData.firstName} ${clientData.lastName}`;
  return `
    <!DOCTYPE html>
    <html>
    <head>
      <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; background-color: #f5f5f5; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 20px auto; background-color: white; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        .header { background: linear-gradient(135deg, ${gradient}); color: white; padding: 30px; text-align: center; }
        .header h1 { margin: 0; font-size: 24px; font-weight: 600; }
        .header .icon { font-size: 48px; margin-bottom: 10px; }
        .content { padding: 30px; }
        .notification-box { background-color: #e8f4fd; border-left: 4px solid #2196F3; padding: 15px; margin: 20px 0; border-radius: 5px; }
        .notification-box strong { color: #0c5460; }
        .vehicle-details { background-color: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0; }
        .vehicle-details h3 { color: #495057; margin-top: 0; font-size: 18px; border-bottom: 2px solid #dee2e6; padding-bottom: 10px; }
        .info-row { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px solid #e9ecef; }
        .info-row:last-child { border-bottom: none; }
        .label { font-weight: 600; color: #6c757d; }
        .value { color: #212529; font-weight: 500; }
        .mode-info { background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%); padding: 20px; border-radius: 10px; margin: 20px 0; text-align: center; }
        .mode-info .mode-name { font-size: 20px; font-weight: bold; color: #030d57ff; margin: 10px 0; }
        .mode-info .duration { font-size: 16px; color: #e74c3c; font-weight: 600; margin: 10px 0; }
        .warning-box { background-color: ${isPermanent ? "#ffe8cdff" : "#d4edda"}; border: 2px solid ${isPermanent ? "#ffc107" : "#28a745"}; padding: 15px; border-radius: 8px; margin: 20px 0; }
        .warning-box .title { color: ${isPermanent ? "#856404" : "#155724"}; font-weight: bold; margin-bottom: 5px; }
        .warning-box .text { color: ${isPermanent ? "#856404" : "#155724"}; font-size: 14px; }
        .footer { background-color: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; font-size: 14px; }
        .timestamp { color: #868e96; font-size: 12px; margin-top: 20px; padding-top: 20px; border-top: 1px solid #dee2e6; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <div class="icon">${icon}</div>
          <h1>${title}</h1>
        </div>
        
        <div class="content">
          <div class="notification-box">
            <strong>📢 Nouvelle Demande</strong><br>
            ${description} appartenant à <strong>${clientName}</strong>.
          </div>
          
          <div class="vehicle-details">
            <h3>🚗 Informations du Véhicule</h3>
            <div class="info-row">
              <span class="label">Propriétaire: </span>
              <span class="value">${clientName}</span>
            </div>
            <div class="info-row">
              <span class="label">Marque: </span>
              <span class="value">${clientData.vehicleBrand}</span>
            </div>
            <div class="info-row">
              <span class="label">Modèle: </span>
              <span class="value">${clientData.vehicleModel}</span>
            </div>
            <div class="info-row">
              <span class="label">Immatriculation: </span>
              <span class="value">${clientData.vehiclePlate}</span>
            </div>
          </div>
          
          <div class="mode-info">
            <div class="mode-name">Mode Activé: ${modeName}</div>
            <div class="duration">⏱️ Durée: ${duration}</div>
          </div>
          
          ${isPermanent ? `
          <div class="warning-box">
            <div class="title">⚠️ Important</div>
            <div class="text">Ce mode est permanent et ne pourra plus être décoché après activation.</div>
          </div>
          ` : `
          <div class="warning-box">
            <div class="title">⏰ Redécochage Automatique</div>
            <div class="text">Ce mode se désactivera après ${hours} heures.</div>
          </div>
          `}
          
          <div class="timestamp">
            <strong>Date d'activation:</strong> ${new Date().toLocaleString("fr-FR", {
    dateStyle: "full",
    timeStyle: "short",
    timeZone: "Europe/Paris",
  })}
            ${!isPermanent ? `<br><strong>Fin prévue:</strong> ${new Date(Date.now() + hours * 60 * 60 * 1000).toLocaleString("fr-FR", {
  dateStyle: "full",
  timeStyle: "short",
  timeZone: "Europe/Paris",
})}` : ""}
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
}

function generateLockVisitorsEmailTemplate(title, icon, description, isLocked, gradient, clientData) {
  const clientName = `${clientData.firstName} ${clientData.lastName}`;
  const statusColor = isLocked ? "#e74c3c" : "#28a745";
  const statusText = isLocked ? "VERROUILLÉ" : "DÉVERROUILLÉ";
  const statusEmoji = isLocked ? "🔒" : "🔓";

  return `
    <!DOCTYPE html>
    <html>
    <head>
      <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; background-color: #f5f5f5; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 20px auto; background-color: white; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        .header { background: linear-gradient(135deg, ${gradient}); color: white; padding: 30px; text-align: center; }
        .header h1 { margin: 0; font-size: 24px; font-weight: 600; }
        .header .icon { font-size: 48px; margin-bottom: 10px; }
        .content { padding: 30px; }
        .notification-box { background-color: ${isLocked ? "#fff3cd" : "#d4edda"}; border-left: 4px solid ${statusColor}; padding: 15px; margin: 20px 0; border-radius: 5px; }
        .notification-box strong { color: ${isLocked ? "#856404" : "#155724"}; }
        .vehicle-details { background-color: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0; }
        .vehicle-details h3 { color: #495057; margin-top: 0; font-size: 18px; border-bottom: 2px solid #dee2e6; padding-bottom: 10px; }
        .info-row { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px solid #e9ecef; }
        .info-row:last-child { border-bottom: none; }
        .label { font-weight: 600; color: #6c757d; }
        .value { color: #212529; font-weight: 500; }
        .status-box { background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%); padding: 25px; border-radius: 10px; margin: 20px 0; text-align: center; border: 3px solid ${statusColor}; }
        .status-box .status-icon { font-size: 48px; margin-bottom: 10px; }
        .status-box .status-text { font-size: 24px; font-weight: bold; color: ${statusColor}; margin: 10px 0; }
        .info-box { background-color: #e8f4fd; border: 2px solid #2196F3; padding: 20px; border-radius: 8px; margin: 20px 0; }
        .info-box .title { color: #0c5460; font-weight: bold; font-size: 16px; margin-bottom: 10px; }
        .info-box .text { color: #0c5460; font-size: 14px; line-height: 1.6; }
        .footer { background-color: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; font-size: 14px; }
        .timestamp { color: #868e96; font-size: 12px; margin-top: 20px; padding-top: 20px; border-top: 1px solid #dee2e6; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <div class="icon">${icon}</div>
          <h1>${title}</h1>
        </div>
        
        <div class="content">
          <div class="notification-box">
            <strong>${isLocked ? "⚠️" : "✅"} Changement de Statut</strong><br>
            ${description} appartenant à <strong>${clientName}</strong>.
          </div>
          
          <div class="vehicle-details">
            <h3>🚗 Informations du Véhicule</h3>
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
              <span class="value">${clientData.vehicleBrand}</span>
            </div>
            <div class="info-row">
              <span class="label">Modèle:</span>
              <span class="value">${clientData.vehicleModel}</span>
            </div>
            <div class="info-row">
              <span class="label">Immatriculation:</span>
              <span class="value">${clientData.vehiclePlate}</span>
            </div>
          </div>
          
          <div class="status-box">
            <div class="status-icon">${statusEmoji}</div>
            <div class="status-text">STATUT: ${statusText}</div>
          </div>
          
          <div class="info-box">
            <div class="title">ℹ️ À Propos du Verrouillage des Visiteurs</div>
            <div class="text">
              ${isLocked ?
    "Lorsque le verrouillage est activé, seuls les visiteurs programmés via l'application peuvent accéder au véhicule. Les visiteurs non-programmés seront bloqués." :
    "Le verrouillage est maintenant désactivé. Tous les visiteurs peuvent accéder au véhicule sans restrictions."
}
            </div>
          </div>
          
          <div class="timestamp">
            <strong>Date de modification:</strong> ${new Date().toLocaleString("fr-FR", {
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
}
