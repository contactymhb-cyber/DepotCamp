import "dart:async";
import "dart:convert";
import "dart:io";

import "package:auto_route/src/route/page_route_info.dart";
import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/screens/depot_camp_app.dart";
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

  // IMPORTANT: Changed channel IDs to force recreation with sound enabled
  // Old channels without sound won't be used anymore
  static const String channelId = "depotcamp_channel_v2";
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
    final NotificationSettings settings = await _firebaseMessaging.requestPermission(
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
        final NotificationSettings settings = await _firebaseMessaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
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
        DarwinInitializationSettings(
          
        );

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
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidPlugin != null) {
        // Delete old channels without sound (if they exist)
        try {
          await androidPlugin.deleteNotificationChannel("depotcamp_channel");
          await androidPlugin.deleteNotificationChannel("depotcamp_foreground_channel");
          debugPrint("🔊 Deleted old notification channels");
        } catch (e) {
          debugPrint("🔊 Old channels don't exist or couldn't be deleted: $e");
        }

        // Background notification channel with sound
        // Using default system sound (no custom sound resource needed)
        const AndroidNotificationChannel backgroundChannel = AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.high,
          playSound: true, // Will use default system notification sound
          enableVibration: true,
          showBadge: true,
        );
        await androidPlugin.createNotificationChannel(backgroundChannel);
        debugPrint("🔊 Created background channel with default sound");

        // Foreground notification channel with max importance and sound
        // Using default system sound for better compatibility
        const AndroidNotificationChannel foregroundChannel = AndroidNotificationChannel(
          "depotcamp_foreground_channel_v2", // New ID to force recreation
          "DepotCamp Foreground Notifications",
          description: "Notifications when app is open",
          importance: Importance.max,
          playSound: true, // Will use default system notification sound
          enableVibration: true,
          showBadge: true,
          enableLights: true,
        );
        await androidPlugin.createNotificationChannel(foregroundChannel);
        debugPrint("🔊 Created foreground channel with default sound");
        
        debugPrint("🔊 All notification channels created successfully with sound enabled");
      }
    }
  }

  // Setup FCM message handlers
  Future<void> _setupFCM() async {
    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("🔔 Foreground message received: ${message.messageId}");
      debugPrint("🔔 Title: ${message.notification?.title}");
      debugPrint("🔔 Body: ${message.notification?.body}");
      _handleMessage(message);
      
      // Show local notification with sound
      debugPrint("🔔 Calling _showNotification...");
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

    debugPrint("🔊 _showNotification called");
    debugPrint("🔊 notification: $notification");

    if (notification != null) {
      debugPrint("🔊 Creating notification with sound...");
      
      // Use the new channel ID that has sound enabled
      const String foregroundChannelId = "depotcamp_foreground_channel_v2";
      const String foregroundChannelName = "DepotCamp Foreground Notifications";
      
      // IMPORTANT: Sound is controlled by the notification channel, not here
      // The channel was created with playSound: true, so this will use default sound
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            foregroundChannelId,
            foregroundChannelName,
            channelDescription: "Notifications when app is open",
            importance: Importance.max,
            priority: Priority.max,
            playSound: true, // Must match channel setting
            enableVibration: true,
            enableLights: true,
            ticker: "New notification",
            icon: "@mipmap/ic_launcher",
            largeIcon: DrawableResourceAndroidBitmap(
              "@mipmap/ic_launcher",
            ),
            fullScreenIntent: true,
            category: AndroidNotificationCategory.message,
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: "default",
        badgeNumber: 1,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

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
  static void _navigateBasedOnData(Map<String, dynamic> data) {
    if (data["type"] == "chat") {
      appRouter.push(const AppHostRoute(children: <PageRouteInfo<Object?>>[ChatRoute()]));
    } else if (data["type"] == "anomaly") {
      // Navigate to anomaly host screen for anomaly notifications
      appRouter.push(const AppHostRoute(children: <PageRouteInfo<Object?>>[AnomalyHostRoute()]));
    } else if (data["target"] == "individual") {
      // Navigate to notifications page for individual client files
      appRouter.push(const AppHostRoute(children: <PageRouteInfo<Object?>>[NotificationsRoute()]));
    } else {
      // For all other notifications (including "modification de Depot Camp"),
      // navigate to notifications page instead of home
      appRouter.push(const AppHostRoute(children: <PageRouteInfo<Object?>>[NotificationsRoute()]));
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
  Future<List<PendingNotificationRequest>> getPendingNotifications() async => _localNotifications.pendingNotificationRequests();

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
