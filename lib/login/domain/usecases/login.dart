import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/login/domain/entities/params.dart";
import "package:depotcamp/login/domain/entities/user_entity.dart";
import "package:depotcamp/login/domain/repository/auth_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseLogin
    implements UseCaseFutureEitherString<UserEntity, ParamsLogin> {
  final AuthRepository _repository;

  UseCaseLogin({required AuthRepository repository}) : _repository = repository;

  @override
  Future<Either<String, UserEntity>> call(ParamsLogin param) async {
    final Either<Failure, UserEntity> result = await _repository.login(
      email: param.email,
      password: param.password,
    );

    return result.fold((Failure failure) {
      debugPrint("Login failure: ${failure.message}");
      return Left(failure.message ?? "Erreur de connexion");
    }, Right.new);
  }
}
