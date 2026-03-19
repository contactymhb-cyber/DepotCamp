import "package:dartz/dartz.dart";
import "package:depotcamp/app/data/datasources/app_config_data_source.dart";
import "package:depotcamp/app/data/datasources/app_remote_data_source.dart";
import "package:depotcamp/app/data/datasources/app_version_data_source.dart";
import "package:depotcamp/app/domain/entities/app_config.dart";
import "package:depotcamp/app/domain/entities/app_version.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";
import "package:depotcamp/core/data/models/exceptions.dart";
import "package:depotcamp/core/domain/entities/failures.dart";

class AppRepositoryImpl implements AppRepository {
  final AppRemoteDataSource _remote;
  final AppVersionDataSource _versionDataSource;
  final AppConfigDataSource _appConfigDataSource;

  AppRepositoryImpl({
    required AppRemoteDataSource remote,
    required AppVersionDataSource versionDataSource,
    required AppConfigDataSource appConfigDataSource,
  })  : _remote = remote,
        _versionDataSource = versionDataSource,
        _appConfigDataSource = appConfigDataSource;

  @override
  Future<Either<String, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  }) => _remote.saveFCMToken(uid: uid, token: token, email: email);

  @override
  Future<Either<Failure, AppVersion>> getAppVersion() async {
    try {
      final AppVersion version = await _versionDataSource.getAppVersion();
      return Right(version);
    } on BaseException catch (e) {
      return Left(e.toFailure);
    } catch (e, st) {
      return Left(
        UnknownFailure(
          message: e.toString(),
          stacktrace: st,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, AppConfig>> getAppConfig() async {
    try {
      final AppConfig config = await _appConfigDataSource.getAppConfig();
      return Right(config);
    } on BaseException catch (e) {
      return Left(e.toFailure);
    } catch (e, st) {
      return Left(
        UnknownFailure(
          message: e.toString(),
          stacktrace: st,
        ),
      );
    }
  }
}
