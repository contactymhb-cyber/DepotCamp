import "package:firebase_auth/firebase_auth.dart";

abstract class AuthSourceFirebase {
  Future<User> login({required String email, required String password});
  Future<void> logout();
  User? getCurrentUser();
}

class AuthSourceFirebaseImpl implements AuthSourceFirebase {
  final FirebaseAuth _firebaseAuth;

  AuthSourceFirebaseImpl({required FirebaseAuth firebaseAuth})
    : _firebaseAuth = firebaseAuth;

  @override
  Future<User> login({required String email, required String password}) async {
    try {
      final UserCredential credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user == null) {
        throw Exception("User is null after authentication");
      }
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case "invalid-email":
          throw Exception("Adresse email invalide.");
        case "user-disabled":
          throw Exception("Ce compte a été désactivé.");
        case "user-not-found":
          throw Exception("Aucun utilisateur trouvé avec cet email.");
        case "wrong-password":
          throw Exception("Mot de passe incorrect.");
        case "too-many-requests":
          throw Exception("Trop de tentatives, veuillez réessayer plus tard.");
        case "user-token-expired":
          throw Exception("Votre session a expiré, veuillez vous reconnecter.");
        case "network-request-failed":
          throw Exception(
            "Problème de connexion réseau. Vérifiez votre internet.",
          );
        case "invalid-credential":
        case "INVALID_LOGIN_CREDENTIALS":
          throw Exception("Identifiants de connexion invalides.");
        case "operation-not-allowed":
          throw Exception("Connexion par email/mot de passe désactivée.");
        default:
          throw Exception("Erreur inconnue : ${e.message}");
      }
    }
  }

  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  @override
  User? getCurrentUser() => _firebaseAuth.currentUser;
}
