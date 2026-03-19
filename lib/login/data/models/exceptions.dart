import "package:depotcamp/core/data/models/exceptions.dart";
import "package:depotcamp/core/domain/entities/failures.dart";

class AuthFailure extends Failure {
  const AuthFailure({super.code, super.message, super.stacktrace});
}

class AuthException extends BaseException {
  const AuthException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      AuthFailure(code: code, message: message, stacktrace: stacktrace);
}
