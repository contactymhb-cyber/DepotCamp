import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depotcamp/repository/api_exception.dart';
import 'package:depotcamp/repository/client.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Repository {
  final Dio _dio;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Repository({required String baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json'},
        ),
      );

  /// -----------------------
  /// 🔐 AUTHENTICATION
  /// -----------------------

  /// Login with Email & Password
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw ApiException(e.message ?? "Login failed");
    }
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Get Current User
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  Stream<Client?> streamClient(String uid) {
    return _firestore
        .collection('clients')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return Client.fromFirestore(snapshot);
      } else {
        return null;
      }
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
      final response = await _dio.post(
        '/saveFCMToken',
        data: {'uid': uid, 'email': email, 'token': token},
      );
      return response.data;
    } on DioException catch (e) {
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
      final response = await _dio.post(
        '/setMode',
        data: {'uid': uid, 'mode': mode},
      );
      return response.data;
    } on DioException catch (e) {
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
      final response = await _dio.post(
        '/updateReferrals',
        data: {'uid': uid, 'referrals': referrals},
      );
      return response.data;
    } on DioException catch (e) {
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
      final response = await _dio.post(
        '/updateSellPrice',
        data: {'uid': uid, 'newPrice': newPrice},
      );
      return response.data;
    } on DioException catch (e) {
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
      final response = await _dio.post(
        '/acceptImmediateSell',
        data: {'uid': uid},
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException(
        e.response?.data['error'] ?? 'Failed to accept immediate sell',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
