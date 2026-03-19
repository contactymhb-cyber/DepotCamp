import "package:depotcamp/anomaly/domain/repository/anomaly_repository.dart";

class UseCaseMarkAnomalyAsRead {
  final AnomalyRepository _repository;

  UseCaseMarkAnomalyAsRead({required AnomalyRepository repository})
      : _repository = repository;

  Future<void> call(String anomalyId, String clientUid) =>
      _repository.markAsRead(anomalyId, clientUid);
}
