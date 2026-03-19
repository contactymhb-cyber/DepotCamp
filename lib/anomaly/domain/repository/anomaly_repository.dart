import "package:depotcamp/anomaly/domain/entities/anomaly.dart";

/// Repository interface for anomaly operations
abstract class AnomalyRepository {
  /// Get anomalies for a specific client
  Future<List<Anomaly>> getAnomalies(String clientUid);

  /// Mark an anomaly as read by the client
  Future<void> markAsRead(String anomalyId, String clientUid);
}
