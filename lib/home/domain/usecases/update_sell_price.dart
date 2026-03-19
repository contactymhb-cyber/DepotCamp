import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/entities/params.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseUpdateSellPrice
    implements UseCaseFutureEitherString<String, ParamsUpdateSellPrice> {
  final HomeRepository _repository;

  UseCaseUpdateSellPrice({required HomeRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsUpdateSellPrice param) async {
    final Either<Failure, String> result = await _repository.updateSellPrice(
      uid: param.uid,
      newPrice: param.newPrice,
    );

    return result.fold((Failure failure) {
      debugPrint("Update sell price failure: ${failure.message}");
      return Left(failure.message ?? "Erreur de mise à jour du prix de vente");
    }, Right.new);
  }
}
