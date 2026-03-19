import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/entities/app_version.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:flutter/foundation.dart";

class UseCaseGetAppVersion
    implements UseCaseFutureEitherStringNoParams<AppVersion> {
  final AppRepository _repository;

  UseCaseGetAppVersion({required AppRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, AppVersion>> call() async {
    final Either<Failure, AppVersion> result = await _repository.getAppVersion();

    return result.fold(
      (Failure failure) {
        debugPrint("Get app version failure: ${failure.message}");
        return Left(failure.message ?? "Erreur lors de la récupération de la version");
      },
      Right.new,
    );
  }
}
