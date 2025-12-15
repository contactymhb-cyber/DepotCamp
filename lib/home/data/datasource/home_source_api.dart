import "dart:async";
import "dart:io";
import "package:depotcamp/app/data/models/notification_model.dart";
import "package:depotcamp/app/presentation/environment.dart";
import "package:dio/dio.dart";

abstract class HomeSourceApi {
  Future<String> markChatAsReadByClient(String clientUid);

  Future<void> sendMessage({
    required String message,
    required bool isSenderClient,
    required String clientUid,
    required String senderUid,
    String? type,
    String? attachmentUrl,
    String? attachmentFileName,
    int? attachmentFileSize,
    String? thumbnailUrl,
  });

  Future<String> setMode({
    required String uid,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
  });

  Future<String> updateReferrals({
    required String uid,
    required List<String> referrals,
  });

  Future<String> updateSellPrice({
    required String uid,
    required double newPrice,
  });

  Future<String> acceptImmediateSell(String uid);

  Future<List<NotificationModel>> getClientNotifications({required String uid});

  Future<String> markNotificationReadByClient({
    required String notificationId,
    required String clientUid,
  });

  Future<String> boostSellPrice(String uid);
}

class HomeSourceApiImpl implements HomeSourceApi {
  final Dio _dio;

  HomeSourceApiImpl({required Dio dio}) : _dio = dio;

  @override
  Future<String> markChatAsReadByClient(String clientUid) async {
    if (clientUid.trim().isEmpty) {
      throw Exception("Client UID est requis");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiMarkChatAsReadByClient,
        data: <String, String>{"uid": clientUid.trim()},
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          if (data["success"] == true && data["message"] != null) {
            return data["message"].toString();
          }
          final String message =
              data["message"]?.toString() ??
              "Chat marqué comme lu par le client";
          return message;
        }
        return "Chat marqué comme lu par le client";
      }

      if (response.statusCode == 400) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          throw Exception(data["error"]?.toString() ?? "Requête invalide");
        }
        throw Exception("Requête invalide");
      }

      if (response.statusCode == 405) {
        throw Exception("Méthode non autorisée");
      }

      if (response.statusCode == 500) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          throw Exception(
            data["error"]?.toString() ?? "Erreur interne du serveur",
          );
        }
        throw Exception("Erreur interne du serveur");
      }

      throw Exception("Erreur inattendue (Code: ${response.statusCode})");
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<void> sendMessage({
    required String message,
    required bool isSenderClient,
    required String clientUid,
    required String senderUid,
    String? type,
    String? attachmentUrl,
    String? attachmentFileName,
    int? attachmentFileSize,
    String? thumbnailUrl,
  }) async {
    // Validate based on type
    final String messageType = type ?? "text";
    
    if (messageType == "text" && message.trim().isEmpty) {
      throw Exception("Le message ne peut pas être vide");
    }
    if (clientUid.trim().isEmpty) {
      throw Exception("Client UID est requis");
    }
    if (senderUid.trim().isEmpty) {
      throw Exception("L'expéditeur est requis");
    }
    if (message.length > 5000) {
      throw Exception("Le message est trop long (max 5000 caractères)");
    }

    try {
      final Map<String, Object> requestData = <String, Object>{
        "message": message.trim(),
        "isSenderClient": isSenderClient,
        "clientUid": clientUid.trim(),
        "senderUid": senderUid.trim(),
      };

      // Add attachment fields if present
      if (type != null) {
        requestData["type"] = type;
      }
      if (attachmentUrl != null) {
        requestData["attachmentUrl"] = attachmentUrl;
      }
      if (attachmentFileName != null) {
        requestData["attachmentFileName"] = attachmentFileName;
      }
      if (attachmentFileSize != null) {
        requestData["attachmentFileSize"] = attachmentFileSize;
      }
      if (thumbnailUrl != null) {
        requestData["thumbnailUrl"] = thumbnailUrl;
      }

      final Response response = await _dio.post(
        Environment.flavor.apiSendMessage,
        data: requestData,
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }

      if (response.statusCode == 400) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String error =
              data["error"]?.toString() ??
              "Message, isSenderClient, clientUid, and sender are required";
          final String? details = data["details"]?.toString();
          if (details != null) {
            throw Exception("$error: $details");
          }
          throw Exception(error);
        }
        throw Exception("Données invalides");
      }

      if (response.statusCode == 405) {
        throw Exception("Méthode non autorisée");
      }

      if (response.statusCode == 500) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          throw Exception(
            data["error"]?.toString() ?? "Erreur lors de l'envoi du message",
          );
        }
        throw Exception("Erreur serveur");
      }

      throw Exception("Erreur inattendue (Code: ${response.statusCode})");
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<String> setMode({
    required String uid,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
  }) async {
    if (uid.trim().isEmpty) {
      throw Exception("UID est requis");
    }
    if (isModeHivernage == null &&
        isModeChargeComplete == null &&
        isModeTestEtancheite == null &&
        lockNonScheduledVisitors == null) {
      throw Exception("Au moins un mode doit être activé");
    }

    final Map<String, dynamic> data = <String, dynamic>{"uid": uid.trim()};

    if (isModeHivernage != null) {
      data["isModeHivernage"] = isModeHivernage;
    }
    if (isModeChargeComplete != null) {
      data["isModeChargeComplete"] = isModeChargeComplete;
    }
    if (isModeTestEtancheite != null) {
      data["isModeTestEtancheite"] = isModeTestEtancheite;
    }
    if (lockNonScheduledVisitors != null) {
      data["lockNonScheduledVisitors"] = lockNonScheduledVisitors;
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiSetMode,
        data: data,
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["success"]?.toString() ?? "Mode mis à jour avec succès";
          return message;
        }
        return "Mode mis à jour avec succès";
      }

      _handleErrorResponse(response);
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<String> updateReferrals({
    required String uid,
    required List<String> referrals,
  }) async {
    if (uid.trim().isEmpty) {
      throw Exception("UID est requis");
    }

    if (referrals.length > 3) {
      throw Exception("Maximum 3 parrainages autorisés");
    }

    final RegExp plateRegex = RegExp(r"^[A-Z0-9\-]+$", caseSensitive: false);
    for (int i = 0; i < referrals.length; i++) {
      if (referrals[i].trim().isNotEmpty &&
          !plateRegex.hasMatch(referrals[i].trim())) {
        throw Exception(
          "Format de plaque invalide pour le parrainage ${i + 1}",
        );
      }
    }

    final List<String> cleanedReferrals = referrals
        .map((String r) => r.trim().toUpperCase())
        .where((String r) => r.isNotEmpty)
        .toList();

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiUpdateReferrals,
        data: <String, Object>{"uid": uid.trim(), "referrals": cleanedReferrals},
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["message"]?.toString() ??
              "Parrainages mis à jour avec succès";
          return message;
        }
        return "Parrainages mis à jour avec succès";
      }

      _handleErrorResponse(response);
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<String> updateSellPrice({
    required String uid,
    required double newPrice,
  }) async {
    if (uid.trim().isEmpty) {
      throw Exception("UID est requis");
    }

    if (newPrice < 0) {
      throw Exception("Le prix doit être un nombre positif");
    }

    if (newPrice > 999999999) {
      throw Exception("Le prix est trop élevé");
    }

    if ((newPrice * 100) % 1 != 0) {
      throw Exception("Maximum 2 décimales autorisées");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiUpdateSellPrice,
        data: <String, Object>{"uid": uid.trim(), "newPrice": newPrice},
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["success"]?.toString() ??
              "Prix de vente mis à jour avec succès";
          return message;
        }
        return "Prix de vente mis à jour avec succès";
      }

      _handleErrorResponse(response);
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<String> acceptImmediateSell(String uid) async {
    if (uid.trim().isEmpty) {
      throw Exception("UID est requis");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiAcceptImmediateSell,
        data: <String, String>{"uid": uid.trim()},
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["success"]?.toString() ??
              "Statut du véhicule mis à jour avec succès";
          return message;
        }
        return "Statut du véhicule mis à jour avec succès";
      }

      _handleErrorResponse(response);
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<List<NotificationModel>> getClientNotifications({
    required String uid,
  }) async {
    if (uid.trim().isEmpty) {
      throw Exception("UID est requis");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiGetClientNotifications,
        data: <String, String>{"uid": uid.trim()},
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final List? notificationsData = data["data"] as List<dynamic>?;
          if (notificationsData != null) {
            final List<NotificationModel> notifications = notificationsData
                .map(
                  (item) =>
                      NotificationModel.fromJson(item as Map<String, dynamic>),
                )
                .toList();
            return notifications;
          }
          return <NotificationModel>[];
        }
        throw Exception("Format de réponse invalide");
      }

      _handleErrorResponse(response);
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  @override
  Future<String> markNotificationReadByClient({
    required String notificationId,
    required String clientUid,
  }) async {
    if (notificationId.trim().isEmpty || clientUid.trim().isEmpty) {
      throw Exception("notificationId et clientUid sont requis");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiMarkNotificationReadByClient,
        data: <String, String>{
          "notificationId": notificationId.trim(),
          "clientUid": clientUid.trim(),
        },
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["success"]?.toString() ??
              "Notification marquée comme lue";
          return message;
        }
        return "Notification marquée comme lue";
      }

      _handleErrorResponse(response);
    } on DioException catch (e) {
      _handleDioException(e);
    } on SocketException {
      throw Exception("Aucune connexion internet");
    } on TimeoutException {
      throw Exception("La requête a expiré");
    } on FormatException {
      throw Exception("Format de réponse invalide");
    } catch (e) {
      throw Exception("Erreur inattendue: $e");
    }
  }

  Never _handleErrorResponse(Response response) {
    if (response.statusCode == 400) {
      final dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        final String error = data["error"]?.toString() ?? "Requête invalide";
        final String? details = data["details"]?.toString();
        if (details != null) {
          throw Exception("$error: $details");
        }
        throw Exception(error);
      }
      throw Exception("Données invalides");
    }

    if (response.statusCode == 404) {
      final dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        throw Exception(data["error"]?.toString() ?? "Client non trouvé");
      }
      throw Exception("Client non trouvé");
    }

    if (response.statusCode == 405) {
      throw Exception("Méthode non autorisée");
    }

    if (response.statusCode == 500) {
      final dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        throw Exception(data["error"]?.toString() ?? "Erreur serveur");
      }
      throw Exception("Erreur serveur");
    }

    throw Exception("Erreur inattendue (Code: ${response.statusCode})");
  }

  Never _handleDioException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      throw Exception("Connexion expirée. Vérifiez votre connexion");
    }
    if (e.type == DioExceptionType.sendTimeout) {
      throw Exception("Envoi expiré. Connexion trop lente");
    }
    if (e.type == DioExceptionType.receiveTimeout) {
      throw Exception("Réception expirée. Le serveur met trop de temps");
    }
    if (e.type == DioExceptionType.connectionError) {
      if (e.error is SocketException) {
        throw Exception("Aucune connexion internet");
      }
      throw Exception("Erreur de connexion au serveur");
    }
    if (e.type == DioExceptionType.cancel) {
      throw Exception("Requête annulée");
    }
    if (e.type == DioExceptionType.badCertificate) {
      throw Exception("Certificat de sécurité invalide");
    }
    if (e.type == DioExceptionType.unknown) {
      if (e.error is SocketException) {
        throw Exception("Aucune connexion internet disponible");
      }
      throw Exception('Erreur inconnue: ${e.message ?? "Erreur"}');
    }
    throw Exception('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
  }

  @override
  Future<String> boostSellPrice(String uid) async {
    if (uid.trim().isEmpty) {
      throw Exception("Client UID est requis");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiBoostSell,
        data: <String, String>{"uid": uid.trim()},
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          return data["success"]?.toString() ?? "Prix boosté avec succès";
        }
        return "Prix boosté avec succès";
      }

      if (response.statusCode == 400) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          throw Exception(data["error"]?.toString() ?? "Requête invalide");
        }
        throw Exception("Requête invalide");
      }

      if (response.statusCode == 404) {
        throw Exception("Client introuvable");
      }

      if (response.statusCode == 500) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          throw Exception(
            data["error"]?.toString() ?? "Erreur interne du serveur",
          );
        }
        throw Exception("Erreur interne du serveur");
      }

      throw Exception(
        "Erreur inattendue: ${response.statusCode}",
      );
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      throw Exception("Erreur lors du boost: ${e.toString()}");
    }
  }
}
