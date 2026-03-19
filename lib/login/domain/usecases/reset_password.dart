import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/login/domain/entities/params.dart";
import "package:depotcamp/login/domain/repository/auth_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseResetPassword
    implements UseCaseFutureEitherString<String, ParamsResetPassword> {
  final AuthRepository _repository;

  UseCaseResetPassword({required AuthRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsResetPassword param) async {
    final Either<Failure, String> result = await _repository.resetPassword(param.email);

    return result.fold((Failure failure) {
      debugPrint("Reset password failure: ${failure.message}");
      return Left(failure.message ?? "Erreur de réinitialisation");
    }, Right.new);
  }
}
