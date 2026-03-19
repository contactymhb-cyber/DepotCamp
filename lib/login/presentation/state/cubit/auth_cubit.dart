import "package:dartz/dartz.dart";
import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/services/crashlytics_service.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:depotcamp/login/domain/entities/params.dart";
import "package:depotcamp/login/domain/entities/user_entity.dart";
import "package:depotcamp/login/domain/usecases/get_current_user.dart";
import "package:depotcamp/login/domain/usecases/login.dart";
import "package:depotcamp/login/domain/usecases/logout.dart";
import "package:depotcamp/login/domain/usecases/reset_password.dart";
import "package:depotcamp/login/domain/usecases/save_fcm_token.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "auth_cubit.freezed.dart";
part "auth_state.dart";

class AuthCubit extends Cubit<AuthState> {
  final UseCaseLogin _useCaseLogin;
  final UseCaseLogout _useCaseLogout;
  final UseCaseGetCurrentUser _useCaseGetCurrentUser;
  final UseCaseResetPassword _useCaseResetPassword;
  final UseCaseSaveFCMToken _useCaseSaveFCMToken;

  AuthCubit({
    required UseCaseLogin useCaseLogin,
    required UseCaseLogout useCaseLogout,
    required UseCaseGetCurrentUser useCaseGetCurrentUser,
    required UseCaseResetPassword useCaseResetPassword,
    required UseCaseSaveFCMToken useCaseSaveFCMToken,
  }) : _useCaseLogin = useCaseLogin,
       _useCaseLogout = useCaseLogout,
       _useCaseGetCurrentUser = useCaseGetCurrentUser,
       _useCaseResetPassword = useCaseResetPassword,
       _useCaseSaveFCMToken = useCaseSaveFCMToken,
       super(const AuthState.initial());

  /// 🔐 Login
  Future<void> login({required String email, required String password}) async {
    emit(const AuthState.loading());
    try {
      final Either<String, UserEntity> result = await _useCaseLogin(
        ParamsLogin(email: email, password: password),
      );
      result.fold(
        (String failure) {
          getIt<CrashlyticsService>().log("Login failed: $failure");
          getIt<AnalyticsService>().logError(
            errorType: "login_error",
            errorMessage: failure,
            screenName: "Login Screen",
          );
          emit(AuthState.error(failure));
        },
        (UserEntity user) {
          // Log successful login
          getIt<AnalyticsService>().logLogin("email");
          getIt<CrashlyticsService>().setUserId(user.uid);
          getIt<AnalyticsService>().setUserId(user.uid);
          if (user.email != null) {
            getIt<AnalyticsService>().setUserProperty(
              name: "user_email",
              value: user.email!,
            );
          }
          emit(const AuthState.authenticated());
        },
      );
    } catch (e, stack) {
      getIt<CrashlyticsService>().logError(
        e,
        stack,
        reason: "Login exception",
        fatal: false,
      );
      emit(AuthState.error(e.toString()));
    }
  }

  /// 🚪 Logout
  Future<void> logout() async {
    try {
      getIt<AnalyticsService>().logLogout();
      final Either<String, void> result = await _useCaseLogout();
      result.fold(
        (String failure) {
          getIt<CrashlyticsService>().log("Logout failed: $failure");
          emit(AuthState.error(failure));
        },
        (_) => emit(const AuthState.unauthenticated()),
      );
    } catch (e, stack) {
      getIt<CrashlyticsService>().logError(
        e,
        stack,
        reason: "Logout exception",
        fatal: false,
      );
      emit(AuthState.error(e.toString()));
    }
  }

  /// 🔎 Check current session
  Future<void> checkAuth() async {
    final Either<String, UserEntity?> result = _useCaseGetCurrentUser();
    result.fold((String failure) => emit(const AuthState.unauthenticated()), (
      UserEntity? user,
    ) async {
      if (user != null) {
        final String? fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null && user.email != null) {
          await _useCaseSaveFCMToken(
            ParamsSaveFCMToken(
              uid: user.uid,
              token: fcmToken,
              email: user.email!,
            ),
          );
        }
        emit(const AuthState.authenticated());
      } else {
        emit(const AuthState.unauthenticated());
      }
    });
  }

  UserEntity? get currentUser {
    final Either<String, UserEntity?> result = _useCaseGetCurrentUser();
    return result.fold((String failure) => null, (UserEntity? user) => user);
  }

  Future<void> resetPassword(String email) async {
    final Either<String, String> result = await _useCaseResetPassword(
      ParamsResetPassword(email: email),
    );

    result.fold(
      (String failure) => emit(AuthState.error(failure)),
      (String message) => emit(AuthState.passwordResetSent(message)),
    );
  }
}
