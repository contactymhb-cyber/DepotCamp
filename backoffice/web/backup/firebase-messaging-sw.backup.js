importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-messaging-compat.js');

// Replace with your Firebase config from Firebase Console
const firebaseConfig = {
      apiKey: "AIzaSyA2BnJqHuCrv4Il3VqPi0WmNesdQRWuXsE",
      authDomain: "depot-camp---dev.firebaseapp.com",
      projectId: "depot-camp---dev",
      storageBucket: "depot-camp---dev.firebasestorage.app",
      messagingSenderId: "822593962911",
      appId: "1:822593962911:web:38c65ca43ee0a354c1b3aa",
      measurementId: "G-PSFK32JBP7"
    };
firebase.initializeApp(firebaseConfig);
const messaging = firebase.messaging();

// Background message handler
//messaging.onBackgroundMessage(function(payload) {
//  console.log('Received background message ', payload);
//
//  const notificationTitle = payload.notification.title || 'Nouveau message';
//  const notificationOptions = {
//    body: payload.notification.body || '',
//    icon: '/favicon.png',
//    badge: '/favicon.png',
//    tag: 'chat-notification',
//    data: payload.data,
//    requireInteraction: true,
//    actions: [
//      { action: 'open', title: 'Voir le chat' }
//    ]
//  };
//
//  self.registration.showNotification(notificationTitle, notificationOptions);
//});

messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Received background message', payload);

  const notification = payload.notification || {};
    const notificationTitle = notification.title || "New Notification";
    const notificationOptions = {
      body: notification.body || "You have a new message",
      icon: "/icons/Icon-192.png",
      badge: "/icons/Icon-192.png"
    };


  // Show browser notification
  self.registration.showNotification(notificationTitle, notificationOptions);

//if (Notification.permission === "granted") {
//console.log("Checking notification permission to show notification");
//    navigator.serviceWorker.getRegistration().then(function (registration) {
//      if (registration) {
//      console.log("Service worker registration is available");
//        registration.showNotification(notificationTitle || "New Message", {
//          body: notification.body || "",
//          icon: "/icons/Icon-192.png",
//          tag: "chat-notification"
//        });
//      } else {
//        console.warn("No service worker registration available.");
//      }
//    });
//  } else {
//  console.warn("Notification permission is not granted");
//  }
 });


// Handle notification clicks
//self.addEventListener('notificationclick', function(event) {
//  event.notification.close();
//
//  const urlToOpen = new URL('/', self.location.origin).href;
//
//  if (event.action === 'open' || !event.action) {
//    event.waitUntil(
//      clients.matchAll({type: 'window', includeUncontrolled: true})
//        .then(function(windowClients) {
//          // Focus existing window if available
//          for (var i = 0; i < windowClients.length; i++) {
//            var client = windowClients[i];
//            if (client.url.includes(self.location.origin) && 'focus' in client) {
//              return client.focus();
//            }
//          }
//          // Open new window if needed
//          if (clients.openWindow) {
//            return clients.openWindow(urlToOpen);
//          }
//        })
//    );
//  }
//});

//self.addEventListener('push', function(event) {
//  const payload = event.data.json();
//  console.log("Push received:", payload);
//
//  const notificationTitle = payload.notification?.title || "New Message";
//  const notificationOptions = {
//    body: payload.notification?.body || "You have a new notification",
//    icon: "/icons/Icon-192.png",
//    badge: "/icons/Icon-192.png",
//  };
//  self.registration.showNotification(notificationTitle, notificationOptions);
//});
