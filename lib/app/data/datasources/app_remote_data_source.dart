import "package:dartz/dartz.dart";
import "package:depotcamp/app/presentation/environment.dart";
import "package:dio/dio.dart";

/// Contract for app-level remote calls.
abstract class AppRemoteDataSource {
  Future<Either<String, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  });
}

/// Handles remote calls for app-level features.
class AppRemoteDataSourceImpl implements AppRemoteDataSource {
  AppRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<Either<String, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  }) async {
    if (uid.trim().isEmpty) {
      return const Left<String, String>("UID est requis");
    }
    if (token.trim().isEmpty) {
      return const Left<String, String>("Token FCM est requis");
    }
    if (email.trim().isEmpty) {
      return const Left<String, String>("Email est requis");
    }

    final RegExp emailRegex = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$");
    if (!emailRegex.hasMatch(email.trim())) {
      return const Left<String, String>("Format d'email invalide");
    }

    try {
      final Response<dynamic> response = await _dio.post(
        Environment.flavor.apiSaveFCMToken,
        data: <String, dynamic>{
          "uid": uid.trim(),
          "token": token.trim(),
          "email": email.trim().toLowerCase(),
        },
        options: Options(
          validateStatus: (int? status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Object? data = response.data;
        if (data is Map<String, dynamic>) {
          final String message =
              data["success"]?.toString() ?? "Token FCM enregistré avec succès";
          return Right<String, String>(message);
        }
        return const Right<String, String>("Token FCM enregistré avec succès");
      }

      if (response.statusCode == 400) {
        final Object? data = response.data;
        if (data is Map<String, dynamic>) {
          final String error =
              data["error"]?.toString() ?? "UID, email et token sont requis";
          final String? details = data["details"]?.toString();
          if (details != null) return Left<String, String>("$error: $details");
          return Left<String, String>(error);
        }
        return const Left<String, String>("Données invalides");
      }

      if (response.statusCode == 405) {
        return const Left<String, String>("Méthode non autorisée");
      }

      if (response.statusCode == 500) {
        final Object? data = response.data;
        if (data is Map<String, dynamic>) {
          return Left<String, String>(
            data["error"]?.toString() ??
                "Erreur lors de l'enregistrement du token FCM",
          );
        }
        return const Left<String, String>("Erreur serveur");
      }

      return Left<String, String>(
        "Erreur inattendue (Code: ${response.statusCode})",
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left<String, String>(
          "Connexion expirée. Vérifiez votre connexion",
        );
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left<String, String>("Envoi expiré. Connexion trop lente");
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left<String, String>(
          "Réception expirée. Le serveur met trop de temps",
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left<String, String>("Erreur de connexion au serveur");
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left<String, String>("Requête annulée");
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left<String, String>("Certificat de sécurité invalide");
      }
      if (e.type == DioExceptionType.unknown) {
        return Left<String, String>(
          "Erreur inconnue: ${e.message ?? "Erreur"}",
        );
      }
      return Left<String, String>(
        "Erreur réseau: ${e.message ?? "Erreur inconnue"}",
      );
    } catch (error) {
      return Left<String, String>("Erreur inattendue: $error");
    }
  }
}
