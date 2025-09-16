import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depotcamp/app/repository/repository.dart';
import 'package:depotcamp/app/ui/screens/app_widget.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/login/ui/state/cubit/auth_cubit.dart';
import 'package:device_preview/device_preview.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'app/ui/environment.dart';
import 'app/ui/notification_service.dart';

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
  await firebaseApp.setAutomaticDataCollectionEnabled(true);
  await crashlytics.setCrashlyticsCollectionEnabled(true);
  final Dio dio = Dio()
    ..interceptors.addAll([
      PrettyDioLogger(
        enabled: true,
        responseHeader: true,
        error: true,
        request: true,
        requestBody: true,
        requestHeader: true,
        responseBody: true,
      ),
      // AuthorizationInterceptor(),

      // Response interceptor (handles auth errors)
      // ResponseInterceptor(
      //   onTokenExpired: () async => firebaseAuth.signOut(),
      //   onUnauthorized: () async => firebaseAuth.signOut(),
      // ),
    ]);
  final NotificationService notificationService = NotificationService(
    dio: dio,
    firebaseAuth: firebaseAuth,
    firestore: firestore,
    firebaseMessaging: firebaseMessaging,
  );

  await notificationService.initialize();

  runApp(
    DevicePreview(
      enabled: !kReleaseMode, // Only enable in debug mode
      builder: (context) => MultiRepositoryProvider(
        providers: [
          RepositoryProvider<FirebaseApp>(create: (_) => firebaseApp),
          RepositoryProvider<FirebaseCrashlytics>(create: (_) => crashlytics),
          RepositoryProvider<FirebaseAuth>(create: (context) => firebaseAuth),
          RepositoryProvider<FirebaseFirestore>(create: (context) => firestore),
          RepositoryProvider<FirebaseFirestore>(create: (context) => firestore),
          RepositoryProvider<FirebaseMessaging>(
            create: (context) => firebaseMessaging,
          ),
          RepositoryProvider<Dio>(create: (context) => dio),
          RepositoryProvider<NotificationService>(
            create: (context) => notificationService,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => AuthCubit(
                Repository(
                  auth: context.read<FirebaseAuth>(),
                  firestore: context.read<FirebaseFirestore>(),
                  firebaseMessaging: context.read(),
                  dio: context.read(),
                ),
              ),
            ),
            BlocProvider(
              create: (context) => HomeCubit(
                Repository(
                  auth: context.read<FirebaseAuth>(),
                  firestore: context.read<FirebaseFirestore>(),
                  firebaseMessaging: context.read(),
                  dio: context.read(),
                ),
              ),
            ),
          ],
          child: const AppWidget(),
        ),
      ),
    ),
  );
}
