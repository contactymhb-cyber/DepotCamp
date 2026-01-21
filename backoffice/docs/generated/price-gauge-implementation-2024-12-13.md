# Price Gauge Feature - Complete Implementation Guide

**Date:** December 13, 2024  
**Type:** Feature Implementation  
**Status:** Ready for Implementation

---

## 🎯 Feature Overview

The Price Gauge feature displays a visual speedometer-style gauge showing users how competitive their vehicle's selling price is in the market. It includes 6 price levels with different colors and messages, plus a "BOOST" button to quickly reduce the price by a configurable percentage.

---

## 📊 Firestore Structure

### Document Path: `/config/priceGauge`

```json
{
  "boostPercentage": 10,
  "levels": [
    {
      "name": "lowest",
      "order": 1,
      "minPrice": 0,
      "maxPrice": 10000,
      "message": "Prix le plus bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.",
      "colorCode": "#8B0000"
    },
    {
      "name": "low",
      "order": 2,
      "minPrice": 10001,
      "maxPrice": 20000,
      "message": "Prix bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.",
      "colorCode": "#FF0000"
    },
    {
      "name": "medium",
      "order": 3,
      "minPrice": 20001,
      "maxPrice": 30000,
      "message": "Prix moyen, envisagez d'augmenter légèrement le prix.",
      "colorCode": "#FFA500"
    },
    {
      "name": "average",
      "order": 4,
      "minPrice": 30001,
      "maxPrice": 40000,
      "message": "Prix moyen, de nombreuses voitures sont vendues autour de ce prix.",
      "colorCode": "#FFD700"
    },
    {
      "name": "good",
      "order": 5,
      "minPrice": 40001,
      "maxPrice": 50000,
      "message": "Bon prix, votre voiture peut prendre un peu de temps à se vendre, mais c'est une bonne affaire.",
      "colorCode": "#228B22"
    },
    {
      "name": "excellent",
      "order": 6,
      "minPrice": 50001,
      "maxPrice": 999999,
      "message": "Excellent prix, votre voiture sera vendue en un rien de temps.",
      "colorCode": "#00FF00"
    }
  ],
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp",
  "updatedBy": "admin@example.com",
  "history": []
}
```

### Initial Setup Command

Run in Firebase Console or using Firebase Admin SDK:

```javascript
const admin = require("firebase-admin");

await admin
  .firestore()
  .collection("config")
  .doc("priceGauge")
  .set({
    boostPercentage: 10,
    levels: [
      {
        boostPercentage: 10,
        levels: [
          {
            name: "lowest",
            order: 1,
            minPrice: 0,
            maxPrice: 10000,
            message:
              "Prix le plus bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.",
            colorCode: "#8B0000",
          },
          {
            name: "low",
            order: 2,
            minPrice: 10001,
            maxPrice: 20000,
            message:
              "Prix bas, nous vous conseillons d'augmenter le prix pour qu'il soit au moins dans la moyenne.",
            colorCode: "#FF0000",
          },
          {
            name: "medium",
            order: 3,
            minPrice: 20001,
            maxPrice: 30000,
            message: "Prix moyen, envisagez d'augmenter légèrement le prix.",
            colorCode: "#FFA500",
          },
          {
            name: "average",
            order: 4,
            minPrice: 30001,
            maxPrice: 40000,
            message:
              "Prix moyen, de nombreuses voitures sont vendues autour de ce prix.",
            colorCode: "#FFD700",
          },
          {
            name: "good",
            order: 5,
            minPrice: 40001,
            maxPrice: 50000,
            message:
              "Bon prix, votre voiture peut prendre un peu de temps à se vendre, mais c'est une bonne affaire.",
            colorCode: "#228B22",
          },
          {
            name: "excellent",
            order: 6,
            minPrice: 50001,
            maxPrice: 999999,
            message:
              "Excellent prix, votre voiture sera vendue en un rien de temps.",
            colorCode: "#00FF00",
          },
        ],
        createdAt: "Timestamp",
        updatedAt: "Timestamp",
        updatedBy: "admin@example.com",
        history: [],
      },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedBy: "system",
    history: [],
  });
```

---

## 🔧 Backend APIs

### API 1: boostSell

**Endpoint:** `https://your-region-your-project.cloudfunctions.net/boostSell`

**Method:** POST

**Request Body:**

```json
{
  "uid": "client-uid-here"
}
```

**Success Response (200):**

```json
{
  "success": "Prix boosté avec succès",
  "previousPrice": 39900,
  "newPrice": 35900,
  "reduction": 4000,
  "reductionPercentage": "10.03",
  "boostPercentage": 10
}
```

**Error Response (400) - Price Too Low:**

```json
{
  "error": "Prix trop bas",
  "details": "Le prix après boost (8000€) serait inférieur au minimum autorisé (10000€). Boost impossible.",
  "minimumPrice": 10000,
  "currentPrice": 9000,
  "attemptedPrice": 8000
}
```

---

### API 2: updatePriceGauge

**Endpoint:** `https://your-region-your-project.cloudfunctions.net/updatePriceGauge`

**Method:** POST

**Headers:**

```
Content-Type: application/json
Authorization: Bearer <firebase-auth-token>
```

**Request Body:**

```json
{
  "adminUid": "admin-uid-here",
  "boostPercentage": 12,
  "levels": [
    /* optional - array of levels */
  ]
}
```

**Success Response (200):**

```json
{
  "success": "Configuration mise à jour avec succès",
  "updatedFields": ["boostPercentage", "levels"]
}
```

---

## 🖥️ Backoffice Implementation

### New Tab: "Gestion Jauge de Prix"

Add as third tab in backoffice navigation alongside:

- Comptes client
- Notifications groupées

### Tab Features:

1. **Boost Percentage Configuration**

   - Input field (1-50%)
   - Default: 10%

2. **Price Levels Configuration** (6 levels)

   - Each level has:
     - Min Price (€)
     - Max Price (€)
     - Message (textarea, max 500 chars)
     - Color picker (hex code)

3. **Save Button**

   - Validates all fields
   - Calls `updatePriceGauge` API
   - Shows success/error message

4. **Real-time Preview** (optional)
   - Show gauge visualization
   - Display current configuration

---

## 📱 Mobile App Changes

### Files Created/Modified:

#### Domain Layer:

- `lib/home/domain/entities/price_gauge.dart` - Price gauge entity
- `lib/home/domain/entities/price_level.dart` - Price level entity
- `lib/home/domain/repository/home_repository.dart` - Add gauge methods
- `lib/home/domain/usecases/watch_price_gauge.dart` - Listen to gauge changes
- `lib/home/domain/usecases/boost_sell_price.dart` - Boost price use case

#### Data Layer:

- `lib/home/data/models/price_gauge_model.dart` - Gauge model
- `lib/home/data/models/price_level_model.dart` - Level model
- `lib/home/data/datasource/home_source_firestore.dart` - Add gauge methods
- `lib/home/data/repository/home_repository_impl.dart` - Implement methods

#### Presentation Layer:

- `lib/home/presentation/widgets/price_gauge_widget.dart` - Gauge CustomPaint
- `lib/home/presentation/widgets/price_level_card.dart` - Green card with message
- `lib/home/presentation/widgets/boost_button_widget.dart` - Boost button
- `lib/home/presentation/screens/home_screen.dart` - Updated UI
- `lib/home/presentation/state/cubit/home_state.dart` - Add gauge state
- `lib/home/presentation/state/cubit/home_cubit.dart` - Add gauge logic

---

## 🎨 UI Components

### 1. Price Gauge (CustomPaint)

```
     ╱──────╲
   ╱  ══════  ╲
  │ ⟲ ──────→ │
  │ ⟲ ──────→ │
   ╲  ══════  ╱
     ╲──────╱
      39,000€
```

**Features:**

- Semi-circular gauge (180°)
- 6 colored sections
- Animated needle pointing to current level
- Current price displayed below

### 2. Price Level Card

```
┌─────────────────────────────────────┐
│  💡 [Light bulb icon]               │
│                                     │
│  Votre prix se situe légèrement    │
│  au dessus du prix du marché.      │
│                                     │
└─────────────────────────────────────┘
```

**Features:**

- Green background (#ACDB7F to #48B243 gradient)
- Light bulb icon
- Dynamic message based on price level
- Rounded corners

### 3. BOOST Button

```
┌─────────────────────┐
│  ⚡ BOOST           │
└─────────────────────┘
```

**Features:**

- Yellow/gold gradient background
- Lightning bolt icon
- Confirmation dialog on tap
- Disabled if price would be too low

---

## 🔄 User Flow

1. **User opens "Gérer mon offre" screen**

   - App listens to `/config/priceGauge` in real-time
   - Calculates which level user's price falls into
   - Displays gauge with needle pointing to level
   - Shows corresponding message in green card

2. **User taps BOOST button**

   - Confirmation dialog appears:

     ```
     Confirmer le boost de prix ?

     Votre prix actuel: 39,900€
     Nouveau prix: 35,900€
     Réduction: 4,000€ (-10%)

     [Annuler]  [Confirmer]
     ```

3. **User confirms boost**

   - API call to `boostSell`
   - If successful: Price updated, gauge animates to new position
   - If error: Show error message (e.g., "Prix trop bas")

4. **Real-time updates**
   - If admin changes gauge config in backoffice
   - App immediately reflects new levels/colors/messages
   - No app restart needed

---

## ✅ Testing Checklist

### Backend

- [ ] `boostSell` API reduces price by correct percentage
- [ ] Price is rounded to nearest 100 correctly
- [ ] API prevents price from going below minimum
- [ ] Audit log is created in Firestore
- [ ] Email notification is sent
- [ ] `updatePriceGauge` API validates admin credentials
- [ ] Gauge configuration is updated in Firestore
- [ ] History is saved correctly

### Mobile App

- [ ] Gauge displays correctly with 6 color levels
- [ ] Needle points to correct level based on price
- [ ] Message updates based on price level
- [ ] BOOST button shows confirmation dialog
- [ ] BOOST button is disabled when price would be too low
- [ ] Price updates after successful boost
- [ ] Gauge animates smoothly to new position
- [ ] Real-time updates work when gauge config changes
- [ ] Works offline (shows cached gauge config)

### Backoffice

- [ ] New tab is accessible to admins only
- [ ] Form loads with current configuration
- [ ] Validation prevents invalid values
- [ ] Save button updates Firestore via API
- [ ] Success/error messages are displayed
- [ ] Changes reflect immediately in mobile app

---

## 🚀 Deployment Steps

1. **Deploy Backend APIs**

   ```bash
   cd depotcamp_apis/functions
   firebase deploy --only functions:boostSell,functions:updatePriceGauge
   ```

2. **Create Firestore Document**

   - Run initial setup script
   - Verify document structure

3. **Update Security Rules**

   ```javascript
   match /config/priceGauge {
     allow read: if true;
     allow write: if false;
   }
   ```

4. **Deploy Mobile App**

   ```bash
   cd DepotCamp
   flutter build apk --release
   # or
   flutter build ios --release
   ```

5. **Deploy Backoffice**
   - Add new tab
   - Test in staging
   - Deploy to production

---

**End of Document**
