import "package:dartz/dartz.dart";

/// Contract for app-level operations that talk to remote services.
abstract class AppRepository {
  Future<Either<String, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  });
}
