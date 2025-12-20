import "package:depotcamp/home/data/datasource/home_source_api.dart";
import "package:depotcamp/home/data/datasource/home_source_firestore.dart";
import "package:depotcamp/home/data/repository/home_repository_impl.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:depotcamp/home/domain/usecases/accept_immediate_sell.dart";
import "package:depotcamp/home/domain/usecases/boost_sell_price.dart";
import "package:depotcamp/home/domain/usecases/get_chat_metadata.dart";
import "package:depotcamp/home/domain/usecases/get_client_notifications.dart";
import "package:depotcamp/home/domain/usecases/mark_chat_as_read.dart";
import "package:depotcamp/home/domain/usecases/mark_notification_read_by_client.dart";
import "package:depotcamp/home/domain/usecases/send_message.dart";
import "package:depotcamp/home/domain/usecases/set_mode.dart";
import "package:depotcamp/home/domain/usecases/update_referrals.dart";
import "package:depotcamp/home/domain/usecases/update_sell_price.dart";
import "package:depotcamp/home/domain/usecases/watch_client.dart";
import "package:depotcamp/home/domain/usecases/watch_messages.dart";
import "package:depotcamp/home/domain/usecases/watch_notifications.dart";
import "package:depotcamp/home/domain/usecases/watch_price_gauge.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:get_it/get_it.dart";

void injectHomeDependencies(GetIt getIt) {
  // Data sources
  getIt.registerLazySingleton<HomeSourceFirestore>(
    () => HomeSourceFirestoreImpl(firestore: getIt()),
  );

  getIt.registerLazySingleton<HomeSourceApi>(
    () => HomeSourceApiImpl(dio: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(sourceFirestore: getIt(), sourceApi: getIt()),
  );

  // Use cases
  getIt.registerLazySingleton<UseCaseWatchClient>(
    () => UseCaseWatchClient(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseWatchMessages>(
    () => UseCaseWatchMessages(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseGetChatMetadata>(
    () => UseCaseGetChatMetadata(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseMarkChatAsRead>(
    () => UseCaseMarkChatAsRead(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseSendMessage>(
    () => UseCaseSendMessage(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseSetMode>(
    () => UseCaseSetMode(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseUpdateReferrals>(
    () => UseCaseUpdateReferrals(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseUpdateSellPrice>(
    () => UseCaseUpdateSellPrice(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseAcceptImmediateSell>(
    () => UseCaseAcceptImmediateSell(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseGetClientNotifications>(
    () => UseCaseGetClientNotifications(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseMarkNotificationReadByClient>(
    () => UseCaseMarkNotificationReadByClient(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseWatchNotifications>(
    () => UseCaseWatchNotifications(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseWatchPriceGauge>(
    () => UseCaseWatchPriceGauge(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseBoostSellPrice>(
    () => UseCaseBoostSellPrice(repository: getIt()),
  );

  // Cubit
  getIt.registerLazySingleton<HomeCubit>(
    () => HomeCubit(
      useCaseWatchClient: getIt(),
      useCaseWatchMessages: getIt(),
      useCaseGetChatMetadata: getIt(),
      useCaseMarkChatAsRead: getIt(),
      useCaseSendMessage: getIt(),
      useCaseSetMode: getIt(),
      useCaseUpdateReferrals: getIt(),
      useCaseUpdateSellPrice: getIt(),
      useCaseAcceptImmediateSell: getIt(),
      useCaseGetClientNotifications: getIt(),
      useCaseMarkNotificationReadByClient: getIt(),
      useCaseWatchNotifications: getIt(),
      useCaseGetCurrentUser: getIt(),
      useCasePickImages: getIt(),
      useCasePickVideo: getIt(),
      useCasePickFile: getIt(),
      useCaseUploadAttachment: getIt(),
      useCaseCancelUpload: getIt(),
      useCaseWatchPriceGauge: getIt(),
      useCaseBoostSellPrice: getIt(),
    ),
  );
}
