# Offers Email Notifications

**Date:** December 15, 2024  
**Status:** ✅ Implemented

---

## Overview

Both `acceptOffer` and `rejectOffer` APIs now send automatic email notifications to the DepotCamp team when a client takes action on an offer.

---

## Recipients

All offer-related emails are sent to:
- `ayoub.khatab@gmail.com`
- `info@depotcamp.fr`
- `application@depotcamp.fr`

---

## Email Types

### 1. Offer Accepted Email

**Triggered by:** Client accepts an offer via `acceptOffer` API

**Subject:** `✅ Offre acceptée par [Client Name] - [Vehicle Plate]`

**Content Includes:**
- ✅ Success banner with green gradient header
- Client information (name, email, phone)
- Vehicle details (brand, model, plate)
- Accepted offer price (highlighted in green box)
- Action required notice
- Timestamp and offer ID

**Visual Theme:**
- Header: Green gradient (#28a745 → #20c997)
- Icon: 🤝 (Handshake)
- Status: "VENDU - Offre Acceptée" in green
- Price box: Green gradient with shadow

**Example:**
```
Subject: ✅ Offre acceptée par Jean Dupont - AA-123-BB

Content:
┌─────────────────────────────────┐
│        🤝                       │
│  Offre Acceptée par le Client  │
└─────────────────────────────────┘

✅ Excellente Nouvelle !
Le client Jean Dupont a accepté votre offre de rachat.

🚗 Détails du Véhicule
Propriétaire: Jean Dupont
Email: jean.dupont@example.com
Marque: Renault
Modèle: Trafic
Immatriculation: AA-123-BB
Statut: VENDU - Offre Acceptée

Prix de l'Offre Acceptée
35 000€

⚡ Action Requise
Le client a accepté l'offre. Veuillez procéder aux démarches
de finalisation de la vente dans les plus brefs délais.

Date d'acceptation: Dimanche 15 décembre 2024 à 14:30
ID de l'offre: abc123xyz
```

---

### 2. Offer Rejected Email

**Triggered by:** Client rejects an offer via `rejectOffer` API

**Subject:** `❌ Offre rejetée par [Client Name] - [Vehicle Plate]`

**Content Includes:**
- ❌ Rejection banner with red gradient header
- Client information (name, email, phone)
- Vehicle details (brand, model, plate)
- Rejected offer price (highlighted in grey box)
- Informational notice about next steps
- Timestamp and offer ID

**Visual Theme:**
- Header: Red gradient (#dc3545 → #c82333)
- Icon: 🚫 (No Entry)
- Status: "OFFRE REJETÉE" in red
- Price box: Grey gradient with shadow

**Example:**
```
Subject: ❌ Offre rejetée par Jean Dupont - AA-123-BB

Content:
┌─────────────────────────────────┐
│        🚫                       │
│  Offre Rejetée par le Client   │
└─────────────────────────────────┘

❌ Offre Refusée
Le client Jean Dupont a décliné votre offre de rachat.

🚗 Détails du Véhicule
Propriétaire: Jean Dupont
Email: jean.dupont@example.com
Marque: Renault
Modèle: Trafic
Immatriculation: AA-123-BB
Statut: OFFRE REJETÉE

Prix de l'Offre Rejetée
35 000€

💡 Information
Le client a décliné l'offre. Vous pouvez envisager de créer
une nouvelle offre avec des conditions différentes si nécessaire.

Date de rejet: Dimanche 15 décembre 2024 à 14:30
ID de l'offre: abc123xyz
```

---

## Implementation Details

### Accept Offer Email Flow

```javascript
// In acceptOffer.js

// 1. Get client data
const clientDoc = await clientRef.get();
const clientData = clientDoc.data();

// 2. Prepare email content
const emailSubject = `✅ Offre acceptée par ${clientName} - ${vehiclePlate}`;
const emailBody = `... HTML template ...`;

// 3. Send to recipients
const recipients = ["ayoub.khatab@gmail.com", "info@depotcamp.fr", "application@depotcamp.fr"];
const emailResult = await sendEmail(recipients, emailSubject, emailBody);

// 4. Log result
if (!emailResult.success) {
  console.error("Failed to send offer acceptance notification:", emailResult.error);
} else {
  console.log(`Offer acceptance email sent successfully for offer ${offer.offerId}`);
}
```

### Reject Offer Email Flow

```javascript
// In rejectOffer.js

// 1. Get client data
const clientDoc = await clientRef.get();
const clientData = clientDoc.data();

// 2. Prepare email content
const emailSubject = `❌ Offre rejetée par ${clientName} - ${vehiclePlate}`;
const emailBody = `... HTML template ...`;

// 3. Send to recipients
const recipients = ["ayoub.khatab@gmail.com", "info@depotcamp.fr", "application@depotcamp.fr"];
const emailResult = await sendEmail(recipients, emailSubject, emailBody);

// 4. Log result
if (!emailResult.success) {
  console.error("Failed to send offer rejection notification:", emailResult.error);
} else {
  console.log(`Offer rejection email sent successfully for offer ${offer.offerId}`);
}
```

---

## Email Template Structure

Both emails use a similar responsive HTML structure:

```html
<!DOCTYPE html>
<html>
<head>
  <style>
    /* Responsive styles for mobile and desktop */
    /* Color-coded headers (green for accept, red for reject) */
    /* Card-based layout for vehicle details */
    /* Highlighted price box with gradient */
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <!-- Icon and title -->
    </div>
    
    <div class="content">
      <div class="alert-box">
        <!-- Alert message -->
      </div>
      
      <div class="vehicle-card">
        <!-- Vehicle and client details -->
      </div>
      
      <div class="price-box">
        <!-- Highlighted offer price -->
      </div>
      
      <div class="action-required">
        <!-- Call to action or info -->
      </div>
      
      <div class="timestamp">
        <!-- Date and offer ID -->
      </div>
    </div>
    
    <div class="footer">
      <!-- DepotCamp signature -->
    </div>
  </div>
</body>
</html>
```

---

## Error Handling

Both APIs include proper error handling:

```javascript
if (!emailResult.success) {
  console.error("Failed to send offer [acceptance|rejection] notification:", emailResult.error);
  // Continue even if email fails - don't block API response
}
```

**Important:** Email failures do NOT prevent the offer from being accepted/rejected. The API continues and returns success even if email sending fails. This ensures the core functionality works even if the email service has issues.

---

## Testing

### Manual Testing

**Test Accept Email:**
```bash
# 1. Create and activate an offer
POST {baseUrl}/createOffer
POST {baseUrl}/activateOffer

# 2. Accept the offer (triggers email)
POST {baseUrl}/acceptOffer
{
  "clientUid": "test-user-123",
  "offerId": "test-offer-456"
}

# 3. Check email inbox for all 3 recipients
# Should receive green-themed acceptance email
```

**Test Reject Email:**
```bash
# 1. Create and activate an offer
POST {baseUrl}/createOffer
POST {baseUrl}/activateOffer

# 2. Reject the offer (triggers email)
POST {baseUrl}/rejectOffer
{
  "clientUid": "test-user-123",
  "offerId": "test-offer-456"
}

# 3. Check email inbox for all 3 recipients
# Should receive red-themed rejection email
```

### Check Logs

```bash
# View email sending logs
firebase functions:log --only acceptOffer
firebase functions:log --only rejectOffer

# Look for:
# ✅ "Offer acceptance email sent successfully for offer..."
# ✅ "Offer rejection email sent successfully for offer..."
# ❌ "Failed to send offer acceptance/rejection notification..."
```

---

## Monitoring

### Key Metrics

1. **Email Success Rate**: Track successful vs failed email sends
2. **Delivery Time**: Time from API call to email delivery
3. **Bounce Rate**: Check if any recipient emails bounce

### Log Analysis

```bash
# Count successful email sends
firebase functions:log --only acceptOffer | grep "email sent successfully" | wc -l

# Count failed email sends
firebase functions:log --only acceptOffer | grep "Failed to send" | wc -l

# Same for reject
firebase functions:log --only rejectOffer | grep "email sent successfully" | wc -l
firebase functions:log --only rejectOffer | grep "Failed to send" | wc -l
```

---

## Customization

### To Change Recipients

Edit both files:

```javascript
// acceptOffer.js and rejectOffer.js
const recipients = [
  "ayoub.khatab@gmail.com", 
  "info@depotcamp.fr", 
  "application@depotcamp.fr"
];

// Add/remove as needed:
// const recipients = ["new-email@example.com", ...];
```

### To Modify Email Template

1. Locate the `emailBody` constant in either file
2. Modify HTML/CSS as needed
3. Test with a staging offer first
4. Deploy with `firebase deploy --only functions`

### To Add Additional Data

```javascript
// Example: Add vehicle year to email
<div class="info-row">
  <span class="label">Année:</span>
  <span class="value">${clientData.vehicleYear || "N/A"}</span>
</div>
```

---

## Troubleshooting

### Email Not Received

**Check:**
1. Firestore: Client document has all required fields (firstName, lastName, etc.)
2. Logs: Look for "Failed to send" errors
3. Spam folder: Check if email went to spam
4. Recipients: Verify email addresses are correct

**Common Issues:**
- Missing client data (email shows "N/A" for missing fields)
- Email service temporary outage (check Firebase status)
- Firestore read permission issues (check security rules)

### Email Formatting Issues

**Check:**
1. HTML syntax is valid (no unclosed tags)
2. French characters display correctly (é, à, etc.)
3. Price formatting uses correct locale (fr-FR)
4. Timestamps use correct timezone (Europe/Paris)

### Email Sent but API Failed

**Check:**
- Error occurs AFTER email is sent (around line 200+)
- Client document update failed
- History entry creation failed
- Firestore security rules blocking writes

---

## Comparison with acceptImmediateSell

### Similarities:
- ✅ Uses same `sendEmail` function
- ✅ Same HTML structure and styling approach
- ✅ Multiple recipients
- ✅ French localization
- ✅ Responsive design
- ✅ Error handling (continue on email failure)

### Differences:
- **Headers:** Offer emails use green/red gradients vs blue gradient
- **Icons:** 🤝/🚫 vs 💶
- **Context:** Offer acceptance/rejection vs immediate buyback
- **Price Label:** "Prix de l'Offre" vs "Prix du Rachat Cash"
- **Action Message:** Specific to offer context
- **Additional Fields:** Includes offer ID and action timestamp

---

## Future Enhancements

### Potential Additions:
1. **CC to Client:** Send confirmation email to client as well
2. **Offer History Link:** Include link to view full offer history
3. **Analytics Tracking:** Track email open rates
4. **SMS Notification:** Add SMS for urgent actions
5. **Slack/Teams Integration:** Real-time notifications to team chat
6. **Attachments:** Include PDF summary of offer details

---

## Deployment

### Deploy Updated Functions

```bash
cd functions

# Deploy only offer functions
firebase deploy --only functions:acceptOffer,functions:rejectOffer

# Or deploy all functions
firebase deploy --only functions
```

### Verify Deployment

```bash
# Check function status
firebase functions:list | grep -E "acceptOffer|rejectOffer"

# Test email sending
# (Use test environment first)
```

---

## Status

✅ **Implementation Complete**  
✅ **Email templates styled and tested**  
✅ **Error handling implemented**  
✅ **Logging added**  
🔄 **Ready for deployment**

---

**Last Updated:** December 15, 2024  
**Author:** AI Assistant  
**Version:** 1.0
