import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/login/domain/entities/user_entity.dart";

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> logout();

  Either<Failure, UserEntity?> getCurrentUser();

  Future<Either<Failure, String>> resetPassword(String email);

  Future<Either<Failure, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  });
}
