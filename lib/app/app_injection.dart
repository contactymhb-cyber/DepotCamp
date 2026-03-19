import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/data/datasources/app_config_data_source.dart";
import "package:depotcamp/app/data/datasources/app_remote_data_source.dart";
import "package:depotcamp/app/data/datasources/app_version_data_source.dart";
import "package:depotcamp/app/data/datasources/app_version_data_source_impl.dart";
import "package:depotcamp/app/data/repository/app_repository_impl.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";
import "package:depotcamp/app/domain/usecases/get_app_config.dart";
import "package:depotcamp/app/domain/usecases/get_app_version.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/services/crashlytics_service.dart";
import "package:dio/dio.dart";
import "package:firebase_analytics/firebase_analytics.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_crashlytics/firebase_crashlytics.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:get_it/get_it.dart";
import "package:pretty_dio_logger/pretty_dio_logger.dart";

void injectAppDependencies(
  GetIt getIt, {
  required FirebaseApp firebaseApp,
  required FirebaseCrashlytics crashlytics,
  required FirebaseAnalytics analytics,
  required FirebaseAuth firebaseAuth,
  required FirebaseFirestore firestore,
  required FirebaseMessaging firebaseMessaging,
  required FirebaseStorage firebaseStorage,
}) {
  // Register Firebase instances (global infrastructure)
  getIt.registerSingleton<FirebaseApp>(firebaseApp);
  getIt.registerSingleton<FirebaseCrashlytics>(crashlytics);
  getIt.registerSingleton<FirebaseAnalytics>(analytics);
  getIt.registerSingleton<FirebaseAuth>(firebaseAuth);
  getIt.registerSingleton<FirebaseFirestore>(firestore);
  getIt.registerSingleton<FirebaseMessaging>(firebaseMessaging);
  getIt.registerSingleton<FirebaseStorage>(firebaseStorage);

  // Register Crashlytics Service
  getIt.registerSingleton<CrashlyticsService>(
    CrashlyticsService(crashlytics: crashlytics),
  );

  // Register Analytics Service
  getIt.registerSingleton<AnalyticsService>(
    AnalyticsService(analytics: analytics),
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
        //   onTokenExpired: () async => getIt<FirebaseAuth>().signOut(),
        //   onUnauthorized: () async => getIt<FirebaseAuth>().signOut(),
        // ),
      ]),
  );

  // Data sources
  getIt.registerLazySingleton<AppRemoteDataSource>(
    () => AppRemoteDataSourceImpl(dio: getIt()),
  );
  getIt.registerLazySingleton<AppVersionDataSource>(
    AppVersionDataSourceImpl.new,
  );
  getIt.registerLazySingleton<AppConfigDataSource>(
    () => AppConfigDataSourceImpl(firestore: getIt<FirebaseFirestore>()),
  );

  // Repositories
  getIt.registerLazySingleton<AppRepository>(
    () => AppRepositoryImpl(
      remote: getIt(),
      versionDataSource: getIt(),
      appConfigDataSource: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<UseCaseGetAppVersion>(
    () => UseCaseGetAppVersion(repository: getIt()),
  );
  getIt.registerLazySingleton<UseCaseGetAppConfig>(
    () => UseCaseGetAppConfig(repository: getIt()),
  );

  // Register NotificationService
  getIt.registerSingleton<NotificationService>(
    NotificationService(
      firebaseAuth: getIt<FirebaseAuth>(),
      firebaseMessaging: getIt<FirebaseMessaging>(),
      appRepository: getIt<AppRepository>(),
    ),
  );
}
