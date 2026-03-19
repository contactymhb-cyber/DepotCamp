import "package:equatable/equatable.dart";

abstract class Failure extends Equatable {
  final String? code;
  final String? message;
  final StackTrace? stacktrace;

  const Failure({this.code, this.message, this.stacktrace});

  @override
  List<Object?> get props => <Object?>[code, message, stacktrace];

  @override
  bool? get stringify => true;
}

class UnknownFailure extends Failure {
  const UnknownFailure({super.code, super.message, super.stacktrace});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.code, super.message, super.stacktrace});
}

class ServerFailure extends Failure {
  const ServerFailure({super.code, super.message, super.stacktrace});
}

class CacheFailure extends Failure {
  const CacheFailure({super.code, super.message, super.stacktrace});
}

class ValidationFailure extends Failure {
  const ValidationFailure({super.code, super.message, super.stacktrace});
}
