import "dart:async";

import "package:firebase_crashlytics/firebase_crashlytics.dart";
import "package:flutter/foundation.dart";

/// Service for managing Firebase Crashlytics
/// Handles error logging, custom keys, and user identification
class CrashlyticsService {
  final FirebaseCrashlytics _crashlytics;

  CrashlyticsService({required FirebaseCrashlytics crashlytics})
      : _crashlytics = crashlytics;

  /// Initialize Crashlytics with Flutter error handlers
  Future<void> initialize() async {
    // Enable Crashlytics collection
    await _crashlytics.setCrashlyticsCollectionEnabled(true);

    // Pass all uncaught errors from the Flutter framework to Crashlytics
    FlutterError.onError = (FlutterErrorDetails errorDetails) {
      _crashlytics.recordFlutterFatalError(errorDetails);
      // Also print to console in debug mode
      if (kDebugMode) {
        FlutterError.presentError(errorDetails);
      }
    };

    // Pass all uncaught asynchronous errors to Crashlytics
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    debugPrint("✅ Crashlytics initialized successfully");
  }

  /// Log a non-fatal error
  Future<void> logError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    await _crashlytics.recordError(
      exception,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
    debugPrint("🔥 Crashlytics: Logged error - $exception");
  }

  /// Log a message to Crashlytics
  void log(String message) {
    _crashlytics.log(message);
    debugPrint("📝 Crashlytics: $message");
  }

  /// Set user identifier
  Future<void> setUserId(String userId) async {
    await _crashlytics.setUserIdentifier(userId);
    debugPrint("👤 Crashlytics: User ID set to $userId");
  }

  /// Set custom key-value pair
  Future<void> setCustomKey(String key, dynamic value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  /// Set multiple custom keys at once
  Future<void> setCustomKeys(Map<String, dynamic> keys) async {
    for (final MapEntry<String, dynamic> entry in keys.entries) {
      await _crashlytics.setCustomKey(entry.key, entry.value);
    }
  }

  /// Force a crash (for testing purposes only - should never be used in production)
  void forceCrash() {
    if (kDebugMode) {
      debugPrint("⚠️ Force crash called - this should only be used for testing!");
    }
    _crashlytics.crash();
  }

  /// Check if crash reporting is enabled
  Future<bool> isCrashlyticsCollectionEnabled() async =>
      _crashlytics.isCrashlyticsCollectionEnabled;
}
