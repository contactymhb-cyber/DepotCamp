import 'package:depotcamp_backoffice/repository/admin_user.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;

  const factory AuthState.loading() = _Loading;

  const factory AuthState.authenticated({
    required AdminUser user,
  }) = _Authenticated;

  const factory AuthState.unauthenticated() = _Unauthenticated;

  const factory AuthState.error({
    required String message,
  }) = _Error;

  const factory AuthState.passwordResetSent({
    required String message,
  }) = _PasswordReset;
}