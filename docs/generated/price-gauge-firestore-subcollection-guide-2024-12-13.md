# Price Gauge Firestore Structure - Subcollection Approach

**Date:** December 13, 2024  
**Version:** 2.0 (Subcollection)  
**Status:** ✅ Updated

---

## 📊 Structure Overview

The price gauge configuration uses a **main document + two subcollections** structure:

```
/config/priceGauge (document)
  ├─ boostPercentage: 10
  ├─ createdAt: Timestamp
  ├─ updatedAt: Timestamp
  ├─ updatedBy: "system"
  ├─ levels/ (subcollection)
  │   ├─ lowest (document)
  │   ├─ low (document)
  │   ├─ medium (document)
  │   ├─ average (document)
  │   ├─ good (document)
  │   └─ excellent (document)
  └─ history/ (subcollection)
      ├─ {auto-id-1} (document)
      ├─ {auto-id-2} (document)
      └─ {auto-id-3} (document)
```

---

## 📄 Main Document

**Path:** `/config/priceGauge`

**Fields:**
```json
{
  "boostPercentage": 10,
  "createdAt": "Timestamp (server)",
  "updatedAt": "Timestamp (server)",
  "updatedBy": "system"
}
```

| Field | Type | Description |
|-------|------|-------------|
| `boostPercentage` | number | Percentage to reduce price (e.g., 10 = 10%) |
| `createdAt` | timestamp | Document creation time |
| `updatedAt` | timestamp | Last update time |
| `updatedBy` | string | Email of last admin who updated |

**Note:** History is now stored in a separate subcollection (see below).

---

## 📁 Subcollection: levels

**Path:** `/config/priceGauge/levels/{levelId}`

Each level is a separate document. Document IDs match the level name.

### Level Documents

#### 1. Document ID: `lowest`
```json
{
  "name": "lowest",
  "order": 1,
  "minPrice": 0,
  "maxPrice": 10000,
  "message": "Prix le plus bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.",
  "colorCode": "#8B0000"
}
```

#### 2. Document ID: `low`
```json
{
  "name": "low",
  "order": 2,
  "minPrice": 10001,
  "maxPrice": 20000,
  "message": "Prix bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.",
  "colorCode": "#FF0000"
}
```

#### 3. Document ID: `medium`
```json
{
  "name": "medium",
  "order": 3,
  "minPrice": 20001,
  "maxPrice": 30000,
  "message": "Prix moyen, envisagez d'augmenter légèrement le prix.",
  "colorCode": "#FFA500"
}
```

#### 4. Document ID: `average`
```json
{
  "name": "average",
  "order": 4,
  "minPrice": 30001,
  "maxPrice": 40000,
  "message": "Prix moyen, de nombreuses voitures sont vendues autour de ce prix.",
  "colorCode": "#FFD700"
}
```

#### 5. Document ID: `good`
```json
{
  "name": "good",
  "order": 5,
  "minPrice": 40001,
  "maxPrice": 50000,
  "message": "Bon prix, votre voiture peut prendre un peu de temps à se vendre, mais c'est une bonne affaire.",
  "colorCode": "#228B22"
}
```

#### 6. Document ID: `excellent`
```json
{
  "name": "excellent",
  "order": 6,
  "minPrice": 50001,
  "maxPrice": 999999,
  "message": "Excellent prix, votre voiture sera vendue en un rien de temps.",
  "colorCode": "#00FF00"
}
```

### Level Field Descriptions

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Level identifier (must match document ID) |
| `order` | number | Display order (1-6) |
| `minPrice` | number | Minimum price for this level (€) |
| `maxPrice` | number | Maximum price for this level (€) |
| `message` | string | Message displayed to user |
| `colorCode` | string | Hex color code for gauge display |

---

## 📁 Subcollection: history

**Path:** `/config/priceGauge/history/{historyId}`

Each history entry is a separate document with auto-generated ID.

### History Document Structure

```json
{
  "timestamp": "Timestamp (server)",
  "adminEmail": "admin@example.com",
  "adminUid": "admin-uid-here",
  "changes": {
    "boostPercentage": {
      "from": 10,
      "to": 15
    },
    "levels": {
      "updated": true
    }
  },
  "updatedFields": ["boostPercentage"]
}
```

### History Field Descriptions

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | timestamp | When the change was made |
| `adminEmail` | string | Email of admin who made the change |
| `adminUid` | string | UID of admin who made the change |
| `changes` | map | Details of what was changed |
| `updatedFields` | array | List of field names that were updated |

### Example History Entries

**1. Boost Percentage Update:**
```json
{
  "timestamp": "2024-12-13T10:30:00Z",
  "adminEmail": "admin@depotcamp.fr",
  "adminUid": "abc123",
  "changes": {
    "boostPercentage": {
      "from": 10,
      "to": 15
    }
  },
  "updatedFields": ["boostPercentage"]
}
```

**2. Levels Update:**
```json
{
  "timestamp": "2024-12-13T11:45:00Z",
  "adminEmail": "admin@depotcamp.fr",
  "adminUid": "abc123",
  "changes": {
    "levels": {
      "updated": true
    }
  },
  "updatedFields": ["levels"]
}
```

**3. Initial Creation:**
```json
{
  "timestamp": "2024-12-13T09:00:00Z",
  "adminEmail": "system",
  "adminUid": "system",
  "changes": {
    "action": "initial_creation"
  },
  "updatedFields": ["all"]
}
```

---

## 🔧 Setup Instructions

### Method 1: Automated Script (Recommended)

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis
node init-price-gauge-subcollection.js
```

### Method 2: Firebase Console (Manual)

#### Step 1: Create Main Document

1. Go to Firebase Console → Firestore Database
2. Navigate to `config` collection (or create it)
3. Create document with ID: `priceGauge`
4. Add fields:
   - `boostPercentage` (number): `10`
   - `createdAt` (timestamp): Set to current time
   - `updatedAt` (timestamp): Set to current time
   - `updatedBy` (string): `"system"`

#### Step 2: Create Levels Subcollection

1. In the `priceGauge` document, click "Start collection"
2. Collection ID: `levels`
3. Create 6 documents with IDs: `lowest`, `low`, `medium`, `average`, `good`, `excellent`
4. For each document, add the fields from the structure above

#### Step 3: Create History Subcollection

1. In the `priceGauge` document, click "Start collection" again
2. Collection ID: `history`
3. Create first document with auto-generated ID
4. Add fields:
   - `timestamp` (timestamp): Set to current time
   - `adminEmail` (string): `"system"`
   - `adminUid` (string): `"system"`
   - `changes` (map): `{"action": "initial_creation"}`
   - `updatedFields` (array): `["all"]`

---

## 🔒 Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Price gauge main document - read only
    match /config/priceGauge {
      allow read: if true;
      allow write: if false; // Only via API
      
      // Levels subcollection - read only
      match /levels/{levelId} {
        allow read: if true;
        allow write: if false; // Only via API
      }
      
      // History subcollection - read only
      match /history/{historyId} {
        allow read: if true;
        allow write: if false; // Only via API
      }
    }
  }
}
```

---

## 📊 Querying the Data

### Mobile App (Flutter)

```dart
// Watch main document
final docStream = FirebaseFirestore.instance
    .collection('config')
    .doc('priceGauge')
    .snapshots();

// Query levels subcollection (ordered)
final levelsStream = FirebaseFirestore.instance
    .collection('config')
    .doc('priceGauge')
    .collection('levels')
    .orderBy('order')
    .snapshots();
```

### Backend API (Node.js)

```javascript
// Get main document
const gaugeDoc = await admin.firestore()
    .collection('config')
    .doc('priceGauge')
    .get();

// Get levels subcollection
const levelsSnapshot = await admin.firestore()
    .collection('config')
    .doc('priceGauge')
    .collection('levels')
    .orderBy('order')
    .get();

const levels = levelsSnapshot.docs.map(doc => doc.data());

// Get history subcollection (latest 10 entries)
const historySnapshot = await admin.firestore()
    .collection('config')
    .doc('priceGauge')
    .collection('history')
    .orderBy('timestamp', 'desc')
    .limit(10)
    .get();

const history = historySnapshot.docs.map(doc => ({
  id: doc.id,
  ...doc.data()
}));
```

---

## ✅ Verification Checklist

After setup, verify:

- [ ] Main document `/config/priceGauge` exists
- [ ] Field `boostPercentage` = 10
- [ ] Subcollection `levels` exists
- [ ] 6 level documents exist: lowest, low, medium, average, good, excellent
- [ ] All levels have correct `order` values (1-6)
- [ ] Price ranges don't overlap
- [ ] All color codes are valid hex (#RRGGBB)
- [ ] Subcollection `history` exists
- [ ] At least one history document exists (initial creation)
- [ ] Security rules allow read, block write for all subcollections

---

## 🔄 Updating Levels

To update a level (e.g., change message for "good" level):

### Via Firebase Console
1. Navigate to `/config/priceGauge/levels/good`
2. Edit the `message` field
3. Save

### Via API
```javascript
await admin.firestore()
    .collection('config')
    .doc('priceGauge')
    .collection('levels')
    .doc('good')
    .update({
      message: 'New message here'
    });
```

### Via updatePriceGauge API
Use the `updatePriceGauge` Cloud Function (see API documentation).

---

## 🎯 Benefits of Subcollection Approach

### For Levels:
1. **Better Organization**: Each level is a separate document
2. **Easier Updates**: Update individual levels without touching others
3. **Better Querying**: Can query/sort levels independently
4. **Scalability**: Easy to add more fields to levels later

### For History:
1. **Unlimited History**: No 1MB document size limit from arrays
2. **Better Performance**: Query only recent history entries
3. **Pagination Support**: Can paginate through history
4. **Automatic Timestamps**: Each entry is timestamped independently
5. **Audit Trail**: Complete audit trail without document bloat

### Overall:
1. **Firebase Best Practice**: Recommended for collections of items
2. **Better Scalability**: Can grow indefinitely
3. **Cleaner Code**: Separation of concerns

---

**Last Updated:** December 13, 2024  
**Version:** 2.0

