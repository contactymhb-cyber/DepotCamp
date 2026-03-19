import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/login/data/datasource/auth_source_api.dart";
import "package:depotcamp/login/data/datasource/auth_source_firebase.dart";
import "package:depotcamp/login/data/models/user_model.dart";
import "package:depotcamp/login/domain/entities/user_entity.dart";
import "package:depotcamp/login/domain/repository/auth_repository.dart";
import "package:firebase_auth/firebase_auth.dart";

class AuthRepositoryImpl implements AuthRepository {
  final AuthSourceFirebase _sourceFirebase;
  final AuthSourceApi _sourceApi;

  AuthRepositoryImpl({
    required AuthSourceFirebase sourceFirebase,
    required AuthSourceApi sourceApi,
  }) : _sourceFirebase = sourceFirebase,
       _sourceApi = sourceApi;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final User user = await _sourceFirebase.login(
        email: email,
        password: password,
      );
      return Right(UserModel.fromFirebaseUser(user));
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _sourceFirebase.logout();
      return const Right(null);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Either<Failure, UserEntity?> getCurrentUser() {
    try {
      final User? user = _sourceFirebase.getCurrentUser();
      if (user == null) return const Right(null);
      return Right(UserModel.fromFirebaseUser(user));
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> resetPassword(String email) async {
    try {
      final String message = await _sourceApi.resetPassword(email);
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> saveFCMToken({
    required String uid,
    required String token,
    required String email,
  }) async {
    try {
      final String message = await _sourceApi.saveFCMToken(
        uid: uid,
        token: token,
        email: email,
      );
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }
}
