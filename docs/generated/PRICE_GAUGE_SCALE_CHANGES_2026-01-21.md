# Price Gauge Scale Changes

**Date:** 2026-01-21  
**Type:** Feature Update  
**Status:** Completed  

## Overview

Major changes to the price gauge scale implementation affecting the mobile app, backoffice, and Firebase Cloud Functions API.

## Summary of Changes

### 1. New Gauge-Level `minPrice` and `maxPrice` Fields

Added two new configuration fields at the gauge level:
- **`minPrice`**: Determines the extreme left position of the needle (default: 0)
- **`maxPrice`**: Determines the extreme right position of the needle (default: 100000)

These values control the entire range of the gauge scale and determine where the needle points based on the `sellPrice`.

### 2. Needle Positioning Logic Changed

**Before:**
- Needle position was calculated based on which price level the `sellPrice` fell into
- Each level had its own arc segment, and the needle moved within that segment

**After:**
- Needle position is now calculated purely based on `sellPrice` relative to `minPrice` and `maxPrice`
- Formula: `progress = (clampedPrice - minPrice) / (maxPrice - minPrice)`
- If `sellPrice < minPrice`: needle points to extreme left (minPrice)
- If `sellPrice > maxPrice`: needle points to extreme right (maxPrice)

### 3. Price Level Zones Are Now Decorative Only

**Before:**
- Price levels controlled both the colored zones AND the needle positioning

**After:**
- Price levels only control:
  - **Colored zones**: Each level is drawn equally along the arc (1/6 of the arc each)
  - **Message display**: Uses `getLevelForNeedlePosition()` to show the message corresponding to the colored zone the needle is pointing to
- Price levels no longer affect needle positioning

### 3.1 Message Display Logic (Important)

The message displayed above the gauge now uses `getLevelForNeedlePosition()` instead of `getLevelForPrice()`:

- **`getLevelForPrice()`**: Returns null if price doesn't fall within any level's minPrice/maxPrice range
- **`getLevelForNeedlePosition()`**: Returns the level based on the needle's position on the arc

Since levels are drawn equally (1/6 each), the method:
1. Calculates progress (0-1) based on price relative to gauge's minPrice/maxPrice
2. Determines which level segment (1-6) the needle falls into
3. Returns that level - **never returns null**

This ensures the message always matches the visual colored zone the needle is pointing to.

### 4. Text Labels Removed

Removed the curved text labels ("Express", "Bien placé", "Hors marché", "Miracle") that were displayed around the gauge arc.

### 5. Min/Max Price Labels Added

Added text labels below the arc endpoints:
- **Left side**: Shows formatted `minPrice` (e.g., "0€", "10K€")
- **Right side**: Shows formatted `maxPrice` (e.g., "100K€", "1M€")

### 6. Smooth Needle Animation

Implemented smooth animation for the needle when:
- The price slider is moved
- The `sellPrice` is updated from the backoffice
- Animation uses `Curves.easeOutCubic` with 400ms duration

### 7. Overlap Validation Removed

Removed the validation that prevented price levels from overlapping, since levels are now purely decorative and don't affect needle positioning.

---

## Files Modified

### Mobile App (`DepotCamp`)

| File | Changes |
|------|---------|
| `lib/home/domain/entities/price_gauge.dart` | Added `minPrice` and `maxPrice` fields |
| `lib/home/data/models/price_gauge_model.dart` | Updated to parse `minPrice` and `maxPrice` from Firestore |
| `lib/home/presentation/widgets/price_gauge_widget.dart` | Complete rewrite with new logic |

### Backoffice (`depotcamp_backoffice`)

| File | Changes |
|------|---------|
| `lib/repository/price_gauge.dart` | Added `minPrice` and `maxPrice` fields |
| `lib/ui/widgets/price_gauge_content.dart` | Added input fields for min/max price, removed overlap validation |
| `lib/state/client/client_cubit.dart` | Added `updateGaugeMinPrice()` and `updateGaugeMaxPrice()` methods |
| `lib/repository/admin_repository.dart` | Updated `updatePriceGauge()` to include min/max price |

### API (`depotcamp_apis`)

| File | Changes |
|------|---------|
| `functions/updatePriceGauge.js` | Added minPrice/maxPrice validation and storage, removed overlap validation |

---

## Firestore Data Structure

### `/config/priceGauge` Document

```json
{
  "boostPercentage": 10,
  "minPrice": 0,
  "maxPrice": 100000,
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp",
  "updatedBy": "admin@example.com"
}
```

### Subcollection: `/config/priceGauge/levels/{levelId}`

```json
{
  "name": "lowest",
  "order": 1,
  "minPrice": 0,
  "maxPrice": 10000,
  "message": "Your price level message here",
  "colorCode": "#FF5722"
}
```

---

## Backoffice UI Changes

The "Plage de Prix de la Jauge" (Price Range of Gauge) section was added below the "Pourcentage de Boost" section:

- **Prix Minimum (€)**: Text field for entering the gauge's minimum price
- **Prix Maximum (€)**: Text field for entering the gauge's maximum price

Both fields are displayed in the same row.

---

## API Request Format

### `updatePriceGauge` Endpoint

**Request Body:**
```json
{
  "adminUid": "admin-uid-here",
  "boostPercentage": 10,
  "minPrice": 0,
  "maxPrice": 100000,
  "levels": [
    {
      "name": "lowest",
      "order": 1,
      "minPrice": 0,
      "maxPrice": 10000,
      "message": "Message for lowest level",
      "colorCode": "#FF5722"
    }
    // ... 6 levels total
  ]
}
```

---

## Verification Steps

1. **Mobile App:**
   - Open the app and navigate to the home screen
   - Verify the gauge displays with colored zones
   - Verify the needle position corresponds to the `sellPrice` relative to `minPrice`/`maxPrice`
   - Move the price slider and verify smooth needle animation
   - Verify `minPrice` and `maxPrice` labels appear below the arc

2. **Backoffice:**
   - Navigate to the Price Gauge tab
   - Verify the new "Plage de Prix de la Jauge" section appears
   - Update `minPrice` and `maxPrice` values
   - Save and verify changes are reflected in the mobile app immediately

3. **API:**
   - Send a request with `minPrice` and `maxPrice` to the `updatePriceGauge` endpoint
   - Verify the values are stored correctly in Firestore

---

## Deployment Status

- ✅ Mobile app code updated
- ✅ Backoffice code updated
- ✅ API deployed to `depot-camp---dev`
  - Function URL: `https://us-central1-depot-camp---dev.cloudfunctions.net/updatePriceGauge`

---

## Post-Deployment Actions Required

1. **Initialize Firestore Data**: If not already present, add `minPrice: 0` and `maxPrice: 100000` to the `/config/priceGauge` document in Firestore:

   ```javascript
   // In Firebase Console or via script
   await firebase.firestore()
     .collection('config')
     .doc('priceGauge')
     .update({
       minPrice: 0,
       maxPrice: 100000
     });
   ```

2. **Test the complete flow** from backoffice to mobile app.

---

## Impact Analysis

| Component | Impact |
|-----------|--------|
| Mobile App | Needle positioning logic completely changed; requires testing |
| Backoffice | New input fields added; validation rules relaxed |
| API | New fields added with validation; backward compatible |
| Firestore | New fields added to existing document; backward compatible |

---

## Rollback Plan

If issues arise:
1. Revert the mobile app widget to use the old level-based needle positioning
2. Revert the API to the previous version
3. The Firestore data can keep the new fields as they are optional

---

*Documentation generated by Cursor AI*
