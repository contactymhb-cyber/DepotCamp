import "package:depotcamp/app/domain/usecases/get_app_config.dart";
import "package:depotcamp/app/presentation/state/app_config_state.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";

/// Cubit that holds the app configuration (e.g. drawer image URL).
/// Populated during the splash screen and consumed by the drawer header.
class AppConfigCubit extends Cubit<AppConfigState> {
  AppConfigCubit({required UseCaseGetAppConfig useCaseGetAppConfig})
      : _useCaseGetAppConfig = useCaseGetAppConfig,
        super(const AppConfigState());

  final UseCaseGetAppConfig _useCaseGetAppConfig;

  /// Fetches the app config from Firestore (with SharedPreferences fallback).
  /// Called during the splash screen.
  Future<void> loadAppConfig() async {
    emit(state.copyWith(isLoading: true));

    final result = await _useCaseGetAppConfig();

    result.fold(
      (String failure) {
        debugPrint("AppConfigCubit: Failed to load config: $failure");
        // Keep previous state (or default) on failure — don't crash
        emit(state.copyWith(isLoading: false));
      },
      (config) {
        emit(state.copyWith(config: config, isLoading: false));
      },
    );
  }
}
