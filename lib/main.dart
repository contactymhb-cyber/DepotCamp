import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/presentation/environment.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/screens/depot_camp_app.dart";
import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/services/crashlytics_service.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:firebase_analytics/firebase_analytics.dart";
import "package:firebase_app_check/firebase_app_check.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_crashlytics/firebase_crashlytics.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";

Future<void> main() async {
  // Run app in a guarded zone to catch all errors
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Initialize Firebase
      final FirebaseApp firebaseApp = await Firebase.initializeApp(
        options: Environment.flavor.firebaseOptions,
        name: Environment.flavor.firebaseOptions.projectId,
      );

      // Initialize Firebase instances
      final FirebaseCrashlytics crashlytics = FirebaseCrashlytics.instance;
      final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
      final FirebaseAuth firebaseAuth = FirebaseAuth.instanceFor(
        app: firebaseApp,
      );
      final FirebaseFirestore firestore = FirebaseFirestore.instanceFor(
        app: firebaseApp,
      );
      final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
      final FirebaseStorage firebaseStorage = FirebaseStorage.instanceFor(
        app: firebaseApp,
      );
      final FirebaseAppCheck appCheck = FirebaseAppCheck.instanceFor(
        app: firebaseApp,
      );
      await appCheck.activate();

      // Enable automatic data collection
      await firebaseApp.setAutomaticDataCollectionEnabled(true);

      // Hide status bar only, keep navigation bar visible
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: <SystemUiOverlay>[SystemUiOverlay.bottom],
      );
      // SystemChrome.setSystemUIOverlayStyle(
      //   const SystemUiOverlayStyle(statusBarColor: ColorsManager.mainBlueColor),
      // );

      // Initialize dependency injection
      await initAppDependencies(
        firebaseApp: firebaseApp,
        crashlytics: crashlytics,
        analytics: analytics,
        firebaseAuth: firebaseAuth,
        firestore: firestore,
        firebaseMessaging: firebaseMessaging,
        firebaseStorage: firebaseStorage,
      );

      // Initialize Crashlytics service with error handlers
      await getIt<CrashlyticsService>().initialize();

      // Initialize Analytics service
      await getIt<AnalyticsService>().initialize();

      // Initialize NotificationService
      await getIt<NotificationService>().initialize();

      // Log app opened event
      await getIt<AnalyticsService>().logAppOpened();

      runApp(const DepotCampApp());
    },
    (Object error, StackTrace stack) {
      // Log any errors that occur in the zone to Crashlytics
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}
