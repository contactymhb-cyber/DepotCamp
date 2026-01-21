# Offers API Documentation

**Date:** December 15, 2024  
**Version:** 1.0  
**Base URL:** `https://us-central1-{project-id}.cloudfunctions.net`

---

## API Endpoints

### 1. Create Offer

**Endpoint:** `POST /createOffer`

**Description:** Creates a new offer for a client with "pending" status.

**Request Body:**
```json
{
  "clientUid": "string (required)",
  "price": "number (required, positive)",
  "notificationTitle": "string (required)",
  "notificationBody": "string (required)"
}
```

**Success Response (201):**
```json
{
  "success": "Offre créée avec succès",
  "offer": {
    "offerId": "abc123",
    "clientUid": "user123",
    "price": 35000,
    "notificationTitle": "Nouvelle offre !",
    "notificationBody": "35 000€",
    "status": "pending",
    "createdAt": "2024-12-15T10:00:00Z",
    "activatedAt": null,
    "expiresAt": null,
    "actionTakenAt": null,
    "reminderSentAt": null
  }
}
```

**Error Responses:**
```json
// 400 - Missing fields
{ "error": "L'UID du client est requis" }

// 400 - Invalid price
{ "error": "Le prix doit être un nombre positif" }

// 400 - Max offers exceeded
{ "error": "Le client a déjà 6 offres actives/en attente..." }

// 404 - Client not found
{ "error": "Client non trouvé" }

// 500 - Server error
{ "error": "Erreur lors de la création de l'offre", "details": "..." }
```

---

### 2. Activate Offer

**Endpoint:** `POST /activateOffer`

**Description:** Activates a pending offer, sends FCM notification to client, sets 24h expiration.

**Request Body:**
```json
{
  "clientUid": "string (required)",
  "offerId": "string (required)"
}
```

**Success Response (200):**
```json
{
  "success": "Offre activée et notification envoyée avec succès",
  "offer": {
    "offerId": "abc123",
    "status": "active",
    "activatedAt": "2024-12-15T11:00:00Z",
    "expiresAt": "2024-12-16T11:00:00Z"
  }
}
```

**Error Responses:**
```json
// 400 - Missing fields
{ "error": "L'UID du client et l'ID de l'offre sont requis" }

// 404 - Offer not found
{ "error": "Offre non trouvée" }

// 400 - Offer already active
{ "error": "Cette offre est déjà active" }

// 404 - FCM token not found
{ "error": "Token FCM non trouvé pour ce client" }

// 500 - Notification failed
{ "error": "Erreur lors de l'envoi de la notification" }
```

---

### 3. Get Active Offer

**Endpoint:** `GET /getActiveOffer?clientUid={clientUid}`

**Description:** Returns the active offer for a client (if any). Used by mobile app on startup.

**Query Parameters:**
- `clientUid` (required): The client's UID

**Success Response (200):**
```json
{
  "offer": {
    "offerId": "abc123",
    "clientUid": "user123",
    "price": 35000,
    "notificationTitle": "Nouvelle offre !",
    "notificationBody": "35 000€",
    "status": "active",
    "createdAt": "2024-12-15T10:00:00Z",
    "activatedAt": "2024-12-15T11:00:00Z",
    "expiresAt": "2024-12-16T11:00:00Z",
    "actionTakenAt": null,
    "reminderSentAt": null
  }
}

// OR if no active offer:
{
  "offer": null
}
```

**Error Responses:**
```json
// 400 - Missing clientUid
{ "error": "L'UID du client est requis" }

// 500 - Server error
{ "error": "Erreur lors de la récupération de l'offre active" }
```

---

### 4. Accept Offer

**Endpoint:** `POST /acceptOffer`

**Description:** Client accepts the offer. Marks vehicle as sold, creates history entry.

**Request Body:**
```json
{
  "clientUid": "string (required)",
  "offerId": "string (required)"
}
```

**Success Response (200):**
```json
{
  "success": "Offre acceptée avec succès",
  "vehicleStatus": "vendu",
  "offerPrice": 35000
}
```

**What Happens:**
1. Offer status → "accepted"
2. `actionTakenAt` set to now
3. Client document updated:
   - `vehicleStatus` → "vendu"
   - `offerPrice` → offer.price
4. History entry created in `clientsOffersHistory`

**Error Responses:**
```json
// 400 - Missing fields
{ "error": "L'UID du client et l'ID de l'offre sont requis" }

// 404 - Offer not found
{ "error": "Offre non trouvée" }

// 400 - Offer not active
{ "error": "Cette offre n'est plus active" }

// 400 - Offer expired
{ "error": "Cette offre a expiré" }

// 404 - Client not found
{ "error": "Client non trouvé" }
```

---

### 5. Reject Offer

**Endpoint:** `POST /rejectOffer`

**Description:** Client rejects the offer. Creates history entry.

**Request Body:**
```json
{
  "clientUid": "string (required)",
  "offerId": "string (required)"
}
```

**Success Response (200):**
```json
{
  "success": "Offre rejetée avec succès"
}
```

**What Happens:**
1. Offer status → "rejected"
2. `actionTakenAt` set to now
3. History entry created in `clientsOffersHistory`

**Error Responses:**
```json
// 400 - Missing fields
{ "error": "L'UID du client et l'ID de l'offre sont requis" }

// 404 - Offer not found
{ "error": "Offre non trouvée" }

// 400 - Offer not active
{ "error": "Cette offre n'est plus active" }
```

---

### 6. Get All Client Offers

**Endpoint:** `GET /getAllClientOffers?clientUid={clientUid}`

**Description:** Returns all offers for a client (all statuses). Used by backoffice.

**Query Parameters:**
- `clientUid` (required): The client's UID

**Success Response (200):**
```json
{
  "offers": [
    {
      "offerId": "abc123",
      "price": 35000,
      "status": "active",
      "createdAt": "2024-12-15T10:00:00Z",
      "expiresAt": "2024-12-16T11:00:00Z"
    },
    {
      "offerId": "def456",
      "price": 30000,
      "status": "rejected",
      "createdAt": "2024-12-10T10:00:00Z",
      "actionTakenAt": "2024-12-10T12:00:00Z"
    }
  ]
}
```

**Error Responses:**
```json
// 400 - Missing clientUid
{ "error": "L'UID du client est requis" }

// 500 - Server error
{ "error": "Erreur lors de la récupération des offres" }
```

---

### 7. Check Offers Scheduler (Automated)

**Endpoint:** `POST /checkOffersScheduler` (Triggered by Cloud Scheduler)

**Description:** Scheduled function that runs every 15 minutes to:
1. Send 4-hour reminder notifications
2. Auto-reject expired offers

**Triggered by:** Cloud Scheduler Pub/Sub message

**Processing Logic:**

```javascript
For each active offer in Firestore:
  
  // Check for 4-hour reminder
  if (expiresAt - 4h <= now && !reminderSentAt && !actionTakenAt) {
    → Send FCM notification
    → Set reminderSentAt = now
  }
  
  // Check for auto-rejection
  if (expiresAt <= now) {
    → Set status = "rejected"
    → Set actionTakenAt = now
    → Create history entry
  }
```

**Logs Output:**
```
✅ Reminder sent for offer abc123
✅ Auto-rejected expired offer def456
✅ Processed 5 offers
```

---

## Automated Scheduler (Built-in)

### ✅ No Manual Setup Required!

The `checkOffersScheduler` function uses **Firebase's built-in scheduler**:

```javascript
exports.checkOffersScheduler = functions.pubsub.schedule("every 15 minutes")
```

**This means:**
- ✅ Automatically deployed with `firebase deploy --only functions`
- ✅ No need to create Pub/Sub topics manually
- ✅ No need to configure Cloud Scheduler jobs
- ✅ Firebase handles all the infrastructure

### Deploy Scheduler

```bash
cd functions
firebase deploy --only functions:checkOffersScheduler
```

### Verify Deployment

```bash
# List all functions (should show "scheduled")
firebase functions:list | grep checkOffersScheduler

# Expected output:
# ✓ checkOffersScheduler [scheduled]
```

### Monitor Logs

```bash
# View scheduler execution logs
firebase functions:log --only checkOffersScheduler

# Real-time logs
firebase functions:log --only checkOffersScheduler --tail

# Last 50 lines
firebase functions:log --only checkOffersScheduler --lines 50
```

### How It Works

See [`SCHEDULER_EXPLAINED.md`](./SCHEDULER_EXPLAINED.md) for detailed explanation of the scheduler architecture.

---

## Firestore Collections Structure

### clientsOffers Collection

**Document ID:** Auto-generated  
**Fields:**
- `offerId` (string)
- `clientUid` (string) - Indexed for queries
- `price` (number)
- `notificationTitle` (string)
- `notificationBody` (string)
- `status` (string) - Indexed for queries
- `createdAt` (timestamp)
- `activatedAt` (timestamp, nullable)
- `expiresAt` (timestamp, nullable) - Indexed for scheduler queries
- `actionTakenAt` (timestamp, nullable)
- `reminderSentAt` (timestamp, nullable)

**Indexes Required:**
```javascript
// Composite index for scheduler queries
clientUid ASC, status ASC, expiresAt ASC

// Composite index for backoffice queries
clientUid ASC, createdAt DESC
```

### clientsOffersHistory Collection

**Document ID:** Auto-generated  
**Fields:**
- `historyId` (string)
- `clientUid` (string) - Indexed
- `offerId` (string)
- `price` (number)
- `notificationTitle` (string)
- `notificationBody` (string)
- `status` (string) - "accepted" or "rejected"
- `actionTakenAt` (timestamp)
- `activatedAt` (timestamp)
- `expiresAt` (timestamp)

**Indexes Required:**
```javascript
// For client history queries
clientUid ASC, actionTakenAt DESC
```

---

## FCM Notification Format

**Notification sent by activateOffer and scheduler reminder:**

```json
{
  "notification": {
    "title": "{notificationTitle from offer}",
    "body": "{notificationBody from offer}"
  },
  "data": {
    "type": "offer",
    "offerId": "{offerId}",
    "clientUid": "{clientUid}",
    "price": "{price}"
  },
  "token": "{client's FCM token}"
}
```

**Mobile App Handling:**
- Checks `data.type === "offer"`
- Navigates to OfferScreen with `pushAndPopUntil` (clears stack)

---

## Testing with Postman/Thunder Client

### Test Flow:

**1. Create Offer:**
```bash
POST {{baseUrl}}/createOffer
Content-Type: application/json

{
  "clientUid": "test-user-123",
  "price": 35000,
  "notificationTitle": "Nouvelle offre !",
  "notificationBody": "35 000€"
}
```

**2. Verify Creation:**
- Check Firestore: `clientsOffers` collection
- Status should be "pending"

**3. Activate Offer:**
```bash
POST {{baseUrl}}/activateOffer
Content-Type: application/json

{
  "clientUid": "test-user-123",
  "offerId": "{offerId from step 1}"
}
```

**4. Check Mobile App:**
- Open app → Should see OfferScreen
- Countdown timer should be running
- Cannot navigate away

**5. Accept Offer:**
```bash
POST {{baseUrl}}/acceptOffer
Content-Type: application/json

{
  "clientUid": "test-user-123",
  "offerId": "{offerId}"
}
```

**6. Verify Acceptance:**
- Check Firestore: offer status = "accepted"
- Check client document: vehicleStatus = "vendu", offerPrice = 35000
- Check `clientsOffersHistory` for history entry

---

## Error Codes

| Status Code | Meaning |
|-------------|---------|
| 200 | Success |
| 201 | Created successfully |
| 400 | Bad request (validation failed) |
| 404 | Resource not found (client/offer) |
| 405 | Method not allowed (wrong HTTP method) |
| 500 | Internal server error |

---

## Scheduler Implementation

### checkOffersScheduler.js

**Trigger:** Cloud Scheduler Pub/Sub every 15 minutes

**Algorithm:**

```javascript
1. Query all active offers:
   status == "active"

2. For each offer:
   
   a. Check for 4-hour reminder:
      if (expiresAt - 4 hours <= now && 
          !reminderSentAt && 
          !actionTakenAt) {
        // Send reminder notification
        sendFCMNotification(offer.clientUid, {
          title: offer.notificationTitle,
          body: offer.notificationBody,
          data: { type: "offer", offerId: offer.offerId }
        });
        
        // Update offer
        updateOffer(offerId, { reminderSentAt: now });
      }
   
   b. Check for expiration:
      if (expiresAt <= now) {
        // Auto-reject
        updateOffer(offerId, {
          status: "rejected",
          actionTakenAt: now
        });
        
        // Create history entry
        createHistory({
          ...offer,
          status: "rejected",
          actionTakenAt: now
        });
      }

3. Return success
```

**Logs:**
```
📧 Sending reminder for offer abc123 (expires in 3h 45m)
✅ Reminder sent successfully
🕐 Auto-rejecting expired offer def456
✅ Offer def456 rejected and history created
✅ checkOffersScheduler completed: processed 5 offers
```

### Manual Testing:

```bash
# Trigger scheduler manually
gcloud scheduler jobs run check-offers-scheduler --location=europe-west1

# Check function logs
firebase functions:log --only checkOffersScheduler
```

---

## Deployment Guide

### Prerequisites:
- Firebase CLI installed (`npm install -g firebase-tools`)
- Logged in (`firebase login`)
- Project selected (`firebase use {project-id}`)

### Deploy Functions:

```bash
cd ../depotcamp_apis/functions

# Install dependencies
npm install

# Deploy all offer functions
firebase deploy --only functions:createOffer,functions:activateOffer,functions:getActiveOffer,functions:acceptOffer,functions:rejectOffer,functions:getAllClientOffers,functions:checkOffersScheduler

# Or deploy all functions
firebase deploy --only functions
```

### Deploy Scheduler (Automatic):

```bash
# The scheduler is automatically deployed with Firebase Functions
# No manual Cloud Scheduler setup needed!

cd functions

# Deploy the scheduler function
firebase deploy --only functions:checkOffersScheduler

# Verify deployment
firebase functions:list | grep checkOffersScheduler
# Should show: ✓ checkOffersScheduler [scheduled]

# Check logs
firebase functions:log --only checkOffersScheduler --lines 20
```

### Update Firestore Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Offers collection
    match /clientsOffers/{offerId} {
      allow read: if request.auth != null && 
                     resource.data.clientUid == request.auth.uid;
      allow write: if false; // Only via Cloud Functions
    }
    
    // Offers history
    match /clientsOffersHistory/{historyId} {
      allow read: if request.auth != null && 
                     resource.data.clientUid == request.auth.uid;
      allow write: if false; // Only via Cloud Functions
    }
  }
}
```

---

## Monitoring & Debugging

### View Function Logs:

```bash
# All offer-related functions
firebase functions:log

# Specific function
firebase functions:log --only createOffer

# Real-time logs
firebase functions:log --tail
```

### Check Scheduler Execution:

```bash
# List recent executions
gcloud scheduler jobs describe check-offers-scheduler --location=europe-west1

# View scheduler logs
gcloud logging read "resource.type=cloud_scheduler_job" --limit=20
```

### Common Issues:

**Scheduler not running:**
- Verify job exists: `gcloud scheduler jobs list`
- Check job is enabled (not paused)
- Verify Pub/Sub topic exists
- Check function is subscribed to topic

**Notifications not sending:**
- Verify FCM tokens exist in `fcmTokens` collection
- Check notification payload format
- Review Firebase Functions logs for errors
- Ensure Firebase Cloud Messaging API is enabled

**Offers not auto-rejecting:**
- Check scheduler is running (see logs)
- Verify `expiresAt` field is set correctly
- Ensure offer status is "active"
- Check function logs for errors

---

## Performance Considerations

### Queries:
- Use indexed queries for scheduler (status + expiresAt)
- Limit results when querying (e.g., `.limit(100)`)
- Consider pagination for large datasets

### Scheduler Frequency:
- Current: Every 15 minutes
- Adjustable: Can increase to 5 minutes for faster processing
- Cost: More frequent = higher Firebase costs

### Notifications:
- Batch send notifications if many offers expire simultaneously
- Use `sendMulticast` for multiple recipients
- Handle rate limits gracefully

---

## Security Best Practices

1. **API Validation:**
   - Always validate clientUid and offerId
   - Check offer belongs to client
   - Verify offer is in correct state

2. **Firestore Rules:**
   - Clients can only read their own offers
   - All writes through Cloud Functions only

3. **Authentication:**
   - All APIs require valid clientUid
   - Verify client exists before processing

4. **Data Integrity:**
   - Use transactions for critical updates
   - Validate timestamps
   - Prevent duplicate actions

---

## Cost Estimation

**Firebase Functions:**
- 7 functions × ~1000 invocations/day = ~7000 invocations/day
- First 2M invocations free

**Cloud Scheduler:**
- 1 job × 96 times/day (every 15 min) = 96 invocations/day
- First 3 jobs free

**Firestore:**
- Reads: ~100/day per client
- Writes: ~10/day per offer lifecycle
- Storage: Minimal (small documents)

**Total:** Well within Firebase free tier for moderate usage

---

## Support

For issues or questions:
1. Check function logs: `firebase functions:log`
2. Check scheduler logs: `gcloud logging read`
3. Review Firestore data directly
4. Contact: [your-support-email]

---

**API Documentation Version:** 1.0  
**Last Updated:** December 15, 2024
