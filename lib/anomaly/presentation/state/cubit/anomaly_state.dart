import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "anomaly_state.freezed.dart";

@freezed
class AnomalyState with _$AnomalyState {
  const factory AnomalyState.initial() = _Initial;
  const factory AnomalyState.loading() = _Loading;
  const factory AnomalyState.loaded({
    required List<Anomaly> anomalies,
    required int unreadCount,
  }) = _Loaded;
  const factory AnomalyState.error(String message) = _Error;
}
