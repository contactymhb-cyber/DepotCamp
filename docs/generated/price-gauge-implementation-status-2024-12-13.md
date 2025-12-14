# Price Gauge Implementation Status

**Date:** December 13, 2024  
**Status:** Partial Implementation Complete  
**Remaining Work:** Listed below

---

## ✅ Completed

### 1. Documentation
- ✅ Complete implementation guide created
- ✅ Firestore structure documented  
- ✅ API specifications documented

### 2. Backend APIs (`depotcamp_apis`)
- ✅ `boostSell.js` - Created and exported
- ✅ `updatePriceGauge.js` - Created and exported
- ✅ Both functions added to `index.js`

**To Deploy:**
```bash
cd depotcamp_apis/functions
firebase deploy --only functions:boostSell,functions:updatePriceGauge
```

### 3. Mobile App - Domain Layer
- ✅ `lib/home/domain/entities/price_level.dart`
- ✅ `lib/home/domain/entities/price_gauge.dart`
- ✅ `lib/home/domain/repository/home_repository.dart` - Added methods

### 4. Mobile App - Data Layer
- ✅ `lib/home/data/models/price_level_model.dart`
- ✅ `lib/home/data/models/price_gauge_model.dart`
- ✅ `lib/home/data/datasource/home_source_firestore.dart` - Added `watchPriceGauge()`
- ✅ `lib/home/data/datasource/home_source_api.dart` - Added `boostSellPrice()`

---

## 🚧 Remaining Tasks

### 1. Environment Configuration

**File:** `lib/app/presentation/environment.dart`

Add the `apiBoostSell` property to the `_APIS` class:

```dart
class _APIS {
  // ... existing properties ...
  
  String get apiBoostSell => "https://your-region-project.cloudfunctions.net/boostSell";
}
```

### 2. Repository Implementation

**File:** `lib/home/data/repository/home_repository_impl.dart`

Add these two methods:

```dart
@override
Stream<PriceGauge?> watchPriceGauge() {
  try {
    return _homeSourceFirestore.watchPriceGauge();
  } catch (e) {
    debugPrint("Error watching price gauge: $e");
    return Stream.value(null);
  }
}

@override
Future<Either<Failure, String>> boostSellPrice(String uid) async {
  try {
    final String result = await _homeSourceApi.boostSellPrice(uid);
    return Right(result);
  } on Exception catch (e) {
    debugPrint("Error boosting sell price: $e");
    return Left(UnknownFailure(message: e.toString()));
  }
}
```

### 3. Use Cases

**Create:** `lib/home/domain/usecases/watch_price_gauge.dart`

```dart
import "package:depotcamp/core/domain/usecases/usecase_master.dart";
import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseWatchPriceGauge implements UseCaseStreamNoParams<PriceGauge?> {
  final HomeRepository _repository;

  UseCaseWatchPriceGauge({required HomeRepository repository})
      : _repository = repository;

  @override
  Stream<PriceGauge?> call() => _repository.watchPriceGauge();
}
```

**Create:** `lib/home/domain/usecases/boost_sell_price.dart`

```dart
import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/usecase_master.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseBoostSellPrice implements UseCaseFutureEither<Failure, String, String> {
  final HomeRepository _repository;

  UseCaseBoostSellPrice({required HomeRepository repository})
      : _repository = repository;

  @override
  Future<Either<Failure, String>> call(String uid) => _repository.boostSellPrice(uid);
}
```

### 4. Presentation - State Management

**Update:** `lib/home/presentation/state/cubit/home_state.dart`

Add these fields to the state class:

```dart
final PriceGauge? priceGauge;
final bool boostingSellPrice;
```

**Update:** `lib/home/presentation/state/cubit/home_cubit.dart`

Add these methods:

```dart
void _watchPriceGauge() {
  _priceGaugeSubscription = _useCaseWatchPriceGauge().listen(
    (PriceGauge? gauge) {
      emit(state.copyWith(priceGauge: gauge));
    },
  );
}

Future<void> boostSellPrice() async {
  final String? uid = _firebaseAuth.currentUser?.uid;
  if (uid == null) return;

  emit(state.copyWith(boostingSellPrice: true));

  final Either<Failure, String> result = await _useCaseBoostSellPrice(uid);

  result.fold(
    (Failure failure) {
      emit(state.copyWith(
        boostingSellPrice: false,
        alertFailure: failure.message ?? "Erreur lors du boost",
      ));
    },
    (String success) {
      emit(state.copyWith(
        boostingSellPrice: false,
        alertSuccess: success,
      ));
    },
  );
}
```

### 5. Presentation - Widgets

These widgets need to be created from scratch. Due to complexity, I recommend:

**Option A: Simple Implementation (Quick)**
- Add gauge as a simple colored bar/progress indicator
- Add message in a Card widget
- Add BOOST button with confirmation dialog

**Option B: Full Implementation (As Designed)**  
- `lib/home/presentation/widgets/price_gauge_widget.dart` - CustomPaint semicircular gauge
- `lib/home/presentation/widgets/price_level_card_widget.dart` - Green gradient card
- `lib/home/presentation/widgets/boost_button_widget.dart` - Yellow boost button

### 6. Home Screen UI Update

**File:** `lib/home/presentation/screens/home_screen.dart`

Add between the price slider and "Rachat immédiat" section:

```dart
// Price Gauge Section
if (state.priceGauge != null && client.sellPrice != null)
  Column(
    children: <Widget>[
      // Gauge Widget
      PriceGaugeWidget(
        currentPrice: client.sellPrice!,
        priceGauge: state.priceGauge!,
      ),
      
      verticalSpace(16),
      
      // Price Level Message Card
      PriceLevelCardWidget(
        priceLevel: state.priceGauge!.getLevelForPrice(client.sellPrice!),
      ),
      
      verticalSpace(16),
      
      // Boost Button
      BoostButtonWidget(
        onPressed: () {
          // Show confirmation dialog
          _showBoostConfirmationDialog(client.sellPrice!);
        },
        loading: state.boostingSellPrice,
        disabled: isSold,
      ),
      
      verticalSpace(20),
    ],
  ),
```

### 7. Dependency Injection

**File:** `lib/home/home_injection.dart`

Add:

```dart
// Use cases
getIt.registerLazySingleton<UseCaseWatchPriceGauge>(
  () => UseCaseWatchPriceGauge(repository: getIt<HomeRepository>()),
);

getIt.registerLazySingleton<UseCaseBoostSellPrice>(
  () => UseCaseBoostSellPrice(repository: getIt<HomeRepository>()),
);
```

### 8. Firestore Setup

Create the initial document:

```javascript
// Run in Firebase Console or Admin SDK
db.collection('config').doc('priceGauge').set({
  boostPercentage: 10,
  levels: [
    {
      name: 'lowest',
      order: 1,
      minPrice: 0,
      maxPrice: 10000,
      message: 'Prix le plus bas, nous vous conseillons d\'augmenter le prix pour qu\'il soit au moins dans la moyenne.',
      colorCode: '#8B0000'
    },
    {
      name: 'low',
      order: 2,
      minPrice: 10001,
      maxPrice: 20000,
      message: 'Prix bas, nous vous conseillons d\'augmenter le prix pour qu\'il soit au moins dans la moyenne.',
      colorCode: '#FF0000'
    },
    {
      name: 'medium',
      order: 3,
      minPrice: 20001,
      maxPrice: 30000,
      message: 'Prix moyen, envisagez d\'augmenter légèrement le prix.',
      colorCode: '#FFA500'
    },
    {
      name: 'average',
      order: 4,
      minPrice: 30001,
      maxPrice: 40000,
      message: 'Prix moyen, de nombreuses voitures sont vendues autour de ce prix.',
      colorCode: '#FFD700'
    },
    {
      name: 'good',
      order: 5,
      minPrice: 40001,
      maxPrice: 50000,
      message: 'Bon prix, votre voiture peut prendre un peu de temps à se vendre, mais c'est une bonne affaire.',
      colorCode: '#228B22'
    },
    {
      name: 'excellent',
      order: 6,
      minPrice: 50001,
      maxPrice: 999999,
      message: 'Excellent prix, votre voiture sera vendue en un rien de temps.',
      colorCode: '#00FF00'
    }
  ],
  createdAt: firebase.firestore.FieldValue.serverTimestamp(),
  updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
  updatedBy: 'system',
  history: []
});
```

---

## 📝 Quick Start Checklist

1. [ ] Deploy backend APIs
2. [ ] Create Firestore document
3. [ ] Update environment.dart with API URL
4. [ ] Complete repository implementation
5. [ ] Create use cases
6. [ ] Update state management
7. [ ] Create presentation widgets (or use simple version)
8. [ ] Update home screen UI
9. [ ] Update dependency injection
10. [ ] Test end-to-end

---

## 🧪 Testing

After completion:
- [ ] Test gauge displays correctly
- [ ] Test boost button with confirmation
- [ ] Test boost API call
- [ ] Test price update after boost
- [ ] Test minimum price validation
- [ ] Test real-time updates from backoffice

---

**For questions or issues, refer to the main implementation guide in `price-gauge-implementation-2024-12-13.md`**

