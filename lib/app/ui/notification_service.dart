import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:depotcamp/app/repository/repository.dart';
import 'package:depotcamp/app/ui/router/app_router.gr.dart';
import 'package:depotcamp/app/ui/screens/app_widget.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Background message handler - MUST be top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Background message received: ${message.messageId}');

  // Show notification even in background
  await NotificationService._showNotification(message);
}

class NotificationService {
  final Dio _dio;
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _firebaseMessaging;

  NotificationService({
    required Dio dio,
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required FirebaseMessaging firebaseMessaging,
  }) : _dio = dio,
       _firebaseAuth = firebaseAuth,
       _firestore = firestore,
       _firebaseMessaging = firebaseMessaging;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const String channelId = 'depotcamp_channel';
  static const String channelName = 'DepotCamp Notifications';
  static const String channelDescription = 'Notifications from DepotCamp app';

  StreamController<RemoteMessage>? _messageStreamController;

  Stream<RemoteMessage> get messageStream =>
      _messageStreamController?.stream ?? const Stream.empty();

  // Initialize everything
  Future<void> initialize() async {
    // Request permissions for iOS
    await _requestPermissions();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Setup FCM
    await _setupFCM();

    // Get and save FCM token
    await _setupToken(
      dio: _dio,
      firestore: _firestore,
      auth: _firebaseAuth,
      firebaseMessaging: _firebaseMessaging,
    );

    // Handle token refresh
    _firebaseMessaging.onTokenRefresh.listen(
      (String token) async => _saveToken(
        token: token,
        dio: _dio,
        firestore: _firestore,
        auth: _firebaseAuth,
        firebaseMessaging: _firebaseMessaging,
      ),
    );
  }

  // Request notification permissions
  Future<void> _requestPermissions() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      debugPrint('User granted provisional permission');
    } else {
      debugPrint('User declined or has not accepted permission');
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

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // Your app icon

    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );

    final InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create Android notification channel
    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }
  }

  // Setup FCM message handlers
  Future<void> _setupFCM() async {
    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground message received: ${message.messageId}');
      _handleMessage(message);
      _showNotification(message);

      // Add to stream if needed for UI updates
      _messageStreamController?.add(message);
    });

    // Handle message tap when app is in background but not terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Message opened app: ${message.messageId}');
      _handleMessageOpen(message);
    });

    // Check if app was opened from terminated state via notification
    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        'App opened from terminated state: ${initialMessage.messageId}',
      );
      _handleMessageOpen(initialMessage);
    }
  }

  // Get and save FCM token
  Future<void> _setupToken({
    required Dio dio,
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required FirebaseMessaging firebaseMessaging,
  }) async {
    try {
      // For iOS, wait for APNS token first
      if (Platform.isIOS) {
        debugPrint('Waiting for APNS token...');
        String? apnsToken = await _firebaseMessaging.getAPNSToken();
        
        // If APNS token is not available yet, wait and retry
        if (apnsToken == null) {
          debugPrint('APNS token not available yet, retrying...');
          await Future.delayed(const Duration(seconds: 2));
          apnsToken = await _firebaseMessaging.getAPNSToken();
        }
        
        debugPrint('APNs Token: $apnsToken');
        
        // If still no APNS token, skip FCM token for now
        // It will be obtained when token refresh happens
        if (apnsToken == null) {
          debugPrint('APNS token still not available, FCM token will be obtained later');
          return;
        }
      }

      // Now get FCM token
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _saveToken(
          token: token,
          dio: dio,
          firestore: firestore,
          auth: auth,
          firebaseMessaging: firebaseMessaging,
        );
      } else {
        debugPrint('FCM token is null, will retry on token refresh');
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      debugPrint('Token will be obtained on next refresh');
    }
  }

  // Save token to your backend
  Future<void> _saveToken({
    required String token,
    required Dio dio,
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required FirebaseMessaging firebaseMessaging,
  }) async {
    debugPrint('FCM Token: $token');

    final Repository repository = Repository(
      auth: auth,
      firestore: firestore,
      firebaseMessaging: firebaseMessaging,
      dio: dio,
    );
    final user = auth.currentUser;
    if (user == null) return;
    final Either<String, String> resul = await repository.saveFCMToken(
      uid: user.uid,
      token: token,
      email: user.email!,
    );
    resul.fold(
      (l) => debugPrint('Error saving FCM token ($token): $l'),
      (r) => debugPrint('FCM token ($token) saved: $r'),
    );
  }

  // Show local notification
  static Future<void> _showNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            ticker: 'ticker',
            showWhen: true,
            icon: '@mipmap/ic_launcher',
            largeIcon: const DrawableResourceAndroidBitmap(
              '@mipmap/ic_launcher',
            ),
            styleInformation: BigTextStyleInformation(
              notification.body ?? '',
              htmlFormatBigText: true,
              contentTitle: notification.title,
              htmlFormatContentTitle: true,
            ),
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        badgeNumber: 1,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        message.hashCode,
        notification.title ?? 'DepotCamp',
        notification.body ?? '',
        details,
        payload: json.encode(data),
      );
    }
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      try {
        final Map<String, dynamic> data = json.decode(response.payload!);
        _navigateBasedOnData(data);
      } catch (e) {
        debugPrint('Error parsing notification payload: $e');
      }
    }
  }

  // Handle message (custom logic based on data)
  void _handleMessage(RemoteMessage message) {
    final data = message.data;

    // Handle different notification types based on data
    if (data['type'] == 'chat') {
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
    final data = message.data;
    _navigateBasedOnData(data);
  }

  // Navigate based on notification data
  void _navigateBasedOnData(Map<String, dynamic> data) {
    if (data['type'] == 'chat') {
      appRouter.push(AppHostRoute(children: [ChatRoute()]));
    } else if (data['target'] == 'individual') {
      // Navigate to notifications page for individual client files
      appRouter.push(AppHostRoute(children: [NotificationsRoute()]));
    } else {
      // For all other notifications (including "modification de Depot Camp"),
      // navigate to notifications page instead of home
      appRouter.push(AppHostRoute(children: [NotificationsRoute()]));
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
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _localNotifications.pendingNotificationRequests();
  }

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
          icon: '@mipmap/ic_launcher',
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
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
