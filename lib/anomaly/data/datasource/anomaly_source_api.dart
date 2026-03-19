import "package:depotcamp/anomaly/data/models/anomaly_model.dart";
import "package:depotcamp/app/presentation/environment.dart";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";

abstract class AnomalySourceApi {
  Future<List<AnomalyModel>> getClientAnomalies(String clientUid);
}

class AnomalySourceApiImpl implements AnomalySourceApi {
  final Dio _dio;

  AnomalySourceApiImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<AnomalyModel>> getClientAnomalies(String clientUid) async {
    try {
      final Response<dynamic> response = await _dio.get(
        Environment.flavor.apiGetClientAnomalies,
        queryParameters: <String, dynamic>{"clientUid": clientUid},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data as Map<String, dynamic>;
        final List<dynamic> anomaliesData = data["data"] as List<dynamic>;

        return anomaliesData
            .map(
              (dynamic json) =>
                  AnomalyModel.fromJson(json as Map<String, dynamic>),
            )
            .toList();
      } else {
        debugPrint("Error fetching anomalies: ${response.statusCode}");
        return <AnomalyModel>[];
      }
    } catch (e) {
      debugPrint("Error in getClientAnomalies: $e");
      return <AnomalyModel>[];
    }
  }
}
