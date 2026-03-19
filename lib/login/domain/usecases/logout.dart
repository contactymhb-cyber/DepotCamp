import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/login/domain/repository/auth_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseLogout implements UseCaseFutureEitherStringNoParams<void> {
  final AuthRepository _repository;

  UseCaseLogout({required AuthRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, void>> call() async {
    final Either<Failure, void> result = await _repository.logout();

    return result.fold((Failure failure) {
      debugPrint("Logout failure: ${failure.message}");
      return Left(failure.message ?? "Erreur de déconnexion");
    }, (success) => const Right(null));
  }
}
