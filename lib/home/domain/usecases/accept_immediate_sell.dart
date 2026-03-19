import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseAcceptImmediateSell
    implements UseCaseFutureEitherString<String, String> {
  final HomeRepository _repository;

  UseCaseAcceptImmediateSell({required HomeRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, String>> call(String param) async {
    final Either<Failure, String> result = await _repository.acceptImmediateSell(param);

    return result.fold((Failure failure) {
      debugPrint("Accept immediate sell failure: ${failure.message}");
      return Left(failure.message ?? "Erreur");
    }, Right.new);
  }
}
