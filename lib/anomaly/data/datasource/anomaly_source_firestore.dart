import "package:depotcamp/app/presentation/environment.dart";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";

abstract class AnomalySourceFirestore {
  Future<void> markAsRead(String anomalyId, String clientUid);
}

class AnomalySourceFirestoreImpl implements AnomalySourceFirestore {
  final Dio _dio;

  AnomalySourceFirestoreImpl({required Dio dio}) : _dio = dio;

  @override
  Future<void> markAsRead(String anomalyId, String clientUid) async {
    try {
      await _dio.post(
        Environment.flavor.apiMarkAnomalyAsRead,
        data: <String, dynamic>{
          "anomalyId": anomalyId,
          "clientUid": clientUid,
        },
      );

      debugPrint("✅ Marked anomaly $anomalyId as read via API");
    } catch (e) {
      debugPrint("Error marking anomaly as read: $e");
      rethrow;
    }
  }
}
