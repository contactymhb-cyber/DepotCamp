import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:depotcamp/anomaly/domain/usecases/mark_anomaly_as_read.dart";
import "package:depotcamp/anomaly/domain/usecases/watch_anomalies.dart";
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_state.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";

class AnomalyCubit extends Cubit<AnomalyState> {
  final UseCaseGetAnomalies _getAnomalies;
  final UseCaseMarkAnomalyAsRead _markAsRead;

  AnomalyCubit({
    required UseCaseGetAnomalies getAnomalies,
    required UseCaseMarkAnomalyAsRead markAsRead,
  })  : _getAnomalies = getAnomalies,
        _markAsRead = markAsRead,
        super(const AnomalyState.initial());

  /// Load anomalies for a client
  Future<void> loadAnomalies(String clientUid) async {
    try {
      emit(const AnomalyState.loading());

      final List<Anomaly> anomalies = await _getAnomalies(clientUid);

      // Calculate unread count
      final int unreadCount =
          anomalies.where((Anomaly a) => !a.readByClient).length;

      emit(AnomalyState.loaded(
        anomalies: anomalies,
        unreadCount: unreadCount,
      ));
    } catch (error) {
      debugPrint("Error loading anomalies: $error");
      emit(AnomalyState.error(error.toString()));
    }
  }

  /// Refresh anomalies (same as load, but can be called anytime)
  Future<void> refresh(String clientUid) async {
    await loadAnomalies(clientUid);
  }

  /// Mark an anomaly as read
  Future<void> markAsRead(String anomalyId, String clientUid) async {
    try {
      await _markAsRead(anomalyId, clientUid);

      // Reload anomalies to update the list
      await loadAnomalies(clientUid);
    } catch (e) {
      debugPrint("Error marking anomaly as read: $e");
    }
  }
}
