import 'package:depotcamp/app/repository/repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_cubit.freezed.dart';
part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final Repository _repository;

  AuthCubit(this._repository) : super(const AuthState.initial());

  /// 🔐 Login
  Future<void> login({required String email, required String password}) async {
    emit(const AuthState.loading());
    final userResult = await _repository.login(
      email: email,
      password: password,
    );
    userResult.fold(
      (String failure) => emit(AuthState.error(failure)),
      (User user) => emit(AuthState.authenticated()),
    );
  }

  /// 🚪 Logout
  Future<void> logout() async {
    await _repository.logout();
    emit(const AuthState.unauthenticated());
  }

  /// 🔎 Check current session
  Future<void> checkAuth() async {
    final user = _repository.getCurrentUser();
    if (user != null) {
      final String? fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await _repository.saveFCMToken(
          uid: user.uid,
          token: fcmToken,
          email: user.email!,
        );
      }
      emit(const AuthState.authenticated());
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  User? get currentUser => _repository.getCurrentUser();

  Future<void> resetPassword(String email) async {
    final result = await _repository.resetPassword(email);

    result.fold(
      (String failure) => emit(AuthState.error(failure)),
      (String message) => emit(AuthState.passwordResetSent(message)),
    );
  }
}
