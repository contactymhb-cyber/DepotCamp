// lib/repositories/auth_repository.dart

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/admin_user.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final Dio _dio;

  AuthRepository({required FirebaseAuth firebaseAuth, required Dio dio})
    : _firebaseAuth = firebaseAuth,
      _dio = dio;

  /// Stream of [AdminUser] which will emit the current user when
  /// the authentication state changes.
  Stream<AdminUser?> get user {
    return _firebaseAuth.authStateChanges().map((firebaseUser) {
      return firebaseUser != null
          ? AdminUser.fromFirebaseUser(firebaseUser)
          : null;
    });
  }

  /// Returns the current user
  AdminUser? get currentUser {
    final firebaseUser = _firebaseAuth.currentUser;
    return firebaseUser != null
        ? AdminUser.fromFirebaseUser(firebaseUser)
        : null;
  }

  /// Signs in with the provided [email] and [password].
  ///
  /// Throws:
  /// - [UserNotFoundException] when email doesn't exist
  /// - [WrongPasswordException] when password is incorrect
  /// - [InvalidEmailException] when email format is invalid
  /// - [GenericAuthException] for other errors
  Future<Either<String, AdminUser>> signInWithEmailAndPassword({
    required Environment environment,
    required String email,
    required String password,
  }) async {
    final Either<String, bool> adminVerificationResult = await verifyAdmin(
      environment: environment,
      email: email,
    );
    return adminVerificationResult.fold((String failure) async => left(failure), (
      bool isAdmin,
    ) async {
      if (!isAdmin) {
        return left(
          "L'accès à cette fonctionnalité est réservé aux comptes administrateur.",
        );
      } else {
        try {
          final credential = await _firebaseAuth.signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

          if (credential.user == null) {
            return left('User not found after sign in');
          }
          final AdminUser adminUser = AdminUser.fromFirebaseUser(
            credential.user!,
          );
          return right(adminUser);
        } on FirebaseAuthException catch (e) {
          developer.log(e.toString(), stackTrace: e.stackTrace);
          return switch (e.code) {
            'user-not-found' => left('Aucun compte trouvé avec cet email'),
            'wrong-password' => left('Mot de passe incorrect'),
            'invalid-email' => left('Format d\'email invalide'),
            'user-disabled' => left("Ce compte utilisateur a été désactivé"),
            'too-many-requests' => left(
              'Trop de tentatives. Veuillez réessayer plus tard',
            ),
            'invalid-credential' => left('Email ou mot de passe incorrect'),
            _ => left('Une erreur est survenue. Veuillez réessayer'),
          };
        } catch (e) {
          developer.log(e.toString());
          return left('Une erreur est survenue. Veuillez réessayer');
        }
      }
    });
  }

  /// Signs out the current user
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw GenericAuthException('Failed to sign out');
    }
  }

  Future<Either<String, bool>> verifyAdmin({
    required Environment environment,
    required String email,
  }) async {
    // Input validation
    if (email.trim().isEmpty) {
      return const Left('Email est requis');
    }

    try {
      final response = await _dio.post(
        environment.apiVerifyAdmin,
        data: {'email': email.trim()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success (admin verified)
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final isAdmin = data['isAdmin'] as bool? ?? false;
          if (isAdmin) {
            return const Right(true);
          }
          return Left(data['message'].toString());
        }
        return const Left('Format de réponse invalide');
      }

      // Handle 403 (not admin)
      if (response.statusCode == 403) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Accès refusé';
          final message = data['message']?.toString();
          if (message != null) {
            return Left(message);
          }
          return Left(error);
        }
        return const Left(
          "Accès refusé - Utilisateur n'est pas administrateur",
        );
      }

      // Handle 400 (bad request)
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'UID requis';
          return Left(error);
        }
        return const Left('UID requis');
      }

      // Handle 405 (method not allowed)
      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      // Handle 500 (server error)
      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Erreur de vérification';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Erreur de vérification du statut administrateur');
      }

      // Handle unexpected status codes
      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      // Network and Dio specific errors
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left(
          'Connexion expirée. Vérifiez votre connexion internet',
        );
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'Réception expirée. Le serveur met trop de temps à répondre',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left(
            'Aucune connexion internet. Vérifiez votre connexion',
          );
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Vérification annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.badResponse) {
        return Left('Réponse invalide du serveur: ${e.response?.statusCode}');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left(
          'Erreur inconnue: ${e.message ?? "Erreur de vérification"}',
        );
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet. Vérifiez votre connexion');
    } on TimeoutException {
      return const Left('La vérification a expiré. Réessayez plus tard');
    } on FormatException {
      return const Left('Format de réponse invalide du serveur');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> resetPassword(
    Environment environment,
    String email,
  ) async {
    // Input validation
    if (email.trim().isEmpty) {
      return const Left('Email est requis');
    }

    try {
      final response = await _dio.post(
        environment.apiResetPassword,
        data: {'email': email.trim()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['message']?.toString() ??
              'Email de réinitialisation envoyé avec succès';
          return Right(message);
        }
        return const Right('Email de réinitialisation envoyé avec succès');
      }

      // Handle specific error status codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Email invalide';
          return Left(error);
        }
        return const Left('Email invalide');
      }

      if (response.statusCode == 403) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Compte désactivé';
          return Left(error);
        }
        return const Left('Compte désactivé');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Utilisateur introuvable';
          return Left(error);
        }
        return const Left('Utilisateur introuvable');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error =
              data['error']?.toString() ?? 'Erreur lors de la réinitialisation';
          return Left(error);
        }
        return const Left('Erreur lors de la réinitialisation');
      }

      // Handle unexpected status codes
      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      // Network and Dio specific errors
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left(
          'Connexion expirée. Vérifiez votre connexion internet',
        );
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'Réception expirée. Le serveur met trop de temps à répondre',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Réinitialisation annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.badResponse) {
        return Left('Réponse invalide du serveur: ${e.response?.statusCode}');
      }
      if (e.type == DioExceptionType.unknown) {
        return Left(
          'Erreur inconnue: ${e.message ?? "Erreur de réinitialisation"}',
        );
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> changePassword({
    required Environment environment,
    required String oldPassword,
    required String newPassword,
  }) async {
    // Input validation
    if (newPassword.trim().isEmpty) {
      return const Left('Mot de passe est requis');
    }

    if (oldPassword.trim().isEmpty) {
      return const Left('Mot de passe est requis');
    }

    try {
      // Get current user UID from Firebase Auth
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return const Left('Utilisateur non connecté');
      }

      final uid = user.uid;

      // Get user token for authentication
      final token = await user.getIdToken();

      final response = await _dio.post(
        environment.apiChangePassword,
        data: {
          'uid': uid,
          'oldPassword': oldPassword.trim(),
          'newPassword': newPassword.trim(),
        },
      );

      // Handle success
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['message']?.toString() ?? 'Mot de passe modifié avec succès';
          return Right(message);
        }
        return const Right('Mot de passe modifié avec succès');
      }

      // Handle specific error status codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Champs requis manquants';
          return Left(error);
        }
        return const Left('Champs requis manquants');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Utilisateur introuvable';
          return Left(error);
        }
        return const Left('Utilisateur introuvable');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error =
              data['error']?.toString() ??
              'Erreur lors du changement de mot de passe';
          return Left(error);
        }
        return const Left('Erreur lors du changement de mot de passe');
      }

      // Handle unexpected status codes
      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      // Network and Dio specific errors
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left(
          'Connexion expirée. Vérifiez votre connexion internet',
        );
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'Réception expirée. Le serveur met trop de temps à répondre',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Changement de mot de passe annulé');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.badResponse) {
        return Left('Réponse invalide du serveur: ${e.response?.statusCode}');
      }
      if (e.type == DioExceptionType.unknown) {
        return Left(
          'Erreur inconnue: ${e.message ?? "Erreur de changement de mot de passe"}',
        );
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }
}

// Custom Exceptions
class AuthException implements Exception {
  final String message;

  AuthException(this.message);
}

class UserNotFoundException extends AuthException {
  UserNotFoundException() : super('Aucun compte trouvé avec cet email');
}

class WrongPasswordException extends AuthException {
  WrongPasswordException() : super('Mot de passe incorrect');
}

class InvalidEmailException extends AuthException {
  InvalidEmailException() : super('Format d\'email invalide');
}

class UserDisabledException extends AuthException {
  UserDisabledException() : super('Ce compte a été désactivé');
}

class TooManyRequestsException extends AuthException {
  TooManyRequestsException()
    : super('Trop de tentatives. Veuillez réessayer plus tard');
}

class InvalidCredentialsException extends AuthException {
  InvalidCredentialsException() : super('Email ou mot de passe incorrect');
}

class GenericAuthException extends AuthException {
  GenericAuthException(String message) : super(message);
}
