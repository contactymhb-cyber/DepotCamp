import "dart:async";
import "dart:convert";
import "dart:io";

import "package:auto_route/auto_route.dart";
import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";
import "package:depotcamp/app/presentation/environment.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/screens/depot_camp_app.dart";
import "package:dio/dio.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:flutter/foundation.dart";
import "package:flutter_local_notifications/flutter_local_notifications.dart";
import "package:permission_handler/permission_handler.dart";

// Background message handler - MUST be top-level function
@pragma("vm:entry-point")
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Background message received: ${message.messageId}");

  // Show notification even in background
  await NotificationService._showNotification(message);
}

class NotificationService {
  final FirebaseAuth _firebaseAuth;
  final FirebaseMessaging _firebaseMessaging;
  final AppRepository _appRepository;

  NotificationService({
    required FirebaseAuth firebaseAuth,
    required FirebaseMessaging firebaseMessaging,
    required AppRepository appRepository,
  }) : _firebaseAuth = firebaseAuth,
       _firebaseMessaging = firebaseMessaging,
       _appRepository = appRepository;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // IMPORTANT: V4 channels - FRESH with verified sound
  static const String channelId = "depotcamp_channel_v4";
  static const String channelName = "DepotCamp Notifications";
  static const String channelDescription = "Notifications from DepotCamp app";

  StreamController<RemoteMessage>? _messageStreamController;

  Stream<RemoteMessage> get messageStream =>
      _messageStreamController?.stream ?? const Stream.empty();

  // Global stream controller for in-app notifications
  static final StreamController<RemoteMessage> _inAppNotificationController =
      StreamController<RemoteMessage>.broadcast();

  static Stream<RemoteMessage> get inAppNotificationStream =>
      _inAppNotificationController.stream;

  // Initialize everything
  Future<void> initialize() async {
    // Request permissions for iOS
    await _requestPermissions();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Setup FCM
    await _setupFCM();

    // Get and save FCM token
    await _setupToken();

    // Handle token refresh
    _firebaseMessaging.onTokenRefresh.listen(
      (String token) async => _saveToken(token: token),
    );
  }

  // Request notification permissions
  Future<void> _requestPermissions() async {
    // For Android 13+ (API level 33+), we need to explicitly request POST_NOTIFICATIONS permission
    if (Platform.isAndroid) {
      final PermissionStatus status = await Permission.notification.request();
      debugPrint("🔔 Android notification permission status: $status");

      if (status.isDenied) {
        debugPrint("⚠️ Notification permission denied");
      } else if (status.isPermanentlyDenied) {
        debugPrint("⚠️ Notification permission permanently denied");
      } else if (status.isGranted) {
        debugPrint("✅ Notification permission granted");
      }
    }

    // Request FCM permissions (mainly for iOS)
    final NotificationSettings settings = await _firebaseMessaging
        .requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint("✅ FCM: User granted permission");
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      debugPrint("✅ FCM: User granted provisional permission");
    } else {
      debugPrint("⚠️ FCM: User declined or has not accepted permission");
    }

    // iOS specific foreground notification settings
    if (Platform.isIOS) {
      await _firebaseMessaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  // Public method to request permissions from UI
  Future<bool> requestNotificationPermissions() async {
    try {
      if (Platform.isAndroid) {
        final PermissionStatus status = await Permission.notification.request();
        if (status.isGranted) {
          debugPrint("✅ Android notification permission granted from UI");
          return true;
        } else if (status.isPermanentlyDenied) {
          debugPrint("⚠️ Opening app settings for notification permission");
          await openAppSettings();
          return false;
        }
        return false;
      } else if (Platform.isIOS) {
        final NotificationSettings settings = await _firebaseMessaging
            .requestPermission(alert: true, badge: true, sound: true);
        return settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
      }
      return true;
    } catch (e) {
      debugPrint("❌ Error requesting notification permissions: $e");
      return false;
    }
  }

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings("@mipmap/ic_launcher"); // Your app icon

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create Android notification channels
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _localNotifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      if (androidPlugin != null) {
        // Delete ALL old channel versions to ensure fresh start
        final List<String> oldChannels = [
          "depotcamp_channel",
          "depotcamp_foreground_channel",
          "depotcamp_channel_v2",
          "depotcamp_foreground_channel_v2",
          "depotcamp_channel_v3",
          "depotcamp_foreground_v3",
        ];

        for (final String channelId in oldChannels) {
          try {
            await androidPlugin.deleteNotificationChannel(channelId);
            debugPrint("🔊 ✅ Deleted old channel: $channelId");
          } catch (e) {
            debugPrint("🔊 ⚠️ Channel $channelId doesn't exist");
          }
        }

        // V4 Background notification channel - SIMPLE for sound
        const AndroidNotificationChannel backgroundChannel =
            AndroidNotificationChannel(
              "depotcamp_channel_v4",
              channelName,
              description: channelDescription,
              importance: Importance.high,
              playSound: true,
              enableVibration: true,
              showBadge: true,
            );
        await androidPlugin.createNotificationChannel(backgroundChannel);
        debugPrint("🔊 ✅ Created V4 background channel - sound ENABLED");

        // V4 Foreground notification channel - SIMPLE for sound
        const AndroidNotificationChannel foregroundChannel =
            AndroidNotificationChannel(
              "depotcamp_foreground_v4",
              "DepotCamp Foreground Notifications",
              description: "Notifications when app is open",
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
              showBadge: true,
            );
        await androidPlugin.createNotificationChannel(foregroundChannel);
        debugPrint("🔊 ✅ Created V4 foreground channel - sound ENABLED");

        // VERIFY channel was created with sound
        try {
          final channels = await androidPlugin.getNotificationChannels();
          debugPrint("🔊 📋 CHECKING CREATED CHANNELS:");
          for (final channel in channels ?? []) {
            debugPrint("🔊 📋 Channel: ${channel.id}");
            debugPrint("🔊 📋   - Name: ${channel.name}");
            debugPrint("🔊 📋   - Importance: ${channel.importance}");
            debugPrint("🔊 📋   - Sound: ${channel.sound}");
            debugPrint("🔊 📋   - PlaySound: ${channel.playSound}");
          }
        } catch (e) {
          debugPrint("🔊 ❌ Couldn't verify channels: $e");
        }

        debugPrint("🔊 ✅✅ ALL V4 channels created with sound!");
      }
    }
  }

  // Setup FCM message handlers
  Future<void> _setupFCM() async {
    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("🔔 ========================================");
      debugPrint("🔔 FOREGROUND MESSAGE RECEIVED");
      debugPrint("🔔 ========================================");
      debugPrint("🔔 Message ID: ${message.messageId}");
      debugPrint("🔔 Title: ${message.notification?.title}");
      debugPrint("🔔 Body: ${message.notification?.body}");
      debugPrint("🔔 Has notification: ${message.notification != null}");
      debugPrint("🔔 Data: ${message.data}");

      _handleMessage(message);

      // Show local notification with sound
      debugPrint("🔔 ========================================");
      debugPrint("🔔 SHOWING LOCAL NOTIFICATION WITH SOUND");
      debugPrint("🔔 ========================================");
      _showNotification(message);

      // Emit to in-app notification stream
      debugPrint("🔔 Emitting to in-app notification stream...");
      _inAppNotificationController.add(message);

      // Add to stream if needed for UI updates
      _messageStreamController?.add(message);
    });

    // Handle message tap when app is in background but not terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("Message opened app: ${message.messageId}");
      _handleMessageOpen(message);
    });

    // Check if app was opened from terminated state via notification
    final RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        "App opened from terminated state: ${initialMessage.messageId}",
      );
      _handleMessageOpen(initialMessage);
    }
  }

  // Get and save FCM token
  Future<void> _setupToken() async {
    try {
      // For iOS, wait for APNS token first
      if (Platform.isIOS) {
        debugPrint("Waiting for APNS token...");
        String? apnsToken = await _firebaseMessaging.getAPNSToken();

        // If APNS token is not available yet, wait and retry
        if (apnsToken == null) {
          debugPrint("APNS token not available yet, retrying...");
          await Future.delayed(const Duration(seconds: 2));
          apnsToken = await _firebaseMessaging.getAPNSToken();
        }

        debugPrint("APNs Token: $apnsToken");

        // If still no APNS token, skip FCM token for now
        // It will be obtained when token refresh happens
        if (apnsToken == null) {
          debugPrint(
            "APNS token still not available, FCM token will be obtained later",
          );
          return;
        }
      }

      // Now get FCM token
      final String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _saveToken(token: token);
      } else {
        debugPrint("FCM token is null, will retry on token refresh");
      }
    } catch (e) {
      debugPrint("Error getting FCM token: $e");
      debugPrint("Token will be obtained on next refresh");
    }
  }

  // Save token to your backend
  Future<void> _saveToken({required String token}) async {
    debugPrint("FCM Token: $token");

    final User? user = _firebaseAuth.currentUser;
    if (user == null) return;
    final String? email = user.email;
    if (email == null) return;

    final Either<String, String> resul = await _appRepository.saveFCMToken(
      uid: user.uid,
      token: token,
      email: email,
    );
    resul.fold(
      (String l) => debugPrint("Error saving FCM token ($token): $l"),
      (String r) => debugPrint("FCM token ($token) saved: $r"),
    );
  }

  // Show local notification
  static Future<void> _showNotification(RemoteMessage message) async {
    final RemoteNotification? notification = message.notification;
    final Map<String, dynamic> data = message.data;

    debugPrint("🔊 ========================================");
    debugPrint("🔊 _showNotification CALLED");
    debugPrint("🔊 ========================================");
    debugPrint("🔊 Has notification object: ${notification != null}");
    debugPrint("🔊 Title: ${notification?.title}");
    debugPrint("🔊 Body: ${notification?.body}");

    if (notification != null) {
      debugPrint("🔊 ----------------------------------------");
      debugPrint("🔊 CREATING NOTIFICATION DETAILS");
      debugPrint("🔊 ----------------------------------------");

      // Use V4 channel - SIMPLE configuration
      const String foregroundChannelId = "depotcamp_foreground_v4";
      const String foregroundChannelName = "DepotCamp Foreground Notifications";

      debugPrint("🔊 Channel ID: $foregroundChannelId");
      debugPrint("🔊 Channel Name: $foregroundChannelName");

      // SIMPLE notification - let channel handle sound
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            foregroundChannelId,
            foregroundChannelName,
            channelDescription: "Notifications when app is open",
            importance: Importance.max,
            priority: Priority.max,
            playSound: true,
            // Use channel's sound setting
            enableVibration: true,
            // Use channel's vibration setting
            ticker: "New notification",
            icon: "@mipmap/ic_launcher",
            largeIcon: DrawableResourceAndroidBitmap("@mipmap/ic_launcher"),
            category: AndroidNotificationCategory.message,
            visibility: NotificationVisibility.public,
            autoCancel: true,
            ongoing: false,
          );

      debugPrint("🔊 AndroidNotificationDetails created:");
      debugPrint("🔊   - playSound: ${androidDetails.playSound}");
      debugPrint("🔊   - importance: ${androidDetails.importance}");
      debugPrint("🔊   - priority: ${androidDetails.priority}");
      debugPrint("🔊   - enableVibration: ${androidDetails.enableVibration}");

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: "default",
        badgeNumber: 1,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      debugPrint("🔊 NotificationDetails created for both platforms");

      try {
        await _localNotifications.show(
          DateTime.now().millisecondsSinceEpoch.remainder(100000),
          notification.title ?? "DepotCamp",
          notification.body ?? "",
          details,
          payload: json.encode(data),
        );
        debugPrint("🔊 Local notification shown successfully!");
      } catch (e) {
        debugPrint("🔊 Error showing notification: $e");
      }
    } else {
      debugPrint("🔊 No notification object in message");
    }
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      try {
        final Map<String, dynamic> data = json.decode(response.payload!);
        _navigateBasedOnData(data);
      } catch (e) {
        debugPrint("Error parsing notification payload: $e");
      }
    }
  }

  // Handle message (custom logic based on data)
  void _handleMessage(RemoteMessage message) {
    final Map<String, dynamic> data = message.data;

    // Handle different notification types based on data
    if (data["type"] == "chat") {
      // Handle chat notification
      debugPrint('New chat message from: ${data['chatId']}');
    } else {
      // Handle status update
      debugPrint('Status updated for: ${data['vehicleId']}');
    }
    // Add more cases as needed
  }

  // Handle message open (navigation)
  void _handleMessageOpen(RemoteMessage message) {
    final Map<String, dynamic> data = message.data;
    _navigateBasedOnData(data);
  }

  // Navigate based on notification data
  static void _navigateBasedOnData(Map<String, dynamic> data) async {
    final String type = data["type"] ?? "";
    final String notificationId = data["notificationId"] ?? "";
    final String clientUid = data["clientUid"] ?? "";

    debugPrint(
      "🔔 Notification clicked - Type: $type, NotificationId: $notificationId",
    );

    // Handle offer notifications - navigate to offer screen (mark as read AFTER screen displays)
    if (type == "offer" || type == "offerReminder") {
      debugPrint(
        "🔔 Offer notification clicked - navigating to offer screen (will mark as read after display)",
      );
      // Navigate to offer screen and clear stack (blocking navigation)
      appRouter.pushAndPopUntil(
        OfferRoute(
          notificationId: notificationId,
          clientUid: clientUid,
        ),
        predicate: (_) => false,
      );
      debugPrint("✅ Navigated to offer screen");
      return;
    }

    // Handle scheduled notifications - navigate with data (mark as read AFTER screen displays)
    if (type == "lavage" ||
        type == "photoshoot" ||
        type == "vehicleOnline" ||
        type == "newVisite") {
      debugPrint(
        "🔔 Scheduled notification clicked ($type) - navigating (will mark as read after display)",
      );

      // Navigate based on type, passing notification data
      if (type == "lavage") {
        appRouter.push(
          LavageRoute(
            notificationId: notificationId,
            clientUid: clientUid,
          ),
        );
      } else if (type == "photoshoot") {
        appRouter.push(
          PhotoshootRoute(
            notificationId: notificationId,
            clientUid: clientUid,
          ),
        );
      } else if (type == "vehicleOnline") {
        appRouter.push(
          VehicleOnlineRoute(
            notificationId: notificationId,
            clientUid: clientUid,
          ),
        );
      } else if (type == "newVisite") {
        appRouter.push(
          NewVisitRoute(
            notificationId: notificationId,
            clientUid: clientUid,
          ),
        );
      }
      return;
    }

    // Handle other notification types - Navigate to AppHost with specific child route
    if (type == "chat") {
      debugPrint("🔔 Chat notification - navigating to chat screen");
      appRouter.pushAndPopUntil(
        const AppHostRoute(children: <PageRouteInfo>[ChatRoute()]),
        predicate: (_) => false,
      );
    } 
    else if (type == "anomaly") {
      debugPrint("🔔 Anomaly notification - navigating to anomaly screen");
      appRouter.pushAndPopUntil(
        const AppHostRoute(children: <PageRouteInfo>[AnomalyLandingRoute()]),
        predicate: (_) => false,
      );
    } 
    else if (data["target"] == "individual") {
      debugPrint("🔔 Individual notification - navigating to notifications screen");
      appRouter.pushAndPopUntil(
        const AppHostRoute(children: <PageRouteInfo>[NotificationsRoute()]),
        predicate: (_) => false,
      );
    } 
    else {
      debugPrint("🔔 Default notification - navigating to notifications screen");
      appRouter.pushAndPopUntil(
        const AppHostRoute(children: <PageRouteInfo>[NotificationsRoute()]),
        predicate: (_) => false,
      );
    }
  }

  // Mark notification as read (public method for screens to call)
  static Future<void> markNotificationAsRead(
    String notificationId,
    String clientUid,
  ) async {
    if (notificationId.isEmpty || clientUid.isEmpty) {
      debugPrint(
        "⚠️ Cannot mark notification as read - missing notificationId or clientUid",
      );
      return;
    }

    try {
      debugPrint("📝 Marking notification as read: $notificationId");

      final Dio dio = Dio();
      final String apiUrl = Environment.flavor.apiMarkNotificationReadByClient;

      final Response<dynamic> response = await dio.post(
        apiUrl,
        data: {"notificationId": notificationId, "clientUid": clientUid},
        options: Options(
          headers: {"Content-Type": "application/json"},
          validateStatus: (int? status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ Notification marked as read: $notificationId");
      } else {
        debugPrint(
          "⚠️ Failed to mark notification as read: ${response.statusCode}",
        );
        debugPrint("Response: ${response.data}");
      }
    } catch (e) {
      debugPrint("❌ Error marking notification as read: $e");
    }
  }

  // Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  // Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  // Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  // Get pending notifications (Android only)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async =>
      _localNotifications.pendingNotificationRequests();

  // Show custom notification with action buttons
  Future<void> showActionNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
    List<AndroidNotificationAction>? actions,
  }) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          actions: actions,
          icon: "@mipmap/ic_launcher",
          largeIcon: const DrawableResourceAndroidBitmap("@mipmap/ic_launcher"),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload != null ? json.encode(payload) : null,
    );
  }

  // Dispose resources
  void dispose() {
    _messageStreamController?.close();
  }
}
