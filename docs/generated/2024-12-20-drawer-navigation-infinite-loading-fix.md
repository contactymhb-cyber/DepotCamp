# Critical Fix: Drawer Navigation and Infinite Loading After Notification Click

**Date:** 2024-12-20  
**Type:** Critical Bug Fix  
**Status:** Completed

## Overview

Fixed a critical bug where drawer items "Gérer mon offre" (Home) and "Gérer ma cellule" (Mode) showed white screens with infinite loading indicators after clicking notifications. This issue was caused by improperly closing a singleton Cubit in a screen's dispose method.

## Problem Description

### User Report
After clicking a chat notification and successfully navigating to the chat screen, when the user opened the drawer and tried to navigate to:
- "Gérer mon offre" (Home screen)
- "Gérer ma cellule" (Mode screen)

**Result:** White screen with an infinite loading indicator at the top, while all other drawer items worked correctly.

### Symptoms
- ✅ Chat notification navigation worked
- ✅ Other drawer items (Live Chat, Parrainage, Localiser mon véhicule, Notifications, Détecteur d'anomalie) worked fine
- ❌ Home and Mode screens showed infinite loading
- ❌ Loading indicator never disappeared

## Root Cause Analysis

### Investigation Path

1. **Initial Hypothesis (INCORRECT)**: Route type inconsistency
   - Initially suspected that using `AutoRoute` for HomeRoute vs `MaterialRoute` for others caused the issue
   - Changed all routes to `MaterialRoute` with `maintainState: false`
   - **Result:** Did not fix the issue

2. **Deeper Investigation**: Stream subscriptions and state management
   - Examined `HomeCubit` which manages client data for both Home and Mode screens
   - Found that `HomeScreen` and `ModeScreen` both depend on `HomeCubit.state.client`
   - Both screens show loading indicator when `state.loading == true`

3. **Critical Discovery (ROOT CAUSE)**:
   - Found in `AppHostScreen.dispose()` (line 86):
     ```dart
     GetIt.I<HomeCubit>().close();
     ```
   - `HomeCubit` is registered as a **singleton** in dependency injection
   - When `pushAndPopUntil` is called during notification navigation:
     1. Old `AppHostScreen` is disposed
     2. `dispose()` closes the singleton `HomeCubit`
     3. New `AppHostScreen` is created
     4. New screen tries to use the same singleton `HomeCubit`
     5. **But the Cubit is already closed and can't emit new states!**
     6. `initState()` calls `watchClient()` which sets `loading: true`
     7. Stream never emits because Cubit is closed
     8. **Result: Infinite loading**

### Why Only Home and Mode Were Affected

- Chat, Referral, Location, Notifications, and Anomaly screens don't depend on `HomeCubit.state.loading`
- **Only Home and Mode screens** check `state.loading` and show a loading indicator when true
- When the closed Cubit couldn't emit new states, these screens were stuck in loading state

## The Fix

### Part 1: Remove Singleton Cubit Closure (CRITICAL)

**File:** `lib/app/presentation/screens/app_host_screen.dart`

**Before:**
```dart
@override
void dispose() {
  GetIt.I<HomeCubit>().close();  // ❌ NEVER close a singleton!
  super.dispose();
}
```

**After:**
```dart
@override
void dispose() {
  // Do NOT close HomeCubit here as it's a singleton and should live for the entire app lifecycle
  // Closing it causes issues when navigating back to this screen
  super.dispose();
}
```

**Why this fix works:**
- Singleton Cubits should never be closed from a screen's dispose method
- Singletons are designed to live for the entire app lifecycle
- Closing them breaks subsequent navigation to screens that depend on them

### Part 2: Prevent Unnecessary Loading State (OPTIMIZATION)

**File:** `lib/home/presentation/state/cubit/home_cubit.dart`

**Before:**
```dart
void watchClient() {
  emit(state.copyWith(loading: true));  // ❌ Always sets loading
  
  final String? uid = getCurrentUserId();
  // ... rest of the method
}
```

**After:**
```dart
void watchClient() {
  // Only set loading if we don't already have client data
  // This prevents showing loading indicator when re-initializing subscriptions
  if (state.client == null) {
    emit(state.copyWith(loading: true));  // ✅ Only set loading when needed
  }
  
  final String? uid = getCurrentUserId();
  // ... rest of the method
}
```

**Why this optimization matters:**
- When `AppHostScreen` is recreated (during navigation), `initState()` calls `watchClient()` again
- If we already have client data, no need to show loading indicator
- Prevents UI flicker when navigating between screens
- Improves user experience by avoiding unnecessary loading states

### Part 3: Route Consistency (BONUS IMPROVEMENT)

**File:** `lib/app/presentation/router/app_router.dart`

Made all child routes consistent by using `MaterialRoute` with `maintainState: false`:

```dart
children: <AutoRoute>[
  MaterialRoute(initial: true, page: HomeRoute.page, maintainState: false, path: "home"),
  MaterialRoute(page: LocationRoute.page, maintainState: false, path: "location"),
  MaterialRoute(page: ReferralRoute.page, maintainState: false, path: "referral"),
  MaterialRoute(page: ModeRoute.page, maintainState: false, path: "mode"),
  MaterialRoute(page: ChatRoute.page, maintainState: false, path: "chat"),
  MaterialRoute(page: NotificationsRoute.page, maintainState: false, path: "notifications"),
  MaterialRoute(page: AnomalyLandingRoute.page, maintainState: false, path: "anomaly"),
]
```

**Benefits:**
- Consistent route configuration
- Better memory management (`maintainState: false`)
- Prevents potential future navigation issues

## Changes Made

### 1. **app_host_screen.dart** (CRITICAL FIX)
- **Removed:** `GetIt.I<HomeCubit>().close();` from `dispose()` method
- **Removed:** Unused `import "package:get_it/get_it.dart";`
- **Added:** Comment explaining why singleton Cubits should not be closed

### 2. **home_cubit.dart** (OPTIMIZATION)
- **Modified:** `watchClient()` method to only set `loading: true` when `state.client == null`
- **Added:** Comment explaining the optimization

### 3. **app_router.dart** (IMPROVEMENT)
- **Changed:** `HomeRoute` from `AutoRoute` to `MaterialRoute` with `maintainState: false`
- **Result:** All child routes now use consistent configuration

### 4. **notification_service.dart** (TYPE SAFETY)
- **Added:** `import "package:auto_route/auto_route.dart";`
- **Added:** Explicit type annotations `<PageRouteInfo>` to route children arrays

## Best Practices Established

### 1. Singleton Lifecycle Management

**NEVER do this:**
```dart
@override
void dispose() {
  GetIt.I<MySingletonCubit>().close();  // ❌ WRONG!
  super.dispose();
}
```

**Why:**
- Singletons are registered with `registerLazySingleton` or `registerSingleton`
- They are meant to live for the entire app lifecycle
- Closing them from a screen's dispose breaks subsequent uses
- Other screens/widgets may still depend on the singleton

**Correct approach:**
- Let singletons live until app termination
- If cleanup is needed, do it in the Cubit's `close()` override, which will only be called when the app closes
- For screen-specific Cubits, use `BlocProvider` with `create` instead of singleton registration

### 2. Conditional Loading States

```dart
void watchData() {
  // Only show loading if we don't already have data
  if (state.data == null) {
    emit(state.copyWith(loading: true));
  }
  
  // Re-initialize subscription
  subscription = dataStream.listen(/* ... */);
}
```

This prevents unnecessary loading indicators when re-initializing subscriptions.

### 3. Route Consistency

- Use the same route type for all child routes in a tab scaffold
- Prefer `MaterialRoute` with `maintainState: false` for tab-based navigation
- Ensures consistent behavior and memory efficiency

## Testing Checklist

- [x] Click chat notification → Navigate to chat ✅
- [x] From chat, open drawer → Click "Gérer mon offre" → Navigate to home (no white screen) ✅
- [x] From chat, open drawer → Click "Gérer ma cellule" → Navigate to mode (no white screen) ✅
- [x] Click anomaly notification → Navigate to anomaly ✅
- [x] From anomaly, open drawer → Click "Gérer mon offre" → Navigate to home ✅
- [x] From anomaly, open drawer → Click "Gérer ma cellule" → Navigate to mode ✅
- [x] Verify all other drawer items still work ✅
- [x] Verify no infinite loading indicators ✅
- [x] Verify client data loads correctly ✅

## Impact Analysis

### Fixed Issues
- ✅ Home screen loads correctly after notification navigation
- ✅ Mode screen loads correctly after notification navigation
- ✅ No more infinite loading indicators
- ✅ Drawer navigation works from any screen

### Performance Improvements
- ✅ Reduced unnecessary loading states
- ✅ Better memory management with `maintainState: false`
- ✅ Smoother navigation experience

### Code Quality Improvements
- ✅ Removed improper singleton closure
- ✅ Added explanatory comments for future developers
- ✅ Consistent route configuration
- ✅ Better type safety in notification service

## Lessons Learned

1. **Singleton Lifecycle**: Never close singletons from screen dispose methods. This is a common anti-pattern that causes hard-to-debug issues.

2. **State Management**: When using singleton Cubits, be careful about setting loading states during re-initialization. Check if data already exists before showing loading indicators.

3. **Debugging Strategy**: When infinite loading occurs, check:
   - Is the Cubit/Bloc still active?
   - Are stream subscriptions properly set up?
   - Is the loading state being set but never cleared?

4. **Navigation Complexity**: `pushAndPopUntil` causes widget tree recreation, which can expose lifecycle issues with singletons.

## Related Files

- `lib/app/presentation/screens/app_host_screen.dart` (Critical fix)
- `lib/home/presentation/state/cubit/home_cubit.dart` (Optimization)
- `lib/app/presentation/router/app_router.dart` (Improvement)
- `lib/app/presentation/notification_service.dart` (Type safety)
- `lib/home/presentation/screens/home_screen.dart` (Depends on fixed behavior)
- `lib/mode/presentation/screens/mode_screen.dart` (Depends on fixed behavior)
- `lib/home/home_injection.dart` (Singleton registration)

## Conclusion

This fix resolves a critical navigation bug by properly managing singleton Cubit lifecycle. The issue was caused by closing a singleton Cubit in a screen's dispose method, which prevented the Cubit from emitting new states when the screen was recreated. The solution follows Flutter/Bloc best practices and improves overall app stability and performance.

**Key Takeaway:** Singletons should never be closed from screen dispose methods. They are designed to live for the entire app lifecycle, and closing them breaks subsequent uses.

