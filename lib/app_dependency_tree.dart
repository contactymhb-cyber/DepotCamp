import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/data/datasources/app_remote_data_source.dart";
import "package:depotcamp/app/data/repository/app_repository_impl.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/home/home_injection.dart";
import "package:depotcamp/login/login_injection.dart";
import "package:dio/dio.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_crashlytics/firebase_crashlytics.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:get_it/get_it.dart";
import "package:pretty_dio_logger/pretty_dio_logger.dart";

final GetIt getIt = GetIt.instance;

Future<void> initAppDependencies({
  required FirebaseApp firebaseApp,
  required FirebaseCrashlytics crashlytics,
  required FirebaseAuth firebaseAuth,
  required FirebaseFirestore firestore,
  required FirebaseMessaging firebaseMessaging,
}) async {
  // Register Firebase instances
  getIt.registerSingleton<FirebaseApp>(firebaseApp);
  getIt.registerSingleton<FirebaseCrashlytics>(crashlytics);
  getIt.registerSingleton<FirebaseAuth>(firebaseAuth);
  getIt.registerSingleton<FirebaseFirestore>(firestore);
  getIt.registerSingleton<FirebaseMessaging>(firebaseMessaging);

  // Data sources
  getIt.registerLazySingleton<AppRemoteDataSource>(
    () => AppRemoteDataSourceImpl(dio: getIt()),
  );

  // Register Dio with interceptors
  getIt.registerSingleton<Dio>(
    Dio()
      ..interceptors.addAll(<Interceptor>[
        PrettyDioLogger(
          responseHeader: true,
          requestBody: true,
          requestHeader: true,
        ),
        // AuthorizationInterceptor(),

        // Response interceptor (handles auth errors)
        // ResponseInterceptor(
        //   onTokenExpired: () async => firebaseAuth.signOut(),
        //   onUnauthorized: () async => firebaseAuth.signOut(),
        // ),
      ]),
  );

  // Repositories
  getIt.registerLazySingleton<AppRepository>(
    () => AppRepositoryImpl(remote: getIt()),
  );

  // Register NotificationService
  getIt.registerSingleton<NotificationService>(
    NotificationService(
      firebaseAuth: firebaseAuth,
      firebaseMessaging: firebaseMessaging,
      appRepository: getIt<AppRepository>(),
    ),
  );

  // Initialize feature dependencies
  injectLoginDependencies(getIt);
  injectHomeDependencies(getIt);
}
