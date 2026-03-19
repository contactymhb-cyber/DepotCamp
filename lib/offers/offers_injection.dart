import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/services/crashlytics_service.dart";
import "package:depotcamp/offers/data/datasource/offer_source_api.dart";
import "package:depotcamp/offers/data/repository/offer_repository_impl.dart";
import "package:depotcamp/offers/domain/repository/offer_repository.dart";
import "package:depotcamp/offers/domain/usecases/accept_offer.dart";
import "package:depotcamp/offers/domain/usecases/get_active_offer.dart";
import "package:depotcamp/offers/domain/usecases/reject_offer.dart";
import "package:depotcamp/offers/presentation/state/cubit/offer_cubit.dart";
import "package:dio/dio.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:get_it/get_it.dart";

final GetIt getIt = GetIt.instance;

void setupOffersInjection() {
  // Data sources
  getIt.registerLazySingleton<OfferSourceApi>(
    () => OfferSourceApiImpl(dio: getIt<Dio>()),
  );

  // Repositories
  getIt.registerLazySingleton<OfferRepository>(
    () => OfferRepositoryImpl(sourceApi: getIt<OfferSourceApi>()),
  );

  // Use cases
  getIt.registerLazySingleton<UseCaseGetActiveOffer>(
    () => UseCaseGetActiveOffer(repository: getIt<OfferRepository>()),
  );

  getIt.registerLazySingleton<UseCaseAcceptOffer>(
    () => UseCaseAcceptOffer(repository: getIt<OfferRepository>()),
  );

  getIt.registerLazySingleton<UseCaseRejectOffer>(
    () => UseCaseRejectOffer(repository: getIt<OfferRepository>()),
  );

  // Cubit
  getIt.registerFactory<OfferCubit>(
    () => OfferCubit(
      firebaseAuth: getIt<FirebaseAuth>(),
      useCaseGetActiveOffer: getIt<UseCaseGetActiveOffer>(),
      useCaseAcceptOffer: getIt<UseCaseAcceptOffer>(),
      useCaseRejectOffer: getIt<UseCaseRejectOffer>(),
      analyticsService: getIt<AnalyticsService>(),
      crashlyticsService: getIt<CrashlyticsService>(),
    ),
  );
}
