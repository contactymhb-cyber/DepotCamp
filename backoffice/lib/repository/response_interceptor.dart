import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResponseInterceptor extends Interceptor {
  final Function? onTokenExpired;
  final Function? onUnauthorized;
  final Function? onAdminRequired;
  
  ResponseInterceptor({
    this.onTokenExpired,
    this.onUnauthorized,
    this.onAdminRequired,
  });
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response != null) {
      final statusCode = err.response!.statusCode;
      final data = err.response!.data;
      final errorCode = data is Map ? data['code'] : null;
      
      switch (statusCode) {
        case 401:
          // Unauthorized errors
          if (errorCode == 'TOKEN_EXPIRED') {
            // Token expired - sign out and redirect to login
            await FirebaseAuth.instance.signOut();
            onTokenExpired?.call();
            
            err.response!.statusMessage = 'Session expirée. Veuillez vous reconnecter.';
          } else if (errorCode == 'NO_TOKEN') {
            // No token provided
            await FirebaseAuth.instance.signOut();
            onUnauthorized?.call();
            
            err.response!.statusMessage = 'Non authentifié. Veuillez vous connecter.';
          } else if (errorCode == 'INVALID_TOKEN') {
            // Invalid token
            await FirebaseAuth.instance.signOut();
            onUnauthorized?.call();
            
            err.response!.statusMessage = 'Token invalide. Veuillez vous reconnecter.';
          } else if (errorCode == 'TOKEN_REVOKED') {
            // Token revoked
            await FirebaseAuth.instance.signOut();
            onUnauthorized?.call();
            
            err.response!.statusMessage = 'Accès révoqué. Veuillez contacter l\'administrateur.';
          } else if (errorCode == 'USER_NOT_FOUND') {
            // User no longer exists
            await FirebaseAuth.instance.signOut();
            onUnauthorized?.call();
            
            err.response!.statusMessage = 'Utilisateur introuvable.';
          }
          break;
          
        case 403:
          // Forbidden errors
          if (errorCode == 'ADMIN_REQUIRED') {
            // Admin privileges required
            onAdminRequired?.call();
            
            err.response!.statusMessage = 'Privilèges administrateur requis.';
          } else {
            err.response!.statusMessage = 'Accès non autorisé.';
          }
          break;
      }
    }
    
    handler.next(err);
  }
}