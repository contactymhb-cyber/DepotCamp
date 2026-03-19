import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:depotcamp/anomaly/domain/repository/anomaly_repository.dart";

class UseCaseGetAnomalies {
  final AnomalyRepository _repository;

  UseCaseGetAnomalies({required AnomalyRepository repository})
      : _repository = repository;

  Future<List<Anomaly>> call(String clientUid) =>
      _repository.getAnomalies(clientUid);
}
