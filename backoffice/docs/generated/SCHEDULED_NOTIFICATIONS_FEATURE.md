# Scheduled Notifications Feature - Backoffice Implementation Guide

**Date:** December 16, 2024  
**Version:** 1.0

---

## Overview

The Scheduled Notifications feature allows administrators to create up to 4 scheduled notifications per client. Each notification is automatically sent at its scheduled time and displays a custom screen on the mobile app based on its type.

**Key Features:**
- Maximum 4 total notifications per client (lifetime limit)
- 4 notification types with unique mobile screens
- Automatic scheduling and sending via Firebase
- Full editing before schedule time
- Status tracking (pending, sent, failed, cancelled)

---

## Accessing the Notifications Tab

1. Navigate to **Clients** section in backoffice
2. Select a client from the list
3. Click on the **Notifications** tab (after Offers tab)
4. Tab shows: **Information | Chat | Anomalies | Offers | Notifications**

---

## Notification Types

| Type | French Name | Mobile Screen Theme | Use Case |
|------|-------------|---------------------|----------|
| `lavage` | Lavage | Shower/washing theme with soap icon | Vehicle needs washing |
| `photoshoot` | Shooting | Photo shoot theme with cameras | Vehicle photo/video session completed |
| `vehicleOnline` | Véhicule en ligne | Desert/horizon theme | Adjust price, low demand |
| `newVisite` | Nouvelle visite | Trophy/celebration theme | New visit scheduled |

---

## Creating a Notification

### UI Components

**Form Fields:**

1. **Title** (Text Input)
   - Required
   - Max 100 characters
   - Example: "À la douche !", "Shooting !", "Une nouvelle visite !"
   - Validation: Cannot be empty

2. **Body** (Textarea)
   - Required
   - Max 500 characters
   - Example: "Votre véhicule nécessite un bon lavage !"
   - Validation: Cannot be empty

3. **Type** (Dropdown)
   - Required
   - Options:
     - Lavage
     - Shooting
     - Véhicule en ligne
     - Nouvelle visite
   - Maps to backend values: `lavage`, `photoshoot`, `vehicleOnline`, `newVisite`

4. **Schedule Time** (DateTime Picker)
   - Required
   - Must be in future
   - Shows date and time picker
   - Validation: scheduleTime > now

**Create Button:**
- Label: "Créer la notification"
- Disabled when: Form invalid OR client has 4 notifications already
- On click: Call `createScheduledNotification` API

### Example React Component

```typescript
interface NotificationFormData {
  title: string;
  body: string;
  type: 'lavage' | 'photoshoot' | 'vehicleOnline' | 'newVisite';
  scheduleTime: Date;
}

function CreateNotificationForm({ clientUid, onSuccess }: Props) {
  const [formData, setFormData] = useState<NotificationFormData>({
    title: '',
    body: '',
    type: 'lavage',
    scheduleTime: new Date(Date.now() + 3600000), // Default: 1 hour from now
  });

  const [notificationCount, setNotificationCount] = useState(0);
  const [loading, setLoading] = useState(false);

  // Fetch existing notifications count on mount
  useEffect(() => {
    fetchNotificationsCount();
  }, [clientUid]);

  const fetchNotificationsCount = async () => {
    const response = await fetch(
      `${API_BASE_URL}/getClientScheduledNotifications?clientUid=${clientUid}`
    );
    const data = await response.json();
    setNotificationCount(data.count || 0);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);

    try {
      const response = await fetch(`${API_BASE_URL}/createScheduledNotification`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          clientUid,
          title: formData.title,
          body: formData.body,
          type: formData.type,
          scheduleTime: formData.scheduleTime.toISOString(),
        }),
      });

      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.error);
      }

      const result = await response.json();
      alert('Notification créée avec succès !');
      onSuccess();
      
      // Reset form
      setFormData({
        title: '',
        body: '',
        type: 'lavage',
        scheduleTime: new Date(Date.now() + 3600000),
      });
    } catch (error) {
      alert(`Erreur: ${error.message}`);
    } finally {
      setLoading(false);
    }
  };

  const isMaxReached = notificationCount >= 4;
  const isFormValid = formData.title && formData.body && formData.type && formData.scheduleTime > new Date();

  return (
    <form onSubmit={handleSubmit}>
      {isMaxReached && (
        <div className="alert alert-warning">
          Maximum de 4 notifications atteint. Supprimez une notification existante pour en créer une nouvelle.
        </div>
      )}

      <div className="form-group">
        <label>Titre *</label>
        <input
          type="text"
          value={formData.title}
          onChange={(e) => setFormData({ ...formData, title: e.target.value })}
          maxLength={100}
          required
        />
      </div>

      <div className="form-group">
        <label>Corps du message *</label>
        <textarea
          value={formData.body}
          onChange={(e) => setFormData({ ...formData, body: e.target.value })}
          maxLength={500}
          rows={4}
          required
        />
      </div>

      <div className="form-group">
        <label>Type *</label>
        <select
          value={formData.type}
          onChange={(e) => setFormData({ ...formData, type: e.target.value as any })}
          required
        >
          <option value="lavage">Lavage</option>
          <option value="photoshoot">Shooting</option>
          <option value="vehicleOnline">Véhicule en ligne</option>
          <option value="newVisite">Nouvelle visite</option>
        </select>
      </div>

      <div className="form-group">
        <label>Date et heure de planification *</label>
        <input
          type="datetime-local"
          value={formData.scheduleTime.toISOString().slice(0, 16)}
          onChange={(e) => setFormData({ ...formData, scheduleTime: new Date(e.target.value) })}
          min={new Date().toISOString().slice(0, 16)}
          required
        />
      </div>

      <button
        type="submit"
        disabled={!isFormValid || isMaxReached || loading}
      >
        {loading ? 'Création...' : 'Créer la notification'}
      </button>
    </form>
  );
}
```

### API Call

```typescript
POST {baseUrl}/createScheduledNotification

Headers:
  Content-Type: application/json

Body:
{
  "clientUid": "user123",
  "title": "À la douche !",
  "body": "Votre véhicule nécessite un bon lavage !",
  "type": "lavage",
  "scheduleTime": "2024-12-20T14:30:00.000Z"
}

Success Response (201):
{
  "success": "Notification planifiée créée avec succès",
  "notificationId": "abc123",
  "scheduleTime": "2024-12-20T14:30:00.000Z"
}

Error Response (400):
{
  "error": "Maximum 4 notifications par client..."
}
```

---

## Editing a Notification

### Edit Restrictions

Can ONLY edit if:
- ✅ Status is "pending"
- ✅ Schedule time hasn't passed yet

Cannot edit if:
- ❌ Status is "sent", "failed", or "cancelled"
- ❌ Schedule time has passed

### Editable Fields

All fields can be edited:
- Title
- Body
- Type (can change type)
- Schedule time (must still be in future)

### UI Components

**Edit Form:**
- Pre-populate with existing notification data
- Same validation as create form
- Disable form if not editable
- Show message if edit not allowed

**Edit Button:**
- Label: "Modifier"
- Disabled when: status !== "pending" OR scheduleTime <= now
- On click: Open edit modal/form

### Example React Component

```typescript
function EditNotificationForm({ notification, onSuccess }: Props) {
  const [formData, setFormData] = useState({
    title: notification.title,
    body: notification.body,
    type: notification.type,
    scheduleTime: new Date(notification.scheduleTime),
  });

  const canEdit = 
    notification.status === 'pending' && 
    new Date(notification.scheduleTime) > new Date();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();

    try {
      const response = await fetch(`${API_BASE_URL}/updateScheduledNotification`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          notificationId: notification.notificationId,
          clientUid: notification.clientUid,
          title: formData.title,
          body: formData.body,
          type: formData.type,
          scheduleTime: formData.scheduleTime.toISOString(),
        }),
      });

      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.error);
      }

      alert('Notification mise à jour avec succès !');
      onSuccess();
    } catch (error) {
      alert(`Erreur: ${error.message}`);
    }
  };

  if (!canEdit) {
    return (
      <div className="alert alert-info">
        Cette notification ne peut plus être modifiée 
        (statut: {notification.status}, date passée: {new Date(notification.scheduleTime) <= new Date()})
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit}>
      {/* Same fields as create form */}
    </form>
  );
}
```

### API Call

```typescript
POST {baseUrl}/updateScheduledNotification

Body:
{
  "notificationId": "abc123",
  "clientUid": "user123",
  "title": "New title",
  "body": "New body",
  "type": "photoshoot",
  "scheduleTime": "2024-12-21T10:00:00.000Z"
}

Success Response (200):
{
  "success": "Notification mise à jour avec succès",
  "notificationId": "abc123"
}
```

---

## Deleting/Cancelling a Notification

### Delete Behavior

- For **pending** notifications: Sets status to "cancelled"
- For **sent/failed** notifications: Returns error (cannot delete history)
- For **cancelled** notifications: Returns error (already cancelled)

### UI Components

**Delete Button:**
- Label: "Supprimer" or "Annuler"
- Show confirmation dialog
- Disabled when: status === "sent" || status === "failed"

### Example React Component

```typescript
function DeleteNotificationButton({ notification, onSuccess }: Props) {
  const canDelete = notification.status === 'pending';

  const handleDelete = async () => {
    if (!confirm('Êtes-vous sûr de vouloir annuler cette notification ?')) {
      return;
    }

    try {
      const response = await fetch(`${API_BASE_URL}/deleteScheduledNotification`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          notificationId: notification.notificationId,
          clientUid: notification.clientUid,
        }),
      });

      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.error);
      }

      alert('Notification annulée avec succès !');
      onSuccess();
    } catch (error) {
      alert(`Erreur: ${error.message}`);
    }
  };

  return (
    <button
      onClick={handleDelete}
      disabled={!canDelete}
      className="btn btn-danger"
    >
      {canDelete ? 'Annuler' : 'Ne peut pas être supprimée'}
    </button>
  );
}
```

### API Call

```typescript
POST {baseUrl}/deleteScheduledNotification

Body:
{
  "notificationId": "abc123",
  "clientUid": "user123"
}

Success Response (200):
{
  "success": "Notification annulée avec succès",
  "notificationId": "abc123"
}
```

---

## Notification List Display

### Status Badges

Use color-coded badges to show notification status:

| Status | Badge Color | Label |
|--------|-------------|-------|
| `pending` | Yellow/Warning | En attente |
| `sent` | Green/Success | Envoyée |
| `failed` | Red/Danger | Échec |
| `cancelled` | Grey/Secondary | Annulée |

### List Item Layout

Each notification in the list should show:

1. **Title** (bold, larger font)
2. **Body** (truncated if too long, max 100 chars with "...")
3. **Type Badge** (Lavage, Shooting, Véhicule en ligne, Nouvelle visite)
4. **Status Badge** (color-coded)
5. **Schedule Time** (formatted: "20 déc. 2024 à 14:30")
6. **Sent Time** (if sent, formatted: "Envoyée le 20 déc. à 14:35")
7. **Action Buttons** (Edit, Delete)

### Example React Component

```typescript
function NotificationsList({ clientUid }: Props) {
  const [notifications, setNotifications] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchNotifications();
  }, [clientUid]);

  const fetchNotifications = async () => {
    setLoading(true);
    try {
      const response = await fetch(
        `${API_BASE_URL}/getClientScheduledNotifications?clientUid=${clientUid}`
      );
      const data = await response.json();
      setNotifications(data.notifications || []);
    } catch (error) {
      alert(`Erreur: ${error.message}`);
    } finally {
      setLoading(false);
    }
  };

  const getStatusBadge = (status: string) => {
    const badges = {
      pending: { color: 'warning', label: 'En attente' },
      sent: { color: 'success', label: 'Envoyée' },
      failed: { color: 'danger', label: 'Échec' },
      cancelled: { color: 'secondary', label: 'Annulée' },
    };
    return badges[status] || { color: 'secondary', label: status };
  };

  const getTypeBadge = (type: string) => {
    const types = {
      lavage: 'Lavage',
      photoshoot: 'Shooting',
      vehicleOnline: 'Véhicule en ligne',
      newVisite: 'Nouvelle visite',
    };
    return types[type] || type;
  };

  if (loading) return <div>Chargement...</div>;

  if (notifications.length === 0) {
    return (
      <div className="empty-state">
        <p>Aucune notification planifiée pour ce client.</p>
        <p>Créez votre première notification ci-dessus.</p>
      </div>
    );
  }

  return (
    <div className="notifications-list">
      {notifications.map((notification) => (
        <div key={notification.notificationId} className="notification-item">
          <div className="notification-header">
            <h4>{notification.title}</h4>
            <div className="badges">
              <span className={`badge badge-${getStatusBadge(notification.status).color}`}>
                {getStatusBadge(notification.status).label}
              </span>
              <span className="badge badge-info">
                {getTypeBadge(notification.type)}
              </span>
            </div>
          </div>

          <p className="notification-body">
            {notification.body.length > 100 
              ? `${notification.body.substring(0, 100)}...` 
              : notification.body
            }
          </p>

          <div className="notification-meta">
            <div>
              <strong>Planifiée pour:</strong>{' '}
              {new Date(notification.scheduleTime).toLocaleString('fr-FR', {
                dateStyle: 'medium',
                timeStyle: 'short',
              })}
            </div>
            {notification.sentAt && (
              <div>
                <strong>Envoyée le:</strong>{' '}
                {new Date(notification.sentAt).toLocaleString('fr-FR', {
                  dateStyle: 'medium',
                  timeStyle: 'short',
                })}
              </div>
            )}
          </div>

          <div className="notification-actions">
            <button
              onClick={() => handleEdit(notification)}
              disabled={
                notification.status !== 'pending' || 
                new Date(notification.scheduleTime) <= new Date()
              }
            >
              Modifier
            </button>
            <button
              onClick={() => handleDelete(notification)}
              disabled={notification.status !== 'pending'}
              className="btn-danger"
            >
              Supprimer
            </button>
          </div>
        </div>
      ))}
    </div>
  );
}
```

### API Call

```typescript
GET {baseUrl}/getClientScheduledNotifications?clientUid=user123

Success Response (200):
{
  "notifications": [
    {
      "notificationId": "abc123",
      "clientUid": "user123",
      "title": "À la douche !",
      "body": "Votre véhicule nécessite un bon lavage !",
      "type": "lavage",
      "scheduleTime": "2024-12-20T14:30:00.000Z",
      "status": "pending",
      "createdAt": "2024-12-15T10:00:00.000Z",
      "updatedAt": "2024-12-15T10:00:00.000Z",
      "sentAt": null
    }
  ],
  "count": 1
}
```

---

## Automated Scheduling

### How It Works

1. **When Notification is Created:**
   - Stored in Firestore with status="pending"
   - No immediate action taken

2. **Every 15 Minutes:**
   - Firebase scheduler (`checkScheduledNotificationsScheduler`) runs
   - Queries all pending notifications where scheduleTime <= now
   - Sends FCM notification to client
   - Updates status to "sent" or "failed"

3. **On Mobile App:**
   - Client receives push notification
   - When clicked, opens corresponding screen (lavage, photoshoot, etc.)
   - Screen displayed with "Retour" button

### Timeline Example

```
Admin creates notification at 10:00 AM for 2:00 PM same day
  ↓
Notification stored with status="pending", scheduleTime=2:00 PM
  ↓
Scheduler runs at: 12:00, 12:15, 12:30, ... 1:45 PM (no action - scheduleTime not reached)
  ↓
Scheduler runs at 2:00 PM: scheduleTime reached!
  ↓
Sends FCM notification to client
  ↓
Updates status="sent", sentAt=2:00 PM
  ↓
Client receives notification on mobile device
  ↓
Client clicks notification → Opens lavage/photoshoot/vehicle online/new visit screen
```

### Scheduler Granularity

- Runs every **15 minutes**
- Notifications sent within **0-15 minutes** of schedule time
- Acceptable variance for this use case
- To reduce variance, change scheduler interval to 5 minutes (higher cost)

---

## API Endpoints Summary

### Base URL

- **Dev:** `https://us-central1-depot-camp---dev.cloudfunctions.net`
- **Prod:** `https://us-central1-depotcamp-prod.cloudfunctions.net`

### Available APIs

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/createScheduledNotification` | POST | Create new notification |
| `/updateScheduledNotification` | POST | Update existing notification |
| `/deleteScheduledNotification` | POST | Cancel/delete notification |
| `/getClientScheduledNotifications` | GET | Get all client notifications |

**Note:** `checkScheduledNotificationsScheduler` is automatically triggered by Firebase, no manual calls needed.

---

## Validation Rules

### Create Notification

- ✅ clientUid required
- ✅ title required, max 100 chars
- ✅ body required, max 500 chars
- ✅ type required, must be one of 4 valid types
- ✅ scheduleTime required, must be in future
- ✅ Maximum 4 total notifications per client

### Update Notification

- ✅ notificationId and clientUid required
- ✅ Notification must exist and belong to client
- ✅ Status must be "pending"
- ✅ Schedule time must not have passed
- ✅ If updating scheduleTime, new time must be in future

### Delete Notification

- ✅ notificationId and clientUid required
- ✅ Notification must exist and belong to client
- ✅ Can only delete pending notifications
- ✅ Cannot delete sent/failed notifications (history)

---

## Testing Guide

### Test Create

1. Navigate to Notifications tab for a client
2. Fill form:
   - Title: "Test Lavage"
   - Body: "Ceci est un test"
   - Type: Lavage
   - Schedule Time: 10 minutes from now
3. Click "Créer"
4. Verify notification appears in list with "En attente" badge

### Test Maximum Limit

1. Create 4 notifications for same client
2. Try to create 5th notification
3. Should show error: "Maximum 4 notifications par client..."
4. Create button should be disabled

### Test Edit

1. Click "Modifier" on pending notification
2. Change title and body
3. Save changes
4. Verify changes reflected in list
5. Try to edit sent/failed notification → Button disabled

### Test Delete

1. Click "Supprimer" on pending notification
2. Confirm dialog
3. Verify notification status changes to "Annulée"
4. Try to delete sent notification → Button disabled

### Test Scheduling

1. Create notification with schedule time 5 minutes from now
2. Wait 5-20 minutes (scheduler runs every 15 min)
3. Check mobile app → Should receive FCM notification
4. Click notification → Should open corresponding screen
5. Check backoffice → Status should be "Envoyée"

---

## Troubleshooting

### Notification Not Sent

**Check:**
1. Status is "pending" in Firestore
2. Schedule time has passed
3. Client has valid FCM token
4. Firebase scheduler is running
5. Check Firebase Functions logs

### Cannot Edit Notification

**Reasons:**
- Status is not "pending" (already sent/failed/cancelled)
- Schedule time has passed
- Notification doesn't belong to client

### Maximum Limit Reached

**Solution:**
- Delete or cancel old notifications
- Wait for notifications to be sent (they still count toward limit)
- System limits to 4 total (all statuses)

---

## Best Practices

1. **Clear Titles:** Use concise, descriptive titles (max 100 chars)
2. **Informative Bodies:** Provide context in body text
3. **Future Times:** Schedule at least 1 hour in the future
4. **Correct Type:** Choose type that matches notification purpose
5. **Review Before Send:** Double-check before creating
6. **Monitor Status:** Check sent status after schedule time
7. **Clean Up:** Cancel notifications that are no longer needed

---

## Status

✅ **Backend APIs**: Complete  
✅ **Mobile App Screens**: Complete  
✅ **Automated Scheduler**: Complete  
📋 **Backoffice Implementation**: TO DO (this guide)

---

**Last Updated:** December 16, 2024  
**Version:** 1.0
