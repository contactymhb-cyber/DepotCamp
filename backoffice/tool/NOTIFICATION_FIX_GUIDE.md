# Firebase Web Notifications Fix Guide

## Problem
Browser notifications not showing when tab is in background or browser is minimized.

## Root Causes
1. Service worker not registered before Firebase initialization
2. VAPID key not used in web getToken() call
3. Service worker not handling background messages properly
4. Timing issues between service worker and Firebase initialization

## Solution Files

### 1. Use the Fixed Templates
Replace your current template files with the fixed versions:
- `index_fixed.html.template` → `web/index.html.template`
- `firebase-messaging-sw_fixed.js.template` → `web/firebase-messaging-sw.js.template`

### 2. Run Configuration
```bash
python3 configure_web_fixed.py dev
# or
python3 configure_web_fixed.py prod
```

## Key Changes Made

### index.html Changes:
- Register service worker BEFORE Firebase initialization
- Use proper Firebase SDK version (10.7.0) consistently
- Pass VAPID key to getToken()
- Pass service worker registration to getToken()
- Handle foreground messages with onMessage()
- Store messaging instance globally for Flutter access

### firebase-messaging-sw.js Changes:
- Use consistent Firebase SDK version (10.7.0)
- Add skipWaiting() and clients.claim() for immediate activation
- Properly return promise from onBackgroundMessage
- Add notification click handling to focus/open app
- Add notification actions (View/Dismiss)

## Testing Checklist

### 1. Clear Browser Data
```javascript
// Run in browser console
navigator.serviceWorker.getRegistrations().then(function(registrations) {
  for(let registration of registrations) {
    registration.unregister();
  }
});
// Then clear site data: Chrome → Settings → Privacy → Clear browsing data
```

### 2. Check Permissions
```javascript
// Run in browser console
Notification.requestPermission().then(permission => console.log('Permission:', permission));
```

### 3. Verify Service Worker
- Chrome: Open DevTools → Application → Service Workers
- Should show firebase-messaging-sw.js as "Activated and is running"

### 4. Test Notifications
```bash
# Test notification using curl (replace YOUR_FCM_TOKEN and YOUR_SERVER_KEY)
curl -X POST https://fcm.googleapis.com/fcm/send \
  -H "Authorization: key=YOUR_SERVER_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "YOUR_FCM_TOKEN",
    "notification": {
      "title": "Test Notification",
      "body": "This is a test message",
      "icon": "/icons/Icon-192.png"
    },
    "priority": "high"
  }'
```

## Browser Requirements
- Chrome 50+, Firefox 44+, Edge 17+
- HTTPS required (or localhost for testing)
- Notifications permission must be granted

## Troubleshooting

### Notifications not showing:
1. Check browser console for errors
2. Verify service worker is active in DevTools
3. Ensure notification permissions are granted
4. Check if Do Not Disturb is enabled on OS
5. Try incognito/private browsing mode

### Token generation fails:
1. Check VAPID key is correct for environment
2. Ensure Firebase project has FCM enabled
3. Verify service worker is registered

### Service worker issues:
```javascript
// Debug service worker in console
navigator.serviceWorker.ready.then(reg => {
  console.log('SW Ready:', reg);
  console.log('Scope:', reg.scope);
  console.log('Active:', reg.active);
});
```

## Additional Flutter Integration

In your Flutter code, ensure you're handling tokens properly:

```dart
// In your NotificationService
Future<void> initialize() async {
  if (kIsWeb) {
    // Get token from JavaScript
    final token = await _getWebToken();
    if (token != null) {
      await saveTokenToServer(token);
    }
  }
}

Future<String?> _getWebToken() async {
  if (kIsWeb) {
    // Access token stored by JavaScript
    final token = html.window.localStorage['fcmToken'];
    return token;
  }
  return null;
}
```

## Production Deployment

1. Ensure HTTPS is enabled
2. Service worker must be at root path (/)
3. Check Content Security Policy allows Firebase domains
4. Monitor Firebase Console for delivery metrics

## Success Indicators
✓ Service worker shows "Activated and is running"
✓ FCM token is generated in console
✓ Notifications appear when tab is in background
✓ Clicking notification focuses/opens app
✓ No errors in browser console
