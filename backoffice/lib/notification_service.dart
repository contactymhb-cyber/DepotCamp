import 'dart:convert';
import 'package:depotcamp_backoffice/ui/widgets/notification_widget.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

import 'environment.dart';

class NotificationService {
  NotificationService({
    required Environment environment,
    required Dio dio,
    required FirebaseMessaging messaging,
  }) : _dio = dio,
       _environment = environment,
       _messaging = messaging;
  final Dio _dio;
  final Environment _environment;

  final FirebaseMessaging _messaging;
  Function(RemoteMessage)? onMessageCallback;

  Future<void> initialize({Function(RemoteMessage)? onMessage}) async {
    onMessageCallback = onMessage;

    try {
      // Request permission first
      await requestPermission();

      // Get and save token
      await saveTokenToServer();

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) async {
        debugPrint('Token refreshed: $newToken');
        await _saveToken(newToken);
      });

      // Configure message handlers
      FirebaseMessaging.onMessage.listen(_handleMessage);
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      // Handle initial message if app was opened from notification
      RemoteMessage? initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpenedApp(initialMessage);
      }
    } catch (e) {
      debugPrint('Notification initialization error: $e');
    }
  }

  Future<void> requestPermission() async {
    try {
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('Permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('User denied notification permissions');
      }
    } catch (e) {
      debugPrint('Error requesting permission: $e');
    }
  }

  Future<void> saveTokenToServer() async {
    try {
      String? token;

      if (kIsWeb) {
        // For web, use the VAPID key from Firebase Console
        // Get this from: Firebase Console > Project Settings > Cloud Messaging > Web Push certificates
        token = await _messaging.getToken(vapidKey: _environment.vapidKey);
      } else {
        token = await _messaging.getToken();
      }

      if (token != null) {
        debugPrint('FCM Token obtained: $token');
        await _saveToken(token);
      } else {
        debugPrint('Failed to get FCM token');
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    try {
      // Get current user
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        debugPrint('No authenticated user to save token for');
        return;
      }

      // Save token to SharedPreferences for comparison
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? savedToken = prefs.getString('fcm_token');

      if (savedToken != token) {
        // Token changed, update server
        await prefs.setString('fcm_token', token);

        final Response<Map<String, dynamic>> response = await _dio.post(
          _environment.apiSaveFCMToken,
          data: {
            'uid': currentUser.uid,
            'token': token,
            'email': currentUser.email,
            'isAdmin': true, // Important: Set to true for admin panel
          },
          options: Options(headers: {'Content-Type': 'application/json'}),
        );

        if (response.statusCode == 200) {
          debugPrint('FCM Token saved successfully to server');
        } else {
          debugPrint('Failed to save FCM token to server: ${response.data}');
        }
      }
    } catch (e) {
      debugPrint('Error saving FCM token: $e');
    }
  }

  void _handleMessage(RemoteMessage message) {
    debugPrint('Received foreground message: ${message.messageId}');
    debugPrint('Message data: ${message.data}');

    // Check if this is a client-to-support message
    if (message.data['fromClient'] == 'true') {
      // Call the callback if set
      if (onMessageCallback != null) {
        onMessageCallback!(message);
      }
    }
  }

  @pragma('vm:entry-point')
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    debugPrint('Received foreground message: ${message.messageId}');
    debugPrint('Message data: ${message.data}');

    // Check if this is a client-to-support message
    if (message.data['fromClient'] == 'true') {
      // Call the callback if set
      NotificationHandler.showNotification(message);
    }
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Message opened app: ${message.messageId}');

    // Navigate to chat if needed
    if (message.data['route'] == '/chat' && message.data['chatId'] != null) {
      // Navigate to chat with clientId: message.data['chatId']
      // You can implement navigation here based on your routing setup
    }
  }

  // Call this when admin logs in
  Future<void> onAdminLogin() async {
    await saveTokenToServer();
  }

  // Call this when admin logs out
  Future<void> onAdminLogout() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('fcm_token');
      // Note: We don't delete the token from server here as the admin might login again
    } catch (e) {
      debugPrint('Error during logout: $e');
    }
  }
}
