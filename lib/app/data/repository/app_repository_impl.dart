import "package:dartz/dartz.dart";
import "package:depotcamp/app/data/datasources/app_remote_data_source.dart";
import "package:depotcamp/app/domain/repository/app_repository.dart";

class AppRepositoryImpl implements AppRepository {
  final AppRemoteDataSource _remote;

  AppRepositoryImpl({required AppRemoteDataSource remote}) : _remote = remote;

  @override
  Future<Either<String, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  }) => _remote.saveFCMToken(uid: uid, token: token, email: email);
}
