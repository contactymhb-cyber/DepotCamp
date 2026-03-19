import "package:depotcamp/core/domain/entities/failures.dart";
import "package:equatable/equatable.dart";

abstract class BaseException extends Equatable implements Exception {
  final String? code;
  final String? message;
  final StackTrace? stacktrace;

  const BaseException({this.code, this.message, this.stacktrace});

  Failure get toFailure =>
      UnknownFailure(code: code, message: message, stacktrace: stacktrace);

  @override
  List<Object?> get props => <Object?>[code, message, stacktrace];

  @override
  String toString() => message ?? "Exception occurred";
}

class NetworkException extends BaseException {
  const NetworkException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      NetworkFailure(code: code, message: message, stacktrace: stacktrace);
}

class ServerException extends BaseException {
  const ServerException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      ServerFailure(code: code, message: message, stacktrace: stacktrace);
}

class CacheReadException extends BaseException {
  const CacheReadException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      CacheFailure(code: code, message: message, stacktrace: stacktrace);
}

class CacheWriteException extends BaseException {
  const CacheWriteException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      CacheFailure(code: code, message: message, stacktrace: stacktrace);
}

class ValidationException extends BaseException {
  const ValidationException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      ValidationFailure(code: code, message: message, stacktrace: stacktrace);
}

class InvalidInputException extends BaseException {
  const InvalidInputException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      ValidationFailure(code: code, message: message, stacktrace: stacktrace);
}

class UnknownException extends BaseException {
  const UnknownException({super.code, super.message, super.stacktrace});

  @override
  Failure get toFailure =>
      UnknownFailure(code: code, message: message, stacktrace: stacktrace);
}
