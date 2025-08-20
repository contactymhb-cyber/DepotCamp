import 'package:depotcamp/repository/api_exception.dart';
import 'package:depotcamp/repository/repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.dart';
part 'auth_cubit.freezed.dart';

class AuthCubit extends Cubit<AuthState> {
  final Repository _repository;

  AuthCubit(this._repository) : super(const AuthState.initial());

  /// 🔐 Login
  Future<void> login({required String email, required String password}) async {
    emit(const AuthState.loading());
    try {
      final user = await _repository.login(email: email, password: password);
      if (user != null) {
        emit(const AuthState.authenticated());
      } else {
        emit(const AuthState.unauthenticated());
      }
    } on ApiException catch (e) {
      emit(AuthState.error(e.message));
    } catch (_) {
      emit(const AuthState.error("Une erreur inattendue est survenue."));
    }
  }

  /// 🚪 Logout
  Future<void> logout() async {
    await _repository.logout();
    emit(const AuthState.unauthenticated());
  }

  /// 🔎 Check current session
  void checkAuth() {
    final user = _repository.getCurrentUser();
    if (user != null) {
      emit(const AuthState.authenticated());
    } else {
      emit(const AuthState.unauthenticated());
    }
  }
}
