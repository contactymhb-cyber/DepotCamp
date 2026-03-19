import "package:depotcamp/anomaly/data/datasource/anomaly_source_api.dart";
import "package:depotcamp/anomaly/data/datasource/anomaly_source_firestore.dart";
import "package:depotcamp/anomaly/data/repository/anomaly_repository_impl.dart";
import "package:depotcamp/anomaly/domain/repository/anomaly_repository.dart";
import "package:depotcamp/anomaly/domain/usecases/mark_anomaly_as_read.dart";
import "package:depotcamp/anomaly/domain/usecases/watch_anomalies.dart";
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_cubit.dart";
import "package:get_it/get_it.dart";

final GetIt getIt = GetIt.instance;

void setupAnomalyInjection() {
  // Data sources
  getIt.registerLazySingleton<AnomalySourceApi>(
    () => AnomalySourceApiImpl(dio: getIt()),
  );

  getIt.registerLazySingleton<AnomalySourceFirestore>(
    () => AnomalySourceFirestoreImpl(dio: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<AnomalyRepository>(
    () => AnomalyRepositoryImpl(
      apiSource: getIt(),
      firestoreSource: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(
    () => UseCaseGetAnomalies(repository: getIt()),
  );

  getIt.registerLazySingleton(
    () => UseCaseMarkAnomalyAsRead(repository: getIt()),
  );

  // Cubit
  getIt.registerFactory(
    () => AnomalyCubit(
      getAnomalies: getIt(),
      markAsRead: getIt(),
    ),
  );
}
