import "package:depotcamp/app/domain/entities/app_config.dart";

/// State for the AppConfigCubit.
class AppConfigState {
  final AppConfig config;
  final bool isLoading;

  const AppConfigState({
    this.config = const AppConfig(),
    this.isLoading = false,
  });

  AppConfigState copyWith({AppConfig? config, bool? isLoading}) =>
      AppConfigState(
        config: config ?? this.config,
        isLoading: isLoading ?? this.isLoading,
      );
}
