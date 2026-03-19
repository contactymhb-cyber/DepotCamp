import "package:firebase_analytics/firebase_analytics.dart";
import "package:flutter/foundation.dart";

/// Service for managing Firebase Analytics
/// Tracks user actions, screen views, and custom events
class AnalyticsService {
  final FirebaseAnalytics _analytics;
  final FirebaseAnalyticsObserver _observer;

  AnalyticsService({required FirebaseAnalytics analytics})
      : _analytics = analytics,
        _observer = FirebaseAnalyticsObserver(analytics: analytics);

  /// Get the analytics observer for navigation tracking
  FirebaseAnalyticsObserver get observer => _observer;

  /// Initialize Analytics
  Future<void> initialize() async {
    await _analytics.setAnalyticsCollectionEnabled(true);
    debugPrint("✅ Analytics initialized successfully");
  }

  /// Set user ID
  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
    debugPrint("👤 Analytics: User ID set to $userId");
  }

  /// Set user property
  Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await _analytics.setUserProperty(name: name, value: value);
    debugPrint("🏷️ Analytics: User property set - $name: $value");
  }

  /// Log a custom event
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters,
    );
    if (kDebugMode) {
      debugPrint("📊 Analytics: Event logged - $name");
      if (parameters != null) {
        debugPrint("   Parameters: $parameters");
      }
    }
  }

  // ==================== AUTH EVENTS ====================

  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
    debugPrint("🔐 Analytics: Login - method: $method");
  }

  Future<void> logSignUp(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
    debugPrint("✍️ Analytics: Sign up - method: $method");
  }

  Future<void> logLogout() async {
    await logEvent(name: "logout");
    debugPrint("👋 Analytics: Logout");
  }

  // ==================== SCREEN VIEW EVENTS ====================

  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
    );
    debugPrint("📱 Analytics: Screen view - $screenName");
  }

  // ==================== CHAT EVENTS ====================

  Future<void> logChatMessageSent({
    required String messageType,
    bool hasAttachment = false,
  }) async {
    await logEvent(
      name: "chat_message_sent",
      parameters: <String, Object>{
        "message_type": messageType,
        "has_attachment": hasAttachment,
      },
    );
  }

  Future<void> logChatOpened() async {
    await logEvent(name: "chat_opened");
  }

  Future<void> logChatAttachmentViewed({required String attachmentType}) async {
    await logEvent(
      name: "chat_attachment_viewed",
      parameters: <String, Object>{"attachment_type": attachmentType},
    );
  }

  // ==================== ANOMALY EVENTS ====================

  Future<void> logAnomalyViewed({required String anomalyId}) async {
    await logEvent(
      name: "anomaly_viewed",
      parameters: <String, Object>{"anomaly_id": anomalyId},
    );
  }

  Future<void> logAnomalyMarkedAsRead({required String anomalyId}) async {
    await logEvent(
      name: "anomaly_marked_as_read",
      parameters: <String, Object>{"anomaly_id": anomalyId},
    );
  }

  Future<void> logAnomalyListRefreshed() async {
    await logEvent(name: "anomaly_list_refreshed");
  }

  // ==================== NOTIFICATION EVENTS ====================

  Future<void> logNotificationReceived({
    required String notificationType,
  }) async {
    await logEvent(
      name: "notification_received",
      parameters: <String, Object>{"notification_type": notificationType},
    );
  }

  Future<void> logNotificationOpened({
    required String notificationType,
  }) async {
    await logEvent(
      name: "notification_opened",
      parameters: <String, Object>{"notification_type": notificationType},
    );
  }

  Future<void> logNotificationMarkedAsRead() async {
    await logEvent(name: "notification_marked_as_read");
  }

  // ==================== MODE EVENTS ====================

  Future<void> logModeToggled({required bool isDarkMode}) async {
    await logEvent(
      name: "mode_toggled",
      parameters: <String, Object>{"is_dark_mode": isDarkMode},
    );
  }

  // ==================== PRICE GAUGE EVENTS ====================

  Future<void> logPriceGaugeViewed() async {
    await logEvent(name: "price_gauge_viewed");
  }

  // ==================== LOCATION EVENTS ====================

  Future<void> logLocationViewed() async {
    await logEvent(name: "location_viewed");
  }

  Future<void> logLocationPermissionRequested() async {
    await logEvent(name: "location_permission_requested");
  }

  Future<void> logLocationPermissionGranted() async {
    await logEvent(name: "location_permission_granted");
  }

  Future<void> logLocationPermissionDenied() async {
    await logEvent(name: "location_permission_denied");
  }

  // ==================== REFERRAL EVENTS ====================

  Future<void> logReferralViewed() async {
    await logEvent(name: "referral_viewed");
  }

  Future<void> logReferralShared({required String method}) async {
    await _analytics.logShare(
      contentType: "referral",
      itemId: "referral_code",
      method: method,
    );
  }

  // ==================== APP EVENTS ====================

  Future<void> logAppOpened() async {
    await _analytics.logAppOpen();
    debugPrint("🚀 Analytics: App opened");
  }

  Future<void> logAppUpdate({
    required String previousVersion,
    required String currentVersion,
  }) async {
    await logEvent(
      name: "app_updated",
      parameters: <String, Object>{
        "previous_version": previousVersion,
        "current_version": currentVersion,
      },
    );
  }

  // ==================== ERROR EVENTS ====================

  Future<void> logError({
    required String errorType,
    required String errorMessage,
    String? screenName,
  }) async {
    await logEvent(
      name: "error_occurred",
      parameters: <String, Object>{
        "error_type": errorType,
        "error_message": errorMessage,
        if (screenName != null) "screen_name": screenName,
      },
    );
  }

  // ==================== SEARCH EVENTS ====================

  Future<void> logSearch({required String searchTerm}) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }

  // ==================== OFFER EVENTS ====================

  Future<void> logOfferViewed(String offerId, double price) async {
    await logEvent(
      name: "offer_viewed",
      parameters: <String, Object>{
        "offer_id": offerId,
        "price": price,
      },
    );
  }

  Future<void> logOfferAccepted(String offerId, double price) async {
    await logEvent(
      name: "offer_accepted",
      parameters: <String, Object>{
        "offer_id": offerId,
        "price": price,
      },
    );
  }

  Future<void> logOfferRejected(String offerId, double price) async {
    await logEvent(
      name: "offer_rejected",
      parameters: <String, Object>{
        "offer_id": offerId,
        "price": price,
      },
    );
  }

  Future<void> logOfferExpired(String offerId, double price) async {
    await logEvent(
      name: "offer_expired",
      parameters: <String, Object>{
        "offer_id": offerId,
        "price": price,
      },
    );
  }
}
