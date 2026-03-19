import "package:depotcamp/login/domain/entities/user_entity.dart";
import "package:firebase_auth/firebase_auth.dart";

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.emailVerified, super.email,
    super.displayName,
    super.photoURL,
  });

  factory UserModel.fromFirebaseUser(User user) => UserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoURL: user.photoURL,
      emailVerified: user.emailVerified,
    );
}
