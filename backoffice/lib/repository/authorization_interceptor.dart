import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthorizationInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Get fresh token
        final token = await user.getIdToken();

        // Add token to headers
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (e) {
      // If token retrieval fails, continue without token
      debugPrint('Error getting auth token: $e');
      handler.next(options);
    }
  }
}