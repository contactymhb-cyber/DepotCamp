import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:depotcamp/app/repository/client.dart';
import 'package:depotcamp/app/repository/notification.dart';
import 'package:depotcamp/app/ui/environment.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'chat_message.dart';
import 'chat_metadata.dart';

class Repository {
  final Dio dio;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseMessaging firebaseMessaging;

  Repository({
    required this.auth,
    required this.firestore,
    required this.firebaseMessaging,
    required this.dio,
  });

  /// -----------------------
  /// 🔐 AUTHENTICATION
  /// -----------------------

  Future<Either<String, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      final String? fcmToken = await firebaseMessaging.getToken();
      if (fcmToken != null) {
        await saveFCMToken(uid: user.uid, token: fcmToken, email: email);
      }
      return right(user);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          return left("Adresse email invalide.");
        case 'user-disabled':
          return left("Ce compte a été désactivé.");
        case 'user-not-found':
          return left("Aucun utilisateur trouvé avec cet email.");
        case 'wrong-password':
          return left("Mot de passe incorrect.");
        case 'too-many-requests':
          return left("Trop de tentatives, veuillez réessayer plus tard.");
        case 'user-token-expired':
          return left("Votre session a expiré, veuillez vous reconnecter.");
        case 'network-request-failed':
          return left("Problème de connexion réseau. Vérifiez votre internet.");
        case 'invalid-credential':
        case 'INVALID_LOGIN_CREDENTIALS':
          return left("Identifiants de connexion invalides.");
        case 'operation-not-allowed':
          return left("Connexion par email/mot de passe désactivée.");
        default:
          return left("Erreur inconnue : ${e.message}");
      }
    }
  }

  Future<void> logout() async => auth.signOut();

  User? getCurrentUser() => auth.currentUser;

  Stream<Client?> watchClient(String uid) {
    return firestore.collection('clients').doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists) return Client.fromJson(snapshot.data()!);
      return null;
    });
  }

  Stream<List<ChatMessage>> watchMessages(String clientUid) {
    try {
      return firestore
          .collection('chat')
          .doc(clientUid)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => ChatMessage.fromFirestore(doc))
                .toList();
          })
          .handleError((error) {
            debugPrint('Error fetching messages: $error');
            return <ChatMessage>[];
          });
    } catch (e) {
      debugPrint('Error setting up messages stream: $e');
      return Stream.value([]);
    }
  }

  Stream<ChatMetadata?> getChatMetadata(String clientUid) {
    try {
      return firestore
          .collection('chat')
          .doc(clientUid)
          .snapshots()
          .map((snapshot) {
            if (!snapshot.exists) return null;
            return ChatMetadata.fromMap(snapshot.data()!);
          })
          .handleError((error) {
            debugPrint('Error fetching metadata: $error');
            return null;
          });
    } catch (e) {
      debugPrint('Error setting up metadata stream: $e');
      return Stream.value(null);
    }
  }

  Future<Either<String, String>> resetPassword(String email) async {
    // Input validation
    if (email.trim().isEmpty) {
      return const Left('Email est requis');
    }

    // Email format validation
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(email.trim())) {
      return const Left('Format d\'email invalide');
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiResetPassword,
        data: {'email': email.trim().toLowerCase()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['message']?.toString() ??
              'Email de réinitialisation envoyé avec succès';
          return Right(message);
        }
        return const Right('Email de réinitialisation envoyé avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Email invalide';
          final details = data['details']?.toString();
          if (details != null) {
            return Left(details);
          }
          return Left(error);
        }
        return const Left('Email invalide');
      }

      if (response.statusCode == 403) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Compte désactivé';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Compte désactivé');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Utilisateur introuvable');
        }
        return const Left('Aucun utilisateur trouvé avec cet email');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ?? 'Erreur lors de la réinitialisation',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> markChatAsReadByClient(
    String clientUid,
  ) async {
    // Validation simple
    if (clientUid.trim().isEmpty) {
      return const Left('Client UID est requis');
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiMarkChatAsReadByClient,
        data: {'uid': clientUid.trim()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Succès
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true && data['message'] != null) {
            return Right(data['message'].toString());
          }
          final message =
              data['message']?.toString() ??
              'Chat marqué comme lu par le client';
          return Right(message);
        }
        return const Right('Chat marqué comme lu par le client');
      }

      // Erreurs côté client
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Requête invalide');
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      // Erreur serveur
      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Erreur interne du serveur');
        }
        return const Left('Erreur interne du serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, void>> sendMessage({
    required String message,
    required bool isSenderClient,
    required String clientUid,
    required String senderUid,
  }) async {
    // Input validation
    if (message.trim().isEmpty) {
      return const Left('Le message ne peut pas être vide');
    }
    if (clientUid.trim().isEmpty) {
      return const Left('Client UID est requis');
    }
    if (senderUid.trim().isEmpty) {
      return const Left('L\'expéditeur est requis');
    }
    if (message.length > 5000) {
      return const Left('Le message est trop long (max 5000 caractères)');
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiSendMessage,
        data: {
          'message': message.trim(),
          'isSenderClient': isSenderClient,
          'clientUid': clientUid.trim(),
          'senderUid': senderUid.trim(),
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        return const Right(null);
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error =
              data['error']?.toString() ??
              'Message, isSenderClient, clientUid, and sender are required';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ?? 'Erreur lors de l\'envoi du message',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  }) async {
    // Input validation
    if (uid.trim().isEmpty) {
      return const Left('UID est requis');
    }
    if (token.trim().isEmpty) {
      return const Left('Token FCM est requis');
    }
    if (email.trim().isEmpty) {
      return const Left('Email est requis');
    }

    // Email format validation
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(email.trim())) {
      return const Left('Format d\'email invalide');
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiSaveFCMToken,
        data: {
          'uid': uid.trim(),
          'token': token.trim(),
          'email': email.trim().toLowerCase(),
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['success']?.toString() ?? 'Token FCM enregistré avec succès';
          return Right(message);
        }
        return const Right('Token FCM enregistré avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error =
              data['error']?.toString() ?? 'UID, email et token sont requis';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de l\'enregistrement du token FCM',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> setMode({
    required String uid,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
  }) async {
    // Input validation
    if (uid.trim().isEmpty) {
      return const Left('UID est requis');
    }
    if (isModeHivernage == null &&
        isModeChargeComplete == null &&
        isModeTestEtancheite == null) {
      return const Left("Au moins un mode doit être activé");
    }

    final Map<String, dynamic> data = {'uid': uid.trim()};

    if (isModeHivernage != null) {
      data['isModeHivernage'] = isModeHivernage;
    }
    if (isModeChargeComplete != null) {
      data['isModeChargeComplete'] = isModeChargeComplete;
    }
    if (isModeTestEtancheite != null) {
      data['isModeTestEtancheite'] = isModeTestEtancheite;
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiSetMode,
        data: data,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['success']?.toString() ?? 'Mode mis à jour avec succès';
          return Right(message);
        }
        return const Right('Mode mis à jour avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'UID et mode sont requis';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Client non trouvé');
        }
        return const Left('Client non trouvé');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de la mise à jour du mode',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> updateReferrals({
    required String uid,
    required List<String> referrals,
  }) async {
    // Input validation
    if (uid.trim().isEmpty) {
      return const Left('UID est requis');
    }

    if (referrals.length > 3) {
      return const Left('Maximum 3 parrainages autorisés');
    }

    // Validate each referral plate format (basic validation)
    final plateRegex = RegExp(r'^[A-Z0-9\-]+$', caseSensitive: false);
    for (int i = 0; i < referrals.length; i++) {
      if (referrals[i].trim().isNotEmpty &&
          !plateRegex.hasMatch(referrals[i].trim())) {
        return Left('Format de plaque invalide pour le parrainage ${i + 1}');
      }
    }

    // Clean referrals list
    final cleanedReferrals = referrals
        .map((r) => r.trim().toUpperCase())
        .where((r) => r.isNotEmpty)
        .toList();

    try {
      final response = await dio.post(
        Environment.flavor.apiUpdateReferrals,
        data: {'uid': uid.trim(), 'referrals': cleanedReferrals},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['message']?.toString() ??
              'Parrainages mis à jour avec succès';
          return Right(message);
        }
        return const Right('Parrainages mis à jour avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error =
              data['error']?.toString() ??
              'UID et liste de parrainages sont requis';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Client non trouvé');
        }
        return const Left('Client non trouvé');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de la mise à jour des parrainages',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> acceptImmediateSell(String uid) async {
    // Input validation
    if (uid.trim().isEmpty) {
      return const Left('UID est requis');
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiAcceptImmediateSell,
        data: {'uid': uid.trim()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['success']?.toString() ??
              'Statut du véhicule mis à jour avec succès';
          return Right(message);
        }
        return const Right('Statut du véhicule mis à jour avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'UID est requis';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Client introuvable';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Client introuvable');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de la mise à jour du statut',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> updateSellPrice({
    required String uid,
    required double newPrice,
  }) async {
    // Input validation
    if (uid.trim().isEmpty) {
      return const Left('UID est requis');
    }

    if (newPrice < 0) {
      return const Left('Le prix doit être un nombre positif');
    }

    if (newPrice > 999999999) {
      return const Left('Le prix est trop élevé');
    }

    // Check for valid decimal places (max 2)
    if ((newPrice * 100) % 1 != 0) {
      return const Left('Maximum 2 décimales autorisées');
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiUpdateSellPrice,
        data: {'uid': uid.trim(), 'newPrice': newPrice},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['success']?.toString() ??
              'Prix de vente mis à jour avec succès';
          return Right(message);
        }
        return const Right('Prix de vente mis à jour avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error =
              data['error']?.toString() ?? 'UID et nouveau prix sont requis';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Client introuvable');
        }
        return const Left('Client introuvable');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de la mise à jour du prix de vente',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> verifyClient({
    required String uid,
  }) async {
    // Input validation
    if (uid.trim().isEmpty) {
      return const Left('UID est requis');
    }

    try {
      final response = await dio.post(
        Environment.flavor.apiVerifyClient,
        data: {'uid': uid.trim()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final isClient = data['isClient'] as bool? ?? false;
          if (isClient) {
            final clientInfo =
                data['clientInfo'] as Map<String, dynamic>? ?? {};
            return Right({
              'isClient': true,
              'message':
                  data['success']?.toString() ?? 'Client vérifié avec succès',
              'clientInfo': clientInfo,
            });
          }
        }
        return const Left('Format de réponse invalide');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'UID invalide';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 403) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Compte client désactivé';
          final details = data['details']?.toString();
          final accountStatus = data['accountStatus']?.toString();
          if (accountStatus != null) {
            return Left('$error (Statut: $accountStatus)');
          }
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Accès refusé');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Client non trouvé';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Client non trouvé');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 422) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Document client invalide';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Document client invalide ou corrompu');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de la vérification du client',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, List<Notification>>> getClientNotifications({
    required String uid,
  }) async {
    // Input validation
    if (uid.trim().isEmpty) {
      return const Left('UID est requis');
    }

    try {
      final response = await dio.post(
        Environment
            .flavor
            .apiGetClientNotifications, // Adjust based on your API structure
        data: {'uid': uid.trim()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final notificationsData = data['data'] as List<dynamic>?;
          if (notificationsData != null) {
            final notifications = notificationsData
                .map(
                  (item) => Notification.fromJson(item as Map<String, dynamic>),
                )
                .toList();
            return Right(notifications);
          }
          return const Right([]);
        }
        return const Left('Format de réponse invalide');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'UID invalide';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Client non trouvé');
        }
        return const Left('Client non trouvé');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de la récupération des notifications',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }
}
