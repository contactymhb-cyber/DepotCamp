import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/login/domain/entities/params.dart";
import "package:depotcamp/login/domain/repository/auth_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseSaveFCMToken
    implements UseCaseFutureEitherString<String, ParamsSaveFCMToken> {
  final AuthRepository _repository;

  UseCaseSaveFCMToken({required AuthRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsSaveFCMToken param) async {
    final Either<Failure, String> result = await _repository.saveFCMToken(
      uid: param.uid,
      token: param.token,
      email: param.email,
    );

    return result.fold((Failure failure) {
      debugPrint("Save FCM token failure: ${failure.message}");
      return Left(failure.message ?? "Erreur d'enregistrement du token");
    }, Right.new);
  }
}
