import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/entities/params.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseSetMode
    implements UseCaseFutureEitherString<String, ParamsSetMode> {
  final HomeRepository _repository;

  UseCaseSetMode({required HomeRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsSetMode param) async {
    final Either<Failure, String> result = await _repository.setMode(
      uid: param.uid,
      isModeHivernage: param.isModeHivernage,
      isModeChargeComplete: param.isModeChargeComplete,
      isModeTestEtancheite: param.isModeTestEtancheite,
      lockNonScheduledVisitors: param.lockNonScheduledVisitors,
    );

    return result.fold((Failure failure) {
      debugPrint("Set mode failure: ${failure.message}");
      return Left(failure.message ?? "Erreur de mise à jour du mode");
    }, Right.new);
  }
}
