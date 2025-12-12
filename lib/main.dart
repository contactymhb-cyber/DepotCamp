import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/presentation/environment.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/screens/depot_camp_app.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_crashlytics/firebase_crashlytics.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:flutter/material.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final FirebaseApp firebaseApp = await Firebase.initializeApp(
    options: Environment.flavor.firebaseOptions,
    name: Environment.flavor.firebaseOptions.projectId,
  );
  final FirebaseCrashlytics crashlytics = FirebaseCrashlytics.instance;
  final FirebaseAuth firebaseAuth = FirebaseAuth.instanceFor(app: firebaseApp);
  final FirebaseFirestore firestore = FirebaseFirestore.instanceFor(
    app: firebaseApp,
  );
  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  final FirebaseStorage firebaseStorage = FirebaseStorage.instanceFor(
    app: firebaseApp,
  );
  await firebaseApp.setAutomaticDataCollectionEnabled(true);
  await crashlytics.setCrashlyticsCollectionEnabled(true);

  // Initialize dependency injection (includes Dio and NotificationService)
  await initAppDependencies(
    firebaseApp: firebaseApp,
    crashlytics: crashlytics,
    firebaseAuth: firebaseAuth,
    firestore: firestore,
    firebaseMessaging: firebaseMessaging,
    firebaseStorage: firebaseStorage,
  );

  // Initialize NotificationService after dependency injection
  await getIt<NotificationService>().initialize();

  runApp(const DepotCampApp());
}
