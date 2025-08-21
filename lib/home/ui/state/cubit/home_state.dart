part of 'home_cubit.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState.initial() = _Initial;
  const factory HomeState.loading() = _Loading;
  const factory HomeState.loaded({double? offerPrice, double? sellPrice}) =
      _Loaded;
  const factory HomeState.error(String message) = _Error;
}
