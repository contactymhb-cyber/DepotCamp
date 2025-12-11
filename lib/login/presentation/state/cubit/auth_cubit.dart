import "package:dartz/dartz.dart";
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
    final Either<String, UserEntity> result = await _useCaseLogin(
      ParamsLogin(email: email, password: password),
    );
    result.fold(
      (String failure) => emit(AuthState.error(failure)),
      (UserEntity user) => emit(const AuthState.authenticated()),
    );
  }

  /// 🚪 Logout
  Future<void> logout() async {
    final Either<String, void> result = await _useCaseLogout();
    result.fold(
      (String failure) => emit(AuthState.error(failure)),
      (_) => emit(const AuthState.unauthenticated()),
    );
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
