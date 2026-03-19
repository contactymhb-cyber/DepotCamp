import "package:depotcamp/login/data/datasource/auth_source_api.dart";
import "package:depotcamp/login/data/datasource/auth_source_firebase.dart";
import "package:depotcamp/login/data/repository/auth_repository_impl.dart";
import "package:depotcamp/login/domain/repository/auth_repository.dart";
import "package:depotcamp/login/domain/usecases/get_current_user.dart";
import "package:depotcamp/login/domain/usecases/login.dart";
import "package:depotcamp/login/domain/usecases/logout.dart";
import "package:depotcamp/login/domain/usecases/reset_password.dart";
import "package:depotcamp/login/domain/usecases/save_fcm_token.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:get_it/get_it.dart";

void injectLoginDependencies(GetIt getIt) {
  // Data sources
  getIt.registerLazySingleton<AuthSourceFirebase>(
    () => AuthSourceFirebaseImpl(firebaseAuth: getIt()),
  );

  getIt.registerLazySingleton<AuthSourceApi>(
    () => AuthSourceApiImpl(dio: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sourceFirebase: getIt(), sourceApi: getIt()),
  );

  // Use cases
  getIt.registerLazySingleton<UseCaseLogin>(
    () => UseCaseLogin(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseLogout>(
    () => UseCaseLogout(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseGetCurrentUser>(
    () => UseCaseGetCurrentUser(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseResetPassword>(
    () => UseCaseResetPassword(repository: getIt()),
  );

  getIt.registerLazySingleton<UseCaseSaveFCMToken>(
    () => UseCaseSaveFCMToken(repository: getIt()),
  );

  // Cubit
  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(
      useCaseLogin: getIt(),
      useCaseLogout: getIt(),
      useCaseGetCurrentUser: getIt(),
      useCaseResetPassword: getIt(),
      useCaseSaveFCMToken: getIt(),
    ),
  );
}
