import "package:depotcamp/app/presentation/environment.dart";
import "package:depotcamp/offers/data/models/offer_model.dart";
import "package:depotcamp/offers/domain/entities/offer.dart";
import "package:dio/dio.dart";

abstract class OfferSourceApi {
  Future<Offer?> getActiveOffer({required String clientUid});
  Future<String> acceptOffer({
    required String clientUid,
    required String offerId,
  });
  Future<String> rejectOffer({
    required String clientUid,
    required String offerId,
  });
}

class OfferSourceApiImpl implements OfferSourceApi {
  final Dio _dio;

  OfferSourceApiImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Offer?> getActiveOffer({required String clientUid}) async {
    if (clientUid.trim().isEmpty) {
      throw Exception("Client UID est requis");
    }

    try {
      final Response response = await _dio.get(
        "${Environment.flavor.apiGetActiveOffer}?clientUid=${clientUid.trim()}",
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final dynamic offerData = data["offer"];
          if (offerData == null) {
            return null; // No active offer
          }
          if (offerData is Map<String, dynamic>) {
            return OfferModel.fromJson(offerData);
          }
        }
        return null;
      } else {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data["error"] != null) {
          throw Exception(data["error"].toString());
        }
        throw Exception("Erreur lors de la récupération de l'offre active");
      }
    } on DioException catch (e) {
      if (e.response != null && e.response!.data is Map<String, dynamic>) {
        final String? errorMsg = e.response!.data["error"]?.toString();
        throw Exception(errorMsg ?? "Erreur réseau");
      }
      throw Exception("Erreur de connexion: ${e.message}");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<String> acceptOffer({
    required String clientUid,
    required String offerId,
  }) async {
    if (clientUid.trim().isEmpty || offerId.trim().isEmpty) {
      throw Exception("Client UID et Offer ID sont requis");
    }

    final Map<String, dynamic> data = <String, dynamic>{
      "clientUid": clientUid.trim(),
      "offerId": offerId.trim(),
    };

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiAcceptOffer,
        data: data,
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          final String message =
              responseData["success"]?.toString() ?? "Offre acceptée avec succès";
          return message;
        }
        return "Offre acceptée avec succès";
      } else {
        final dynamic responseData = response.data;
        if (responseData is Map<String, dynamic> &&
            responseData["error"] != null) {
          throw Exception(responseData["error"].toString());
        }
        throw Exception("Erreur lors de l'acceptation de l'offre");
      }
    } on DioException catch (e) {
      if (e.response != null && e.response!.data is Map<String, dynamic>) {
        final String? errorMsg = e.response!.data["error"]?.toString();
        throw Exception(errorMsg ?? "Erreur réseau");
      }
      throw Exception("Erreur de connexion: ${e.message}");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<String> rejectOffer({
    required String clientUid,
    required String offerId,
  }) async {
    if (clientUid.trim().isEmpty || offerId.trim().isEmpty) {
      throw Exception("Client UID et Offer ID sont requis");
    }

    final Map<String, dynamic> data = <String, dynamic>{
      "clientUid": clientUid.trim(),
      "offerId": offerId.trim(),
    };

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiRejectOffer,
        data: data,
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          final String message =
              responseData["success"]?.toString() ?? "Offre rejetée avec succès";
          return message;
        }
        return "Offre rejetée avec succès";
      } else {
        final dynamic responseData = response.data;
        if (responseData is Map<String, dynamic> &&
            responseData["error"] != null) {
          throw Exception(responseData["error"].toString());
        }
        throw Exception("Erreur lors du rejet de l'offre");
      }
    } on DioException catch (e) {
      if (e.response != null && e.response!.data is Map<String, dynamic>) {
        final String? errorMsg = e.response!.data["error"]?.toString();
        throw Exception(errorMsg ?? "Erreur réseau");
      }
      throw Exception("Erreur de connexion: ${e.message}");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }
}
