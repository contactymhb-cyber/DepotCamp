import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depotcamp/app/ui/environment.dart';
import 'package:depotcamp/repository/api_exception.dart';
import 'package:depotcamp/repository/client.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Repository {
  final Dio dio;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  Repository({
    required this.auth,
    required this.firestore,
    required this.dio,
  });

  /// -----------------------
  /// 🔐 AUTHENTICATION
  /// -----------------------

  Future<User?> login({required String email, required String password}) async {
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          throw ApiException("Adresse email invalide.");
        case 'user-disabled':
          throw ApiException("Ce compte a été désactivé.");
        case 'user-not-found':
          throw ApiException("Aucun utilisateur trouvé avec cet email.");
        case 'wrong-password':
          throw ApiException("Mot de passe incorrect.");
        case 'too-many-requests':
          throw ApiException(
            "Trop de tentatives, veuillez réessayer plus tard.",
          );
        case 'user-token-expired':
          throw ApiException(
            "Votre session a expiré, veuillez vous reconnecter.",
          );
        case 'network-request-failed':
          throw ApiException(
            "Problème de connexion réseau. Vérifiez votre internet.",
          );
        case 'invalid-credential':
        case 'INVALID_LOGIN_CREDENTIALS':
          throw ApiException("Identifiants de connexion invalides.");
        case 'operation-not-allowed':
          throw ApiException("Connexion par email/mot de passe désactivée.");
        default:
          throw ApiException("Erreur inconnue : ${e.message}");
      }
    }
  }

  Future<void> logout() async => auth.signOut();
  User? getCurrentUser() => auth.currentUser;

  Stream<Client?> watchClient(String uid) {
    return firestore.collection('clients').doc(uid).snapshots().map((
      snapshot,
    ) {
      if (snapshot.exists) return Client.fromFirestore(snapshot);
      return null;
    });
  }

  /// -----------------------
  /// 🌍 API CALLS
  /// -----------------------

  Future<Map<String, dynamic>> saveFCMToken({
    required String uid,
    required String email,
    required String token,
  }) async {
    try {
      final response = await dio.post(
        Environment.flavor.saveFCMToken,
        data: {'uid': uid, 'email': email, 'token': token},
      );
      return response.data;
    } on DioException catch (e) {
      developer.log(e.toString());
      throw ApiException(
        e.response?.data['error'] ?? 'Failed to save FCM token',
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<Map<String, dynamic>> setMode({
    required String uid,
    required String mode,
  }) async {
    try {
      final response = await dio.post(
        Environment.flavor.setMode,
        data: {'uid': uid, 'mode': mode},
      );
      return response.data;
    } on DioException catch (e) {
      developer.log(e.toString());
      throw ApiException(
        e.response?.data['error'] ?? 'Failed to set mode',
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<Map<String, dynamic>> updateReferrals({
    required String uid,
    required List<String> referrals,
  }) async {
    try {
      final response = await dio.post(
        Environment.flavor.updateReferrals,
        data: {'uid': uid, 'referrals': referrals},
      );
      return response.data;
    } on DioException catch (e) {
      developer.log(e.toString());
      throw ApiException(
        e.response?.data['error'] ?? 'Failed to update referrals',
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<Map<String, dynamic>> updateSellPrice({
    required String uid,
    required double newPrice,
  }) async {
    try {
      final response = await dio.post(
        Environment.flavor.updateSellPrice,
        data: {'uid': uid, 'newPrice': newPrice},
      );
      return response.data;
    } on DioException catch (e) {
      developer.log(e.toString());
      throw ApiException(
        e.response?.data['error'] ?? 'Failed to update sell price',
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<Map<String, dynamic>> acceptImmediateSell({
    required String uid,
  }) async {
    try {
      final response = await dio.post(
        Environment.flavor.acceptImmediateSell,
        data: {'uid': uid},
      );
      return response.data;
    } on DioException catch (e) {
      developer.log(e.toString());
      throw ApiException(
        e.response?.data['error'] ?? 'Failed to accept immediate sell',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
