import "package:depotcamp/anomaly/data/datasource/anomaly_source_api.dart";
import "package:depotcamp/anomaly/data/datasource/anomaly_source_firestore.dart";
import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:depotcamp/anomaly/domain/repository/anomaly_repository.dart";

class AnomalyRepositoryImpl implements AnomalyRepository {
  final AnomalySourceApi _apiSource;
  final AnomalySourceFirestore _firestoreSource;

  AnomalyRepositoryImpl({
    required AnomalySourceApi apiSource,
    required AnomalySourceFirestore firestoreSource,
  })  : _apiSource = apiSource,
        _firestoreSource = firestoreSource;

  @override
  Future<List<Anomaly>> getAnomalies(String clientUid) =>
      _apiSource.getClientAnomalies(clientUid);

  @override
  Future<void> markAsRead(String anomalyId, String clientUid) =>
      _firestoreSource.markAsRead(anomalyId, clientUid);
}
