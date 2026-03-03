# Quick Setup: Price Gauge in Firebase Console

**Time Required:** 5 minutes  
**Status:** Follow these steps to enable the new price gauge UI

---

## Step 1: Open Firebase Console

1. Go to: https://console.firebase.google.com/
2. Select your **DepotCamp** project
3. Click **Firestore Database** in the left menu

---

## Step 2: Create Main Document

1. Click on the **`config`** collection (or create it if it doesn't exist)
2. Click **Add document**
3. **Document ID:** `priceGauge`
4. Add these fields:

| Field Name | Type | Value |
|------------|------|-------|
| `boostPercentage` | **number** | `10` |
| `createdAt` | **timestamp** | *Click clock icon → Set to current time* |
| `updatedAt` | **timestamp** | *Click clock icon → Set to current time* |
| `updatedBy` | **string** | `system` |

5. Click **Save**

---

## Step 3: Create `levels` Subcollection

Inside the `priceGauge` document you just created:

1. Click **+ Start collection**
2. **Collection ID:** `levels`
3. Create 6 documents with these exact values:

### Level 1: `lowest`
- **Document ID:** `lowest`
- Fields:
  - `name` (string): `lowest`
  - `order` (number): `1`
  - `minPrice` (number): `0`
  - `maxPrice` (number): `10000`
  - `message` (string): `Prix le plus bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.`
  - `colorCode` (string): `#8B0000`

### Level 2: `low`
- **Document ID:** `low`
- Fields:
  - `name` (string): `low`
  - `order` (number): `2`
  - `minPrice` (number): `10001`
  - `maxPrice` (number): `20000`
  - `message` (string): `Prix bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.`
  - `colorCode` (string): `#FF0000`

### Level 3: `medium`
- **Document ID:** `medium`
- Fields:
  - `name` (string): `medium`
  - `order` (number): `3`
  - `minPrice` (number): `20001`
  - `maxPrice` (number): `30000`
  - `message` (string): `Prix moyen, envisagez d'augmenter légèrement le prix.`
  - `colorCode` (string): `#FFA500`

### Level 4: `average`
- **Document ID:** `average`
- Fields:
  - `name` (string): `average`
  - `order` (number): `4`
  - `minPrice` (number): `30001`
  - `maxPrice` (number): `40000`
  - `message` (string): `Prix moyen, de nombreuses voitures sont vendues autour de ce prix.`
  - `colorCode` (string): `#FFD700`

### Level 5: `good`
- **Document ID:** `good`
- Fields:
  - `name` (string): `good`
  - `order` (number): `5`
  - `minPrice` (number): `40001`
  - `maxPrice` (number): `50000`
  - `message` (string): `Bon prix, votre voiture peut prendre un peu de temps à se vendre, mais c'est une bonne affaire.`
  - `colorCode` (string): `#228B22`

### Level 6: `excellent`
- **Document ID:** `excellent`
- Fields:
  - `name` (string): `excellent`
  - `order` (number): `6`
  - `minPrice` (number): `50001`
  - `maxPrice` (number): `999999`
  - `message` (string): `Excellent prix, votre voiture sera vendue en un rien de temps.`
  - `colorCode` (string): `#00FF00`

---

## Step 4: Create `history` Subcollection (Optional)

1. Go back to the `priceGauge` document
2. Click **+ Start collection**
3. **Collection ID:** `history`
4. Click **Auto-ID** for document ID
5. Add these fields:
   - `timestamp` (timestamp): *Current time*
   - `adminEmail` (string): `system`
   - `adminUid` (string): `system`
   - `changes` (map): Add one field:
     - `action` (string): `initial_creation`
   - `updatedFields` (array): Add one item: `all`
6. Click **Save**

---

## Step 5: Restart Your App

After creating the data:

1. **Stop** your Flutter app completely
2. **Hot restart** (not hot reload) - Click the 🔄 icon or run:
   ```bash
   flutter run
   ```

---

## ✅ Verification

You should now see on your home screen:

1. ✅ "Mon prix net vendeur" title
2. ✅ Green card with message at top
3. ✅ Colored gauge (6 sections)
4. ✅ Price display with thousands separator
5. ✅ Slider
6. ✅ BOOST and ACTUALISER buttons

---

## 🔍 Final Structure

Your Firestore should look like this:

```
/config/priceGauge
├── boostPercentage: 10
├── createdAt: [timestamp]
├── updatedAt: [timestamp]
├── updatedBy: "system"
├── levels/ (subcollection)
│   ├── lowest {...}
│   ├── low {...}
│   ├── medium {...}
│   ├── average {...}
│   ├── good {...}
│   └── excellent {...}
└── history/ (subcollection)
    └── {auto-id} {...}
```

---

## ❓ Troubleshooting

**Still not showing?**
1. Check that all 6 level documents exist in `levels/` subcollection
2. Verify field names are **exactly** as shown (case-sensitive)
3. Do a **hot restart** (not just hot reload)
4. Check console for errors: `flutter logs`

**Need help?**
- Check: `docs/generated/price-gauge-firestore-subcollection-guide-2024-12-13.md`

