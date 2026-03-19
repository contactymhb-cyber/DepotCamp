import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/anomaly/anomaly_injection.dart";
import "package:depotcamp/app/app_injection.dart";
import "package:depotcamp/chat/chat_injection.dart";
import "package:depotcamp/home/home_injection.dart";
import "package:depotcamp/login/login_injection.dart";
import "package:depotcamp/offers/offers_injection.dart";
import "package:firebase_analytics/firebase_analytics.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_crashlytics/firebase_crashlytics.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:get_it/get_it.dart";

final GetIt getIt = GetIt.instance;

Future<void> initAppDependencies({
  required FirebaseApp firebaseApp,
  required FirebaseCrashlytics crashlytics,
  required FirebaseAnalytics analytics,
  required FirebaseAuth firebaseAuth,
  required FirebaseFirestore firestore,
  required FirebaseMessaging firebaseMessaging,
  required FirebaseStorage firebaseStorage,
}) async {
  // Initialize feature dependencies
  injectAppDependencies(
    getIt,
    firebaseApp: firebaseApp,
    crashlytics: crashlytics,
    analytics: analytics,
    firebaseAuth: firebaseAuth,
    firestore: firestore,
    firebaseMessaging: firebaseMessaging,
    firebaseStorage: firebaseStorage,
  );
  injectLoginDependencies(getIt);
  injectHomeDependencies(getIt);
  injectChatDependencies(getIt);
  setupAnomalyInjection();
  setupOffersInjection();
}
