import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/entities/app_config.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:flutter/foundation.dart";

class UseCaseGetAppConfig
    implements UseCaseFutureEitherStringNoParams<AppConfig> {
  final AppRepository _repository;

  UseCaseGetAppConfig({required AppRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, AppConfig>> call() async {
    final Either<Failure, AppConfig> result = await _repository.getAppConfig();

    return result.fold(
      (Failure failure) {
        debugPrint("Get app config failure: ${failure.message}");
        return Left(
          failure.message ?? "Erreur lors de la récupération de la configuration",
        );
      },
      Right.new,
    );
  }
}
