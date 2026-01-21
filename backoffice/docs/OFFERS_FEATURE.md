# Offers Feature - Backoffice User Guide

**Date:** December 15, 2024  
**Version:** 1.0

---

## Overview

The Offers feature allows administrators to create time-limited purchase offers for clients. Offers block the client's app for 24 hours until they accept or reject the offer.

---

## Accessing the Offers Tab

1. Navigate to **Clients** section
2. Select a client from the list
3. Click on the **Offers** tab (alongside Information, Chat, Anomalies)

---

## Creating an Offer

### Maximum Limit
- Each client can have **maximum 6 active/pending offers**
- Accepted/rejected offers don't count toward this limit
- Create button is disabled when limit is reached

### Steps to Create:

1. Click **"Create Offer"** button
2. Fill in the form:
   - **Price** (€): Enter the offer amount (e.g., 35000)
   - **Notification Title**: Title shown in notification (e.g., "Nouvelle offre !")
   - **Notification Body**: Body text of notification (e.g., "35 000€")
3. Click **"Save"**
4. Offer is created with status **"Pending"**

### Validation Rules:
- Price must be a positive number
- Title and body are required
- Cannot exceed 6 active/pending offers per client

---

## Offer Statuses

### Pending (Yellow)
- Offer created but not yet activated
- No notification sent yet
- Client cannot see this offer
- **Action Available:** Activate button

### Active (Blue)
- Offer has been activated
- Notification sent to client
- Client's app is blocked until action or expiration
- Countdown timer shows time remaining
- **No Actions Available** (waiting for client)

### Accepted (Green)
- Client accepted the offer
- Vehicle status changed to "Vendu"
- Offer price set on client document
- History entry created
- **No Actions Available** (final state)

### Rejected (Red)
- Client rejected the offer OR
- Offer expired after 24 hours without action
- History entry created
- **No Actions Available** (final state)

---

## Activating an Offer

### What Happens When You Activate:

1. **Offer status** changes to "Active"
2. **Expiration time** set to 24 hours from now
3. **FCM notification** sent to client immediately
4. **Client's app:**
   - If open: Auto-navigates to offer screen
   - If closed: Next time they open, they see offer screen
5. **App blocking** starts - client cannot use app until they accept/reject

### Steps to Activate:

1. Find the offer with **"Pending"** status
2. Click **"Activate"** button
3. Confirm activation in dialog
4. Offer becomes active and notification is sent

**Important:** Once activated, the offer cannot be deactivated manually. It will either be accepted/rejected by the client or auto-rejected after 24 hours.

---

## Offer List Display

Each offer in the list shows:

- **Price** (e.g., "35 000€")
- **Status Badge** (color-coded)
- **Created Date** (when offer was created)
- **Activated Date** (when offer was activated, if applicable)
- **Expiration Date** (24h from activation, if active)
- **Countdown Timer** (for active offers)
- **Action Buttons** (based on status)

---

## Automated Processes

### 4-Hour Reminder

If a client hasn't taken action 4 hours before expiration:
- **Reminder notification** sent automatically
- Uses same title/body as original notification
- Only sent if client hasn't already acted

### Auto-Rejection after 24 Hours

If a client hasn't taken action by expiration:
- **Offer automatically rejected**
- **History entry created**
- **Client can continue using app**
- No further notifications sent

### How It Works:

A Cloud Scheduler job runs every 15 minutes to check all active offers and process reminders/expirations automatically.

---

## Offer History

All accepted and rejected offers are saved to `clientsOffersHistory` collection with:
- Offer details (price, title, body)
- Action taken (accepted or rejected)
- Timestamps (activated, expired, action taken)

**Use Case:** Audit trail, reporting, analytics

---

## UI Components to Implement

### 1. Offers Tab Component

```typescript
interface OffersTabProps {
  clientUid: string;
}

// Features:
// - List all offers for client
// - "Create Offer" button (disabled if 6 active/pending)
// - Filter/sort by status
// - Real-time updates via Firestore listener
```

### 2. Create Offer Dialog

```typescript
interface CreateOfferForm {
  price: number;          // Required, positive number
  notificationTitle: string;  // Required, max 100 chars
  notificationBody: string;   // Required, max 500 chars
}

// Calls: createOffer API
// On success: Close dialog, refresh offers list
```

### 3. Offer List Item

```typescript
interface OfferListItemProps {
  offer: Offer;
  onActivate?: (offerId: string) => void;
}

// Shows:
// - Price with € symbol
// - Status badge
// - Dates (created, activated, expires)
// - Countdown timer (if active)
// - Activate button (if pending)
```

### Example React Component

```jsx
function OfferListItem({ offer, onActivate }) {
  const getStatusBadge = (status) => {
    const badges = {
      pending: { color: 'warning', text: 'En attente' },
      active: { color: 'info', text: 'Active' },
      accepted: { color: 'success', text: 'Acceptée' },
      rejected: { color: 'error', text: 'Rejetée' }
    };
    return badges[status];
  };

  const formatCountdown = (expiresAt) => {
    const timeLeft = new Date(expiresAt) - new Date();
    const hours = Math.floor(timeLeft / (1000 * 60 * 60));
    const minutes = Math.floor((timeLeft % (1000 * 60 * 60)) / (1000 * 60));
    return `${hours}h ${minutes}m`;
  };

  return (
    <Card>
      <CardContent>
        <Box display="flex" justifyContent="space-between">
          <Typography variant="h5">{offer.price.toLocaleString()}€</Typography>
          <Chip 
            label={getStatusBadge(offer.status).text} 
            color={getStatusBadge(offer.status).color}
          />
        </Box>
        
        {offer.status === 'active' && (
          <Typography color="error">
            Expire dans: {formatCountdown(offer.expiresAt)}
          </Typography>
        )}
        
        {offer.status === 'pending' && (
          <Button 
            variant="contained" 
            color="primary"
            onClick={() => onActivate(offer.offerId)}
          >
            Activer
          </Button>
        )}
      </CardContent>
    </Card>
  );
}
```

---

## API Integration

### Get All Offers for Client

```javascript
async function fetchClientOffers(clientUid) {
  const response = await fetch(
    `${BASE_URL}/getAllClientOffers?clientUid=${clientUid}`
  );
  const data = await response.json();
  return data.offers; // Array of offers
}
```

### Create Offer

```javascript
async function createOffer(clientUid, offerData) {
  const response = await fetch(`${BASE_URL}/createOffer`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      clientUid,
      price: offerData.price,
      notificationTitle: offerData.title,
      notificationBody: offerData.body
    })
  });
  
  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.error);
  }
  
  return await response.json();
}
```

### Activate Offer

```javascript
async function activateOffer(clientUid, offerId) {
  const response = await fetch(`${BASE_URL}/activateOffer`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ clientUid, offerId })
  });
  
  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.error);
  }
  
  return await response.json();
}
```

---

## Best Practices

1. **Don't create too many offers** - Max 6 active/pending per client
2. **Use clear notification text** - Client sees this when app is blocked
3. **Verify client's FCM token** - Ensure they'll receive notification
4. **Monitor active offers** - Check status after 24 hours
5. **Review history** - Track client's acceptance/rejection patterns

---

## Support & Troubleshooting

**Common Issues:**

**Q: Create button is disabled**  
A: Client already has 6 active/pending offers. Wait for some to be accepted/rejected/expired.

**Q: Notification not received**  
A: Check client's FCM token is valid. Try refreshing token from client device.

**Q: Offer stuck in "Active"**  
A: Wait for 24h expiration or contact client directly. Scheduler will auto-reject.

**Q: Want to cancel an active offer**  
A: Not possible. Offer will auto-reject after 24h if client doesn't act.

---

**Documentation Version:** 1.0  
**Last Updated:** December 15, 2024
