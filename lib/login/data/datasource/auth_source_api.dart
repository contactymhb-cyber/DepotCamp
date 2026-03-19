import "dart:async";
import "dart:io";
import "package:depotcamp/app/presentation/environment.dart";
import "package:dio/dio.dart";

abstract class AuthSourceApi {
  Future<String> resetPassword(String email);
  Future<String> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  });
}

class AuthSourceApiImpl implements AuthSourceApi {
  final Dio _dio;

  AuthSourceApiImpl({required Dio dio}) : _dio = dio;

  @override
  Future<String> resetPassword(String email) async {
    // Input validation
    if (email.trim().isEmpty) {
      throw Exception("Email est requis");
    }

    // Email format validation
    final RegExp emailRegex = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$");
    if (!emailRegex.hasMatch(email.trim())) {
      throw Exception("Format d'email invalide");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiResetPassword,
        data: <String, String>{"email": email.trim().toLowerCase()},
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["message"]?.toString() ??
              "Email de réinitialisation envoyé avec succès";
          return message;
        }
        return "Email de réinitialisation envoyé avec succès";
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String error = data["error"]?.toString() ?? "Email invalide";
          final String? details = data["details"]?.toString();
          if (details != null) {
            throw Exception(details);
          }
          throw Exception(error);
        }
        throw Exception("Email invalide");
      }

      if (response.statusCode == 403) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String error = data["error"]?.toString() ?? "Compte désactivé";
          final String? details = data["details"]?.toString();
          if (details != null) {
            throw Exception("$error: $details");
          }
          throw Exception(error);
        }
        throw Exception("Compte désactivé");
      }

      if (response.statusCode == 404) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          throw Exception(
            data["error"]?.toString() ?? "Utilisateur introuvable",
          );
        }
        throw Exception("Aucun utilisateur trouvé avec cet email");
      }

      if (response.statusCode == 405) {
        throw Exception("Méthode non autorisée");
      }

      if (response.statusCode == 500) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          throw Exception(
            data["error"]?.toString() ?? "Erreur lors de la réinitialisation",
          );
        }
        throw Exception("Erreur serveur");
      }

      throw Exception("Erreur inattendue (Code: ${response.statusCode})");
    } on DioException catch (e) {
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
  Future<String> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  }) async {
    // Input validation
    if (uid.trim().isEmpty) {
      throw Exception("UID est requis");
    }
    if (token.trim().isEmpty) {
      throw Exception("Token FCM est requis");
    }
    if (email.trim().isEmpty) {
      throw Exception("Email est requis");
    }

    // Email format validation
    final RegExp emailRegex = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$");
    if (!emailRegex.hasMatch(email.trim())) {
      throw Exception("Format d'email invalide");
    }

    try {
      final Response response = await _dio.post(
        Environment.flavor.apiSaveFCMToken,
        data: <String, String>{
          "uid": uid.trim(),
          "token": token.trim(),
          "email": email.trim().toLowerCase(),
        },
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["success"]?.toString() ?? "Token FCM enregistré avec succès";
          return message;
        }
        return "Token FCM enregistré avec succès";
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          final String error =
              data["error"]?.toString() ?? "UID, email et token sont requis";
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
            data["error"]?.toString() ??
                "Erreur lors de l'enregistrement du token FCM",
          );
        }
        throw Exception("Erreur serveur");
      }

      throw Exception("Erreur inattendue (Code: ${response.statusCode})");
    } on DioException catch (e) {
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
}
