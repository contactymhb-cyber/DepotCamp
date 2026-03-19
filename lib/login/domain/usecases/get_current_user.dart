import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/login/domain/entities/user_entity.dart";
import "package:depotcamp/login/domain/repository/auth_repository.dart";

class UseCaseGetCurrentUser
    implements UseCaseEitherStringNoParams<UserEntity?> {
  final AuthRepository _repository;

  UseCaseGetCurrentUser({required AuthRepository repository})
    : _repository = repository;

  @override
  Either<String, UserEntity?> call() {
    final Either<Failure, UserEntity?> result = _repository.getCurrentUser();

    return result.fold(
      (Failure failure) => Left(failure.message ?? "Erreur"),
      Right.new,
    );
  }
}
