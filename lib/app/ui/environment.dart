import "dart:io";
import "package:firebase_core/firebase_core.dart";

class Environment {
  Environment._();

  static const String _env = String.fromEnvironment("ENV", defaultValue: "dev");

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
          throw const FormatException("Unsupported platform");
        } else {
          throw const FormatException("Unsupported platform");
        }
      case Flavor.prod:
        if (Platform.isAndroid) {
          return const FirebaseOptions(
            apiKey: "",
            appId: "",
            messagingSenderId: "",
            projectId: "",
            storageBucket: "",
          );
        } else if (Platform.isIOS) {
          throw const FormatException("Unsupported platform");
        } else {
          throw const FormatException("Unsupported platform");
        }
    }
  }

  // ===== Add API endpoints here =====
  String get _baseUrl {
    switch (this) {
      case Flavor.dev:
        return 'https://us-central1-depot-camp---dev.cloudfunctions.net';
      case Flavor.prod:
        throw Exception('Environment not supported');
    }
  }

  String get saveFCMToken => '$_baseUrl/saveFCMToken';
  String get setMode => '$_baseUrl/setMode';
  String get updateReferrals => '$_baseUrl/updateReferrals';
  String get updateSellPrice => '$_baseUrl/updateSellPrice';
  String get acceptImmediateSell => '$_baseUrl/acceptImmediateSell';
}

extension _StringExtensions on String {
  Flavor get toFlavor {
    if (this == "dev") return Flavor.dev;
    if (this == "prod") return Flavor.prod;
    throw FormatException("invalid flavor string: $this");
  }
}
