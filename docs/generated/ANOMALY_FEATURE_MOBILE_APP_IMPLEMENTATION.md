# Anomaly Feature - Mobile App Implementation Documentation

## Overview

The anomaly feature in the DepotCamp mobile app allows clients to view vehicle anomalies detected by the workshop during inspection. Clients receive push notifications when new anomalies are added or updated, and can view detailed information including images.

## Architecture

The feature follows clean architecture principles with three layers:

### 1. Domain Layer (`lib/anomaly/domain/`)

**Entities:**
- `Anomaly`: Represents a vehicle anomaly with properties like id, title, imageUrl, clientEmail, clientUid, readByClient, createdAt, createdBy, and updatedAt

**Repository Interface:**
- `AnomalyRepository`: Defines methods for anomaly operations
  - `watchAnomalies(clientUid)`: Real-time stream of anomalies
  - `watchUnreadCount(clientUid)`: Real-time stream of unread count
  - `markAsRead(anomalyId, clientUid)`: Mark anomaly as read

**Use Cases:**
- `UseCaseWatchAnomalies`: Watches anomalies for a client
- `UseCaseWatchUnreadCount`: Watches unread anomaly count
- `UseCaseMarkAnomalyAsRead`: Marks an anomaly as read

### 2. Data Layer (`lib/anomaly/data/`)

**Models:**
- `AnomalyModel`: Extends `Anomaly` entity with Firestore serialization

**Data Sources:**
- `AnomalySourceFirestore`: Handles Firestore operations
  - Real-time listeners for anomalies and unread count
  - Direct Firestore updates for marking as read

**Repository Implementation:**
- `AnomalyRepositoryImpl`: Implements `AnomalyRepository` interface

### 3. Presentation Layer (`lib/anomaly/presentation/`)

**State Management (Cubit):**
- `AnomalyCubit`: Manages anomaly state
  - Initializes real-time listeners
  - Handles mark as read operations
  - Simulates refresh with fake loading (1-3s random delay)

**States:**
- `AnomalyState.initial()`: Initial state
- `AnomalyState.loading()`: Loading anomalies
- `AnomalyState.loaded(anomalies, unreadCount)`: Anomalies loaded
- `AnomalyState.error(message)`: Error occurred

**Screens:**
- `AnomalyScreen`: Main screen displaying anomalies list

**Widgets:**
- `AnomalyItemWidget`: Individual anomaly item with title and camera icon
- `AnomalyEmptyWidget`: Shown when no anomalies exist
- `AnomalyLoadingWidget`: Loading indicator

## Features

### 1. Real-time Data Sync

Anomalies are synced in real-time using Firestore listeners:

```dart
// Automatically updates when anomalies are added/updated/deleted
Stream<List<Anomaly>> watchAnomalies(String clientUid) {
  return _firestore
    .collection("anomalies")
    .where("clientUid", isEqualTo: clientUid)
    .orderBy("createdAt", descending: true)
    .snapshots()
    .map((snapshot) => /* parse to AnomalyModel */);
}
```

### 2. Unread Badge Count

The app tracks unread anomalies:

```dart
Stream<int> watchUnreadCount(String clientUid) {
  return _firestore
    .collection("anomalies")
    .where("clientUid", isEqualTo: clientUid)
    .where("readByClient", isEqualTo: false)
    .snapshots()
    .map((snapshot) => snapshot.size);
}
```

This count can be displayed as a badge on the anomaly tab icon.

### 3. Mark as Read

When a user taps an anomaly or views its image, it's automatically marked as read:

```dart
Future<void> markAsRead(String anomalyId, String clientUid) async {
  await _firestore
    .collection("anomalies")
    .doc(anomalyId)
    .update({"readByClient": true});
}
```

### 4. Image Viewer

Images are displayed using the `photo_view` package with zoom capabilities:

```dart
PhotoView(
  imageProvider: NetworkImage(anomaly.imageUrl),
  minScale: PhotoViewComputedScale.contained,
  maxScale: PhotoViewComputedScale.covered * 2,
  // ... configuration
)
```

### 5. Refresh Button

The screen includes a refresh button with fake loading (1-3s random) to provide user feedback while Firestore listeners handle real-time updates:

```dart
Future<void> refresh() async {
  final int delaySeconds = math.Random().nextInt(3) + 1;
  await Future.delayed(Duration(seconds: delaySeconds));
  // Firestore listeners automatically update the data
}
```

## Push Notifications

### Notification Handling

Anomaly notifications are handled in `notification_service.dart`:

```dart
static void _navigateBasedOnData(Map<String, dynamic> data) {
  if (data["type"] == "anomaly") {
    // Navigate to anomaly screen
    appRouter.push(
      const AppHostRoute(
        children: <PageRouteInfo>[AnomalyRoute()]
      )
    );
  }
  // ... other notification types
}
```

### Notification Format

When the backoffice creates or updates an anomaly, the Firebase Function sends:

```json
{
  "notification": {
    "title": "❌ Anomalie Détectée",
    "body": "Pneu avant gauche dégonflé"
  },
  "data": {
    "type": "anomaly",
    "anomalyId": "xyz123",
    "clientUid": "abc456"
  }
}
```

Clicking the notification:
- Opens the app (if closed/backgrounded)
- Navigates to the anomaly screen
- Shows the list of all anomalies

## User Interface

### Screen Layout

```
┌─────────────────────────┐
│   Anomalie détectée(s)  │  ← AppBar
├─────────────────────────┤
│                         │
│   [Logo Placeholder]    │  ← Header section
│                         │
│  Anomalie détectée(s)   │
│                         │
│ Liste des problèmes...  │
├─────────────────────────┤
│                         │
│  ┌─────────────────┐   │
│  │ X  Title    📷 │   │  ← Anomaly item
│  └─────────────────┘   │
│                         │
│  ┌─────────────────┐   │
│  │ X  Title    📷 │   │
│  └─────────────────┘   │
│                         │
│         ...             │
│                         │
├─────────────────────────┤
│   [Actualiser Button]   │  ← Refresh button
└─────────────────────────┘
```

### Anomaly Item

Each item shows:
- ❌ Red X icon (left)
- Anomaly title (center)
- 📷 Camera icon button (right)

Tapping the item marks it as read.
Tapping the camera icon opens the image viewer.

### Empty State

When no anomalies exist:
```
      ✅ (green checkmark icon)
   Aucune anomalie détectée
         Tout va bien!
```

## Dependency Injection

All dependencies are registered in `anomaly_injection.dart`:

```dart
void setupAnomalyInjection() {
  // Data sources
  getIt.registerLazySingleton<AnomalySourceFirestore>(...);
  
  // Repository
  getIt.registerLazySingleton<AnomalyRepository>(...);
  
  // Use cases
  getIt.registerLazySingleton<UseCaseWatchAnomalies>(...);
  getIt.registerLazySingleton<UseCaseWatchUnreadCount>(...);
  getIt.registerLazySingleton<UseCaseMarkAnomalyAsRead>(...);
  
  // Cubit
  getIt.registerFactory<AnomalyCubit>(...);
}
```

This is called in `app_dependency_tree.dart` during app initialization.

## Navigation

The anomaly screen is integrated into the app's bottom navigation:

```dart
enum AppTab {
  home,
  chat,
  referral,
  location,
  mode,
  notifications,
  anomaly,  // New tab
}
```

Route configuration:
```dart
MaterialRoute(
  page: AnomalyRoute.page,
  maintainState: false,
  path: "anomaly",
),
```

## State Management Flow

```
User opens anomaly screen
         ↓
AnomalyCubit.initialize(clientUid)
         ↓
    ┌────────────────┐
    │ Firestore      │
    │ Listeners      │
    │ Start          │
    └────────────────┘
         ↓
    ┌────────────────┐
    │ Real-time      │
    │ Updates        │
    └────────────────┘
         ↓
UI automatically updates
         ↓
User taps anomaly/image
         ↓
markAsRead() called
         ↓
Firestore updates
         ↓
Listener triggers
         ↓
UI updates (unread count decreases)
```

## Firestore Security Rules

Clients can:
- **Read** their own anomalies
- **Update** only the `readByClient` field of their own anomalies

```javascript
match /anomalies/{anomalyId} {
  allow read: if request.auth != null && 
                 resource.data.clientUid == request.auth.uid;
  
  allow update: if request.auth != null && 
                   resource.data.clientUid == request.auth.uid &&
                   request.resource.data.diff(resource.data).affectedKeys()
                     .hasOnly(['readByClient']);
  
  allow create, delete: if false; // Only admins via Functions
}
```

## Firebase Functions Integration

While the mobile app directly updates Firestore for marking as read, there's also a Firebase Function available for additional validation:

```dart
// Optional: Use Firebase Function instead of direct Firestore update
final markAnomalyAsRead = FirebaseFunctions.instance
  .httpsCallable('markAnomalyAsRead');

await markAnomalyAsRead({
  'anomalyId': anomalyId,
  'clientUid': clientUid,
});
```

## Testing

### Unit Tests

Test use cases and repository:
```dart
test('watchAnomalies returns stream of anomalies', () async {
  final stream = repository.watchAnomalies('test-uid');
  expect(stream, emits(isA<List<Anomaly>>()));
});
```

### Widget Tests

Test UI components:
```dart
testWidgets('shows empty state when no anomalies', (tester) async {
  await tester.pumpWidget(AnomalyEmptyWidget());
  expect(find.text('Aucune anomalie détectée'), findsOneWidget);
});
```

### Integration Tests

Test complete flow:
1. Open anomaly screen
2. Verify anomalies load
3. Tap anomaly to mark as read
4. View image
5. Test refresh button

## Performance Considerations

1. **Image Loading**: Images are loaded on-demand using `NetworkImage` with caching
2. **Real-time Listeners**: Properly disposed when screen is closed
3. **Pagination**: Not implemented yet (assumes < 100 anomalies per client)
4. **Memory**: Images are not cached in memory, loaded fresh each time

## Future Enhancements

Potential improvements:
- [ ] Image caching for offline viewing
- [ ] Filter by read/unread status
- [ ] Search anomalies by title
- [ ] Pagination for large lists
- [ ] Anomaly resolution acknowledgment
- [ ] Export anomalies as PDF report

## Dependencies

Required packages (already in `pubspec.yaml`):
- `cloud_firestore`: Firestore database
- `firebase_auth`: Authentication
- `firebase_messaging`: Push notifications
- `flutter_bloc`: State management
- `freezed`: Code generation for state classes
- `get_it`: Dependency injection
- `auto_route`: Navigation
- `photo_view`: Image viewer with zoom
- `equatable`: Value equality

## Troubleshooting

### Anomalies not loading
- Check Firestore security rules
- Verify user is authenticated
- Check console for Firestore errors

### Notifications not working
- Verify FCM token is saved in `fcmTokens` collection
- Check notification permissions
- Review `notification_service.dart` logs

### Images not displaying
- Verify Firebase Storage rules allow read access
- Check image URL is valid
- Ensure internet connection

### Unread count not updating
- Verify `readByClient` field is being updated
- Check Firestore listener is active
- Review console logs

## Support

For questions or issues:
1. Check this documentation
2. Review code comments
3. Check Firebase Console logs
4. Contact development team

## Summary

The anomaly feature provides a complete solution for displaying vehicle anomalies to clients with:
- ✅ Real-time data synchronization
- ✅ Push notifications with deep linking
- ✅ Read/unread tracking
- ✅ Image viewing with zoom
- ✅ Clean architecture
- ✅ Proper error handling
- ✅ User-friendly interface

All implementation is complete and ready to use!
