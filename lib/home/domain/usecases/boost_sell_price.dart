import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseBoostSellPrice
    implements UseCaseFutureEither<Failure, String, String> {
  final HomeRepository _repository;

  UseCaseBoostSellPrice({required HomeRepository repository})
      : _repository = repository;

  @override
  Future<Either<Failure, String>> call(String uid) =>
      _repository.boostSellPrice(uid);
}

