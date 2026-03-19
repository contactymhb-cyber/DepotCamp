import "dart:io";
import "package:firebase_core/firebase_core.dart";

class Environment {
  Environment._();

  static const String _env = String.fromEnvironment(
    "ENV",
    defaultValue: "prod",
  );

  static Flavor get flavor => _env.toFlavor;
}

enum Flavor { dev, prod }

extension FlavorExtensions on Flavor {
  String get readableName {
    if (this == Flavor.dev) return "dev";
    if (this == Flavor.prod) return "prod";
    throw FormatException("invalid flavor string: $this");
  }

  FirebaseOptions get firebaseOptions {
    switch (this) {
      case Flavor.dev:
        if (Platform.isAndroid) {
          return const FirebaseOptions(
            apiKey: "AIzaSyA2BnJqHuCrv4Il3VqPi0WmNesdQRWuXsE",
            appId: "1:822593962911:android:f25482a886033f34c1b3aa",
            messagingSenderId: "822593962911",
            projectId: "depot-camp---dev",
            storageBucket: "depot-camp---dev.firebasestorage.app",
          );
        } else if (Platform.isIOS) {
          return const FirebaseOptions(
            apiKey: "AIzaSyBMeARB8QrK7OZLpEiMtbbRn9JB4S0eIy8",
            appId: "1:822593962911:ios:58b64c778b219cbac1b3aa",
            messagingSenderId: "822593962911",
            projectId: "depot-camp---dev",
            storageBucket: "depot-camp---dev.firebasestorage.app",
            iosBundleId: "com.depotcamp.app.dev",
          );
        } else {
          throw const FormatException("Unsupported platform");
        }
      case Flavor.prod:
        if (Platform.isAndroid) {
          return const FirebaseOptions(
            apiKey: "AIzaSyBDPQdbskttEh6rTBftHagbVNsnd6QEBnM",
            appId: "1:479050043463:android:af0b5eac379ea4952de162",
            messagingSenderId: "479050043463",
            projectId: "depotcamp-prod",
            storageBucket: "depotcamp-prod.firebasestorage.app",
          );
        } else if (Platform.isIOS) {
          return const FirebaseOptions(
            apiKey: "AIzaSyDk3L5dXyKyTOLGGrKMjplrJJQWiZRcidU",
            appId: "1:479050043463:ios:7e3b07833c82eb1c2de162",
            messagingSenderId: "479050043463",
            projectId: "depotcamp-prod",
            storageBucket: "depotcamp-prod.firebasestorage.app",
            iosBundleId: "com.depotcamp.app",
          );
        } else {
          throw const FormatException("Unsupported platform");
        }
    }
  }

  // ===== Add API endpoints here =====
  String get _baseUrl {
    switch (this) {
      case Flavor.dev:
        return "https://us-central1-depot-camp---dev.cloudfunctions.net";
      case Flavor.prod:
        return "https://us-central1-depotcamp-prod.cloudfunctions.net";
    }
  }

  String get apiSaveFCMToken => "$_baseUrl/saveFCMToken";
  String get apiSetMode => "$_baseUrl/setMode";
  String get apiSendMessage => "$_baseUrl/sendMessage";
  String get apiUpdateReferrals => "$_baseUrl/updateReferrals";
  String get apiUpdateSellPrice => "$_baseUrl/updateSellPrice";
  String get apiAcceptImmediateSell => "$_baseUrl/acceptImmediateSell";
  String get apiVerifyClient => "$_baseUrl/verifyClient";
  String get apiResetPassword => "$_baseUrl/resetPassword";
  String get apiMarkChatAsReadByClient => "$_baseUrl/markChatAsReadByClient";
  String get apiGetClientNotifications => "$_baseUrl/getClientNotifications";
  String get apiMarkNotificationReadByClient => "$_baseUrl/markNotificationReadByClient";
  String get apiBoostSell => "$_baseUrl/boostSell";
  String get apiGetClientAnomalies => "$_baseUrl/getClientAnomalies";
  String get apiMarkAnomalyAsRead => "$_baseUrl/markAnomalyAsRead";
  String get apiGetActiveOffer => "$_baseUrl/getActiveOffer";
  String get apiAcceptOffer => "$_baseUrl/acceptOffer";
  String get apiRejectOffer => "$_baseUrl/rejectOffer";
}

extension _StringExtensions on String {
  Flavor get toFlavor {
    if (this == "dev") return Flavor.dev;
    if (this == "prod") return Flavor.prod;
    throw FormatException("invalid flavor string: $this");
  }
}
