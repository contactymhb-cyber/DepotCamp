import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/entities/params.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseUpdateReferrals
    implements UseCaseFutureEitherString<String, ParamsUpdateReferrals> {
  final HomeRepository _repository;

  UseCaseUpdateReferrals({required HomeRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsUpdateReferrals param) async {
    final Either<Failure, String> result = await _repository.updateReferrals(
      uid: param.uid,
      referrals: param.referrals,
    );

    return result.fold((Failure failure) {
      debugPrint("Update referrals failure: ${failure.message}");
      return Left(failure.message ?? "Erreur de mise à jour des parrainages");
    }, Right.new);
  }
}
