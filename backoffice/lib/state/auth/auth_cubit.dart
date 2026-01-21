import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/notification_service.dart';
import 'package:depotcamp_backoffice/repository/admin_user.dart';
import 'package:depotcamp_backoffice/repository/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;
  StreamSubscription<AdminUser?>? _userSubscription;

  AuthCubit({required AuthRepository authRepository})
    : _repository = authRepository,
      super(const AuthState.initial()) {
    _userSubscription = _repository.user.listen(_onUserChanged);
  }

  void _onUserChanged(AdminUser? user) {
    if (user != null) {
      emit(AuthState.authenticated(user: user));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> signInWithEmailAndPassword({
    required Environment environment,
    required NotificationService notificationService,
    required String email,
    required String password,
  }) async {
    // Validate inputs
    if (email.isEmpty || password.isEmpty) {
      emit(const AuthState.error(message: 'Veuillez remplir tous les champs'));
      return;
    }

    emit(const AuthState.loading());

    final Either<String, AdminUser> authenticationResult = await _repository
        .signInWithEmailAndPassword(
          email: email,
          password: password,
          environment: environment,
        );
    await authenticationResult.fold(
      (String failure) async => emit(AuthState.error(message: failure)),
      (AdminUser user) async {
        await notificationService.onAdminLogin();
        emit(AuthState.authenticated(user: user));
        await Future.delayed(const Duration(milliseconds: 100));
      },
    );
  }

  Future<void> resetPassword(Environment environment, String email) async {
    final result = await _repository.resetPassword(environment, email);

    result.fold(
      (String failure) => emit(AuthState.error(message: failure)),
      (String message) => emit(AuthState.passwordResetSent(message: message)),
    );
  }

  Future<void> signOut(NotificationService notificationService) async {
    emit(const AuthState.loading());
    try {
      await _repository.signOut();
      await notificationService.onAdminLogout();
      emit(const AuthState.unauthenticated());
    } catch (e) {
      emit(AuthState.error(message: 'Impossible de se déconnecter'));
    }
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}
