# Notification Handling Implementation Guide

## Overview

This document describes how to handle notifications in the mobile app for:
1. **Scheduled Notifications** - Navigate to corresponding page based on notification type
2. **Offer Notifications** - Mark as read without navigation

---

## Notification Data Structure

### 1. Scheduled Notification
```json
{
  "notificationId": "abc123",
  "title": "À la douche !",
  "message": "Votre véhicule nécessite un bon lavage !",
  "target": "individual",
  "client": "clientUid",
  "emailSent": false,
  "fcmSent": true,
  "chat": false,
  "readByClient": false,
  "type": "scheduledNotification",
  "scheduledNotificationId": "notif123",
  "notificationType": "lavage",
  "timestamp": "2025-12-16T12:30:00.000Z"
}
```

**Notification Types:**
- `lavage` - Car wash notification
- `photoshoot` - Photo shoot notification
- `vehicleOnline` - Vehicle online notification
- `newVisite` - New visit notification

### 2. Offer Notification
```json
{
  "notificationId": "xyz789",
  "title": "Nouvelle offre disponible !",
  "message": "Une offre de 1000€ vous attend",
  "target": "individual",
  "client": "clientUid",
  "emailSent": false,
  "fcmSent": true,
  "chat": false,
  "readByClient": false,
  "type": "offer",
  "offerId": "offer123",
  "price": 1000,
  "timestamp": "2025-12-16T12:30:00.000Z"
}
```

---

## FCM Data Payload

When notifications are sent via FCM, they include a `data` payload:

### Scheduled Notification FCM Data
```json
{
  "type": "lavage",  // OR "photoshoot", "vehicleOnline", "newVisite"
  "notificationId": "notif123",
  "clientUid": "user123"
}
```

### Offer Notification FCM Data
```json
{
  "type": "offer",
  "offerId": "offer123",
  "clientUid": "user123",
  "price": "1000"
}
```

---

## Implementation Steps

### Step 1: Handle FCM Notification Click

When user clicks on a notification (from system tray), handle it in your FCM handler:

```dart
// In your FCM message handler
FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  print('Notification clicked: ${message.data}');
  _handleNotificationClick(message.data);
});

// Also handle notification when app is terminated
RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
if (initialMessage != null) {
  _handleNotificationClick(initialMessage.data);
}
```

### Step 2: Handle Notification Click Logic

```dart
void _handleNotificationClick(Map<String, dynamic> data) {
  final String type = data['type'] ?? '';
  
  if (type == 'offer') {
    _handleOfferNotificationClick(data);
  } else if (['lavage', 'photoshoot', 'vehicleOnline', 'newVisite'].contains(type)) {
    _handleScheduledNotificationClick(data);
  }
}
```

### Step 3: Handle Offer Notification (Mark as Read Only)

```dart
Future<void> _handleOfferNotificationClick(Map<String, dynamic> data) async {
  final String offerId = data['offerId'] ?? '';
  
  print('Offer notification clicked: $offerId');
  
  // Mark notification as read
  await _markNotificationAsRead(data['notificationId']);
  
  // DO NOT NAVIGATE - Just mark as read
  print('Offer notification marked as read');
}

Future<void> _markNotificationAsRead(String notificationId) async {
  // Call your API to mark notification as read
  // Example:
  try {
    final response = await http.post(
      Uri.parse('YOUR_API_URL/markNotificationReadByClient'),
      body: json.encode({
        'notificationId': notificationId,
        'clientUid': currentUserUid,
      }),
      headers: {'Content-Type': 'application/json'},
    );
    
    if (response.statusCode == 200) {
      print('Notification marked as read: $notificationId');
    }
  } catch (e) {
    print('Error marking notification as read: $e');
  }
}
```

### Step 4: Handle Scheduled Notification (Navigate to Page)

```dart
Future<void> _handleScheduledNotificationClick(Map<String, dynamic> data) async {
  final String notificationType = data['type'] ?? '';
  
  print('Scheduled notification clicked: $notificationType');
  
  // Mark notification as read
  await _markNotificationAsRead(data['notificationId']);
  
  // Navigate based on notification type
  switch (notificationType) {
    case 'lavage':
      _navigateToLavagePage();
      break;
    case 'photoshoot':
      _navigateToPhotoshootPage();
      break;
    case 'vehicleOnline':
      _navigateToVehicleOnlinePage();
      break;
    case 'newVisite':
      _navigateToNewVisitePage();
      break;
    default:
      print('Unknown notification type: $notificationType');
  }
}
```

### Step 5: Navigation Methods

Implement navigation for each notification type:

```dart
void _navigateToLavagePage() {
  Navigator.pushNamed(context, '/lavage');
  // OR show a custom screen/dialog for car wash
  // Example: Show a screen with car wash instructions and photos
}

void _navigateToPhotoshootPage() {
  Navigator.pushNamed(context, '/photoshoot');
  // OR show a custom screen for photo shoot
  // Example: Show a screen with photo shoot schedule and preparation tips
}

void _navigateToVehicleOnlinePage() {
  Navigator.pushNamed(context, '/vehicle-online');
  // OR show a custom screen for vehicle online status
  // Example: Show a screen confirming vehicle is now online
}

void _navigateToNewVisitePage() {
  Navigator.pushNamed(context, '/new-visit');
  // OR show a custom screen for new visit
  // Example: Show a screen with visit details and schedule
}
```

---

## Complete Example

Here's a complete example integrating all the above:

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NotificationHandler {
  final BuildContext context;
  final String currentUserUid;
  
  NotificationHandler({
    required this.context,
    required this.currentUserUid,
  });
  
  void initialize() {
    // Handle notification when app is in foreground/background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification clicked (app in background): ${message.data}');
      _handleNotificationClick(message.data);
    });
    
    // Handle notification when app is terminated
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print('Notification clicked (app terminated): ${message.data}');
        _handleNotificationClick(message.data);
      }
    });
  }
  
  void _handleNotificationClick(Map<String, dynamic> data) {
    final String type = data['type'] ?? '';
    
    if (type == 'offer') {
      _handleOfferNotificationClick(data);
    } else if (['lavage', 'photoshoot', 'vehicleOnline', 'newVisite'].contains(type)) {
      _handleScheduledNotificationClick(data);
    } else {
      print('Unknown notification type: $type');
    }
  }
  
  Future<void> _handleOfferNotificationClick(Map<String, dynamic> data) async {
    final String offerId = data['offerId'] ?? '';
    final String notificationId = data['notificationId'] ?? '';
    
    print('Offer notification clicked: $offerId');
    
    // Mark notification as read
    await _markNotificationAsRead(notificationId);
    
    // DO NOT NAVIGATE - Just mark as read
    print('Offer notification marked as read');
    
    // Optionally show a snackbar or toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Offre reçue: ${data['price']}€')),
    );
  }
  
  Future<void> _handleScheduledNotificationClick(Map<String, dynamic> data) async {
    final String notificationType = data['type'] ?? '';
    final String notificationId = data['notificationId'] ?? '';
    
    print('Scheduled notification clicked: $notificationType');
    
    // Mark notification as read
    await _markNotificationAsRead(notificationId);
    
    // Navigate based on notification type
    switch (notificationType) {
      case 'lavage':
        Navigator.pushNamed(context, '/lavage');
        break;
      case 'photoshoot':
        Navigator.pushNamed(context, '/photoshoot');
        break;
      case 'vehicleOnline':
        Navigator.pushNamed(context, '/vehicle-online');
        break;
      case 'newVisite':
        Navigator.pushNamed(context, '/new-visit');
        break;
      default:
        print('Unknown notification type: $notificationType');
    }
  }
  
  Future<void> _markNotificationAsRead(String notificationId) async {
    if (notificationId.isEmpty) return;
    
    try {
      final response = await http.post(
        Uri.parse('YOUR_API_URL/markNotificationReadByClient'),
        body: json.encode({
          'notificationId': notificationId,
          'clientUid': currentUserUid,
        }),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        print('Notification marked as read: $notificationId');
      } else {
        print('Failed to mark notification as read: ${response.statusCode}');
      }
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }
}
```

---

## Usage in Main App

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late NotificationHandler _notificationHandler;
  
  @override
  void initState() {
    super.initState();
    
    // Initialize notification handler after getting context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notificationHandler = NotificationHandler(
        context: context,
        currentUserUid: 'CURRENT_USER_UID', // Get from auth
      );
      _notificationHandler.initialize();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Depot Camp',
      routes: {
        '/': (context) => HomePage(),
        '/lavage': (context) => LavagePage(),
        '/photoshoot': (context) => PhotoshootPage(),
        '/vehicle-online': (context) => VehicleOnlinePage(),
        '/new-visit': (context) => NewVisitePage(),
      },
    );
  }
}
```

---

## Custom Screens for Each Notification Type

### 1. Lavage Page (Car Wash)
```dart
class LavagePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lavage de véhicule')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_car_wash, size: 100, color: Colors.blue),
            SizedBox(height: 20),
            Text(
              'Votre véhicule nécessite un lavage',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text('Prenez rendez-vous pour un lavage professionnel'),
          ],
        ),
      ),
    );
  }
}
```

### 2. Photoshoot Page
```dart
class PhotoshootPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Séance photo')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_camera, size: 100, color: Colors.purple),
            SizedBox(height: 20),
            Text(
              'Séance photo programmée',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text('Préparez votre véhicule pour la séance photo'),
          ],
        ),
      ),
    );
  }
}
```

### 3. Vehicle Online Page
```dart
class VehicleOnlinePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Véhicule en ligne')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_upload, size: 100, color: Colors.orange),
            SizedBox(height: 20),
            Text(
              'Votre véhicule est maintenant en ligne',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text('Visible par les acheteurs potentiels'),
          ],
        ),
      ),
    );
  }
}
```

### 4. New Visit Page
```dart
class NewVisitePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nouvelle visite')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event, size: 100, color: Colors.teal),
            SizedBox(height: 20),
            Text(
              'Nouvelle visite programmée',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text('Préparez-vous pour la visite'),
          ],
        ),
      ),
    );
  }
}
```

---

## Testing

### Test Scheduled Notification
1. Create a scheduled notification in backoffice
2. Wait for notification to be sent
3. Click notification on mobile device
4. Verify:
   - ✅ Notification marked as read
   - ✅ Navigated to correct page based on type
   - ✅ Correct screen displayed

### Test Offer Notification
1. Create and activate an offer in backoffice
2. Wait for notification to be sent
3. Click notification on mobile device
4. Verify:
   - ✅ Notification marked as read
   - ✅ NO navigation occurred
   - ✅ User stays on current screen

---

## Summary

| Notification Type | Action on Click | Navigation |
|------------------|-----------------|------------|
| **Offer** | Mark as read | ❌ No navigation |
| **Lavage** | Mark as read | ✅ Navigate to lavage page |
| **Photoshoot** | Mark as read | ✅ Navigate to photoshoot page |
| **Vehicle Online** | Mark as read | ✅ Navigate to vehicle online page |
| **New Visit** | Mark as read | ✅ Navigate to new visit page |

---

## Notes

- All notifications are automatically saved to Firestore `notifications` collection
- Each notification has a corresponding entry in `notificationReadStatus` collection
- Mark as read using the existing `markNotificationReadByClient` API endpoint
- Always handle errors gracefully when marking notifications as read
- Test on both iOS and Android devices
- Consider handling notification click when app is in different states (foreground, background, terminated)

---

## API Reference

### Mark Notification as Read
**Endpoint:** `POST /markNotificationReadByClient`

**Request Body:**
```json
{
  "notificationId": "notif123",
  "clientUid": "user123"
}
```

**Response:**
```json
{
  "success": "Notification marquée comme lue"
}
```
