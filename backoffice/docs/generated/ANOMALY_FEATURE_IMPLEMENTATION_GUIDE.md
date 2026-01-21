# Anomaly Feature - Backoffice Implementation Guide

## Overview

The anomaly feature allows backoffice administrators to create, manage, and track vehicle anomalies for clients. When an anomaly is detected during vehicle inspection, admins can document it with a title and image, and the system automatically notifies the client via push notification.

## Features

- **Create Anomalies**: Add new anomalies for specific clients with title and image
- **Edit Anomalies**: Update existing anomaly titles or images
- **Delete Anomalies**: Remove resolved or incorrect anomalies
- **Real-time Sync**: Changes are instantly reflected in the mobile app
- **Push Notifications**: Clients receive automatic notifications when anomalies are added or updated
- **Limit Control**: Maximum 20 anomalies per client

## Data Structure

### Firestore Collection: `anomalies`

Each anomaly document contains:

```javascript
{
  title: string,           // Description of the anomaly
  imageUrl: string,        // Firebase Storage URL of the image
  clientEmail: string,     // Client's email address
  clientUid: string,       // Client's Firebase UID
  readByClient: boolean,   // Whether the client has viewed the anomaly
  createdAt: Timestamp,    // When the anomaly was created
  createdBy: string,       // Admin email who created it
  updatedAt: Timestamp     // When the anomaly was last updated (optional)
}
```

### Firebase Storage Path

Images are stored at: `anomalies/{clientUid}/{anomalyId}.jpg`

## Implementation Steps

### 1. Add Anomalies Tab to Client Details

In your client management interface, add a new tab called **"Anomalies"** alongside the existing "Information" and "Chat" tabs.

```javascript
// Example tab structure
const clientTabs = [
  { id: 'info', label: 'Information', component: ClientInfo },
  { id: 'chat', label: 'Chat', component: ClientChat },
  { id: 'anomalies', label: 'Anomalies', component: ClientAnomalies }, // New tab
];
```

### 2. Create Anomaly Management Component

Create a component that displays the list of anomalies for the selected client:

```javascript
// ClientAnomalies.jsx (example structure)
import React, { useState, useEffect } from 'react';
import { collection, query, where, onSnapshot } from 'firebase/firestore';
import { db } from './firebase';

function ClientAnomalies({ clientUid, clientEmail }) {
  const [anomalies, setAnomalies] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Real-time listener for client's anomalies
    const q = query(
      collection(db, 'anomalies'),
      where('clientUid', '==', clientUid)
    );

    const unsubscribe = onSnapshot(q, (snapshot) => {
      const anomalyList = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }));
      setAnomalies(anomalyList);
      setLoading(false);
    });

    return () => unsubscribe();
  }, [clientUid]);

  return (
    <div>
      <h2>Anomalies ({anomalies.length}/20)</h2>
      {/* Display anomalies list */}
      {/* Add, Edit, Delete buttons */}
    </div>
  );
}
```

### 3. Implement Add Anomaly Dialog

Create a dialog/modal for adding new anomalies with:
- **Title input field** (required)
- **Image upload area** with drag & drop support
- **Save and Cancel buttons**

```javascript
// Example Add Anomaly Dialog
function AddAnomalyDialog({ clientUid, clientEmail, onClose }) {
  const [title, setTitle] = useState('');
  const [imageFile, setImageFile] = useState(null);
  const [uploading, setUploading] = useState(false);

  const handleImageUpload = (file) => {
    setImageFile(file);
  };

  const handleSave = async () => {
    if (!title || !imageFile) {
      alert('Please provide both title and image');
      return;
    }

    // Check anomaly limit
    const existingCount = await getAnomalyCount(clientUid);
    if (existingCount >= 20) {
      alert('Client has reached maximum of 20 anomalies');
      return;
    }

    setUploading(true);

    try {
      // 1. Upload image to Firebase Storage
      const imageUrl = await uploadImage(clientUid, imageFile);

      // 2. Call Firebase Function to create anomaly
      const addAnomaly = httpsCallable(functions, 'addAnomaly');
      const result = await addAnomaly({
        clientUid,
        clientEmail,
        title,
        imageUrl,
        createdBy: currentAdminEmail
      });

      console.log('Anomaly created:', result.data);
      onClose();
    } catch (error) {
      console.error('Error creating anomaly:', error);
      alert('Failed to create anomaly');
    } finally {
      setUploading(false);
    }
  };

  return (
    <dialog>
      <h3>Add New Anomaly</h3>
      <input 
        type="text" 
        placeholder="Anomaly title"
        value={title}
        onChange={(e) => setTitle(e.target.value)}
      />
      <div onDrop={handleDrop} onDragOver={handleDragOver}>
        {/* Drag & drop or click to select image */}
        <input type="file" accept="image/*" onChange={handleFileSelect} />
      </div>
      <button onClick={handleSave} disabled={uploading}>
        {uploading ? 'Saving...' : 'Save'}
      </button>
      <button onClick={onClose}>Cancel</button>
    </dialog>
  );
}
```

### 4. Implement Image Upload to Firebase Storage

```javascript
import { ref, uploadBytes, getDownloadURL } from 'firebase/storage';
import { storage } from './firebase';

async function uploadImage(clientUid, imageFile) {
  // Generate unique ID for the anomaly
  const anomalyId = generateUniqueId();
  
  // Create storage reference
  const storageRef = ref(storage, `anomalies/${clientUid}/${anomalyId}.jpg`);
  
  // Upload file
  await uploadBytes(storageRef, imageFile);
  
  // Get download URL
  const downloadURL = await getDownloadURL(storageRef);
  
  return downloadURL;
}
```

### 5. Call Firebase Functions

#### Add Anomaly

```javascript
import { getFunctions, httpsCallable } from 'firebase/functions';

const functions = getFunctions();

async function createAnomaly(clientUid, clientEmail, title, imageUrl) {
  const addAnomaly = httpsCallable(functions, 'addAnomaly');
  
  try {
    const result = await addAnomaly({
      clientUid,
      clientEmail,
      title,
      imageUrl,
      createdBy: 'admin@depotcamp.com' // Current admin email
    });
    
    return result.data;
  } catch (error) {
    console.error('Error:', error);
    throw error;
  }
}
```

#### Update Anomaly

```javascript
async function updateAnomaly(anomalyId, updates) {
  const updateAnomaly = httpsCallable(functions, 'updateAnomaly');
  
  try {
    const result = await updateAnomaly({
      anomalyId,
      ...updates // { title: 'New title' } or { imageUrl: 'new-url' }
    });
    
    return result.data;
  } catch (error) {
    console.error('Error:', error);
    throw error;
  }
}
```

#### Delete Anomaly

```javascript
async function deleteAnomaly(anomalyId) {
  const deleteAnomaly = httpsCallable(functions, 'deleteAnomaly');
  
  try {
    const result = await deleteAnomaly({ anomalyId });
    return result.data;
  } catch (error) {
    console.error('Error:', error);
    throw error;
  }
}
```

### 6. Display Anomalies List

Create a table or card view showing:
- Anomaly title
- Thumbnail of the image
- Creation date
- Read status (✅ read / 📬 unread)
- Edit and Delete buttons

```javascript
function AnomalyListItem({ anomaly, onEdit, onDelete }) {
  return (
    <div className="anomaly-item">
      <img src={anomaly.imageUrl} alt={anomaly.title} />
      <div>
        <h4>{anomaly.title}</h4>
        <p>Created: {anomaly.createdAt.toDate().toLocaleDateString()}</p>
        <p>Status: {anomaly.readByClient ? '✅ Read' : '📬 Unread'}</p>
      </div>
      <button onClick={() => onEdit(anomaly)}>Edit</button>
      <button onClick={() => onDelete(anomaly.id)}>Delete</button>
    </div>
  );
}
```

### 7. Edit Anomaly Dialog

Similar to Add dialog, but pre-fill with existing data:

```javascript
function EditAnomalyDialog({ anomaly, onClose }) {
  const [title, setTitle] = useState(anomaly.title);
  const [newImageFile, setNewImageFile] = useState(null);

  const handleUpdate = async () => {
    const updates = {};
    
    if (title !== anomaly.title) {
      updates.title = title;
    }
    
    if (newImageFile) {
      // Upload new image
      const imageUrl = await uploadImage(anomaly.clientUid, newImageFile);
      updates.imageUrl = imageUrl;
    }

    if (Object.keys(updates).length === 0) {
      alert('No changes to save');
      return;
    }

    await updateAnomaly(anomaly.id, updates);
    onClose();
  };

  // ... similar to Add dialog
}
```

## Push Notifications

### Automatic Notification Sending

The Firebase Functions automatically send push notifications when:
- **Add**: Title is "❌ Anomalie Détectée", body is the anomaly title
- **Update**: Title is "❌ Anomalie Mise à Jour", body is the new title

### Notification Data Format

```javascript
{
  title: "❌ Anomalie Détectée",
  body: "Pneu avant gauche dégonflé",
  data: {
    type: "anomaly",
    anomalyId: "xyz123",
    clientUid: "abc456"
  }
}
```

When clicked, the notification opens the mobile app and navigates directly to the anomalies screen.

## Best Practices

1. **Image Optimization**: Compress images before upload to reduce storage costs
2. **Validation**: Always validate image file type and size (max 5MB recommended)
3. **Error Handling**: Display clear error messages to admins
4. **Confirmation Dialogs**: Ask for confirmation before deleting anomalies
5. **Loading States**: Show loading indicators during operations
6. **Real-time Updates**: Use Firestore listeners for automatic UI updates

## Limit Enforcement

The system enforces a maximum of **20 anomalies per client**. This is checked in the `addAnomaly` Firebase Function. The backoffice UI should:
- Display the current count (e.g., "Anomalies (5/20)")
- Disable the "Add" button when limit is reached
- Show a warning message

```javascript
if (anomalies.length >= 20) {
  return (
    <div>
      <p>⚠️ Maximum limit of 20 anomalies reached</p>
      <button disabled>Add Anomaly</button>
    </div>
  );
}
```

## Testing Checklist

- [ ] Create anomaly with title and image
- [ ] Verify client receives push notification
- [ ] Click notification on mobile to navigate to anomalies screen
- [ ] Edit anomaly title
- [ ] Edit anomaly image
- [ ] Delete anomaly
- [ ] Verify anomaly limit (20 max)
- [ ] Test with client who has no anomalies
- [ ] Test real-time updates (multiple admin tabs)
- [ ] Test image upload validation

## Troubleshooting

### No notification received
- Check if client's FCM token exists in `fcmTokens` collection
- Verify the token is valid and not expired
- Check Firebase Functions logs for errors

### Image upload fails
- Verify Firebase Storage rules allow admin uploads
- Check file size and format
- Ensure Storage bucket is configured correctly

### Can't create more than 20 anomalies
- This is by design, delete old anomalies first
- Or contact development team to increase the limit

## Support

For technical issues or questions, contact the development team or refer to the Firebase Functions documentation in the `depotcamp_apis` project.
