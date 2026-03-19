class UserEntity {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;
  final bool emailVerified;

  const UserEntity({
    required this.uid,
    required this.emailVerified, this.email,
    this.displayName,
    this.photoURL,
  });
}
