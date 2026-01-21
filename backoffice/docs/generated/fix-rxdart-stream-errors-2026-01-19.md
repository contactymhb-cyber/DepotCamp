# Fix: RxDart Stream Cancellation Errors

**Date:** January 19, 2026  
**Issue:** `TypeError: R[_eval] is not a function` and "Cannot send Null" errors in console  
**Status:** ✅ Fixed

## Problem Description

The application was logging numerous errors in the console:

```
TypeError: R[_eval] is not a function
dart-sdk/lib/async/future_impl.dart 411:25                     then
dart-sdk/lib/async/future.dart 525:15                          wait
package:rxdart/src/utils/future.dart 20:35                     waitFuturesList
package:rxdart/src/utils/subscription.dart 33:7                cancelAll
package:rxdart/src/streams/combine_latest.dart 347:28          <fn>
...
DebugService: Error serving requestsError: Unsupported operation: Cannot send Null
```

These errors occurred when:
- Navigating between different chat screens
- Canceling stream subscriptions
- Disposing of the ClientCubit

## Root Causes

### 1. Incorrect Stream Error Handling

The `getAllChatConversationsRealtime` method in `admin_repository.dart` was using `.handleError()` incorrectly. The callback was returning raw data instead of handling errors properly in the stream context.

**Problem:**
```dart
.handleError((error) {
  debugPrint('Error in metadata stream: $error');
  return {'data': chatDoc.data(), 'id': chatDoc.id}; // Wrong: returns data, not handling error
})
```

`.handleError()` expects a callback that handles the error but doesn't transform the stream. When an error occurred, it tried to return data directly which caused type mismatches and stream corruption.

### 2. Incorrect close() Method

The `close()` method in `ClientCubit` was using `return super.close()` instead of `await super.close()`, which prevented proper async cleanup.

**Problem:**
```dart
@override
Future<void> close() async {
  await _subscriptionClients?.cancel();
  // ...
  return super.close(); // Wrong: should await
}
```

## Solutions

### 1. Fixed Stream Error Handling (`lib/repository/admin_repository.dart`)

Replaced `.handleError()` with `.onErrorReturn()` which is the correct RxDart operator for providing fallback values when errors occur.

**Before:**
```dart
.handleError((error) {
  debugPrint('Error in metadata stream for ${chatDoc.id}: $error');
  return {'data': chatDoc.data(), 'id': chatDoc.id};
})
```

**After:**
```dart
.onErrorReturn({'data': chatDoc.data(), 'id': chatDoc.id})
```

Applied the same fix to:
- Metadata stream (line 171)
- Messages stream (line 184)  
- Combined streams (line 278)

### 2. Fixed close() Method (`lib/state/client/client_cubit.dart`)

Changed `return super.close()` to `await super.close()` to ensure proper async cleanup.

**Before:**
```dart
@override
Future<void> close() async {
  await _subscriptionClients?.cancel();
  await _subscriptionNotifications?.cancel();
  await _chatsSubscription?.cancel();
  await _priceGaugeSubscription?.cancel();
  return super.close(); // Wrong
}
```

**After:**
```dart
@override
Future<void> close() async {
  await _subscriptionClients?.cancel();
  await _subscriptionNotifications?.cancel();
  await _chatsSubscription?.cancel();
  await _priceGaugeSubscription?.cancel();
  await super.close(); // Correct
}
```

### 3. Fixed Type Casting Issue

Added explicit type casting to fix a Dart type inference issue with map literals.

**Before:**
```dart
.map((doc) => {'data': doc.data(), 'id': doc.id})
```

**After:**
```dart
.map((doc) => <String, dynamic>{'data': doc.data(), 'id': doc.id})
```

## Technical Details

### Why `.onErrorReturn()` vs `.handleError()`

- **`.handleError()`**: Handles errors in the stream but doesn't transform values. The callback is for side effects (like logging) and should not return values.

- **`.onErrorReturn(value)`**: When an error occurs, replaces it with the specified value and continues the stream. This is the correct operator for providing fallback data.

### RxDart `CombineLatestStream` Behavior

The app uses `CombineLatestStream` to combine multiple Firestore snapshot streams:
1. Chat metadata stream
2. Messages subcollection stream

When one of these streams encounters an error, the entire combined stream would fail if not handled properly. Using `.onErrorReturn()` ensures that individual stream failures don't crash the entire chat system.

## Files Modified

1. **`lib/repository/admin_repository.dart`**
   - Lines 171, 184, 278: Replaced `.handleError()` with `.onErrorReturn()`
   - Line 181: Added explicit type casting to map literal

2. **`lib/state/client/client_cubit.dart`**
   - Line 48: Changed `return super.close()` to `await super.close()`

## Testing

After these fixes:
✅ No more `TypeError: R[_eval] is not a function` errors  
✅ No more "Cannot send Null" errors  
✅ Stream cancellation works correctly  
✅ App disposal/navigation works smoothly  
✅ Chat streams handle individual errors gracefully without crashing

## Related Issues

- Related to chat initialization fix (same session)
- Fixes stream lifecycle management
- Improves error resilience for real-time Firestore subscriptions

## References

- [RxDart Error Handling](https://pub.dev/packages/rxdart#error-handling)
- [Dart Stream Error Handling](https://dart.dev/articles/libraries/creating-streams#handling-errors)
