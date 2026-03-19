import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/entities/app_config.dart";
import "package:depotcamp/app/domain/entities/app_version.dart";
import "package:depotcamp/core/domain/entities/failures.dart";

/// Contract for app-level operations that talk to remote services.
abstract class AppRepository {
  Future<Either<String, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  });

  Future<Either<Failure, AppVersion>> getAppVersion();

  Future<Either<Failure, AppConfig>> getAppConfig();
}
