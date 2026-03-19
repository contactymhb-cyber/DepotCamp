import "package:dartz/dartz.dart";

/// use cases with parameters
abstract class UseCase<T, P> {
  T call(P param);
}

abstract class UseCaseFuture<T, P> {
  Future<T> call(P param);
}

abstract class UseCaseEither<L, R, P> {
  Either<L, R> call(P param);
}

abstract class UseCaseEitherString<R, P> {
  Either<String, R> call(P param);
}

abstract class UseCaseFutureEither<L, R, P> {
  Future<Either<L, R>> call(P param);
}

abstract class UseCaseFutureEitherString<R, P> {
  Future<Either<String, R>> call(P param);
}

abstract class UseCaseStream<T, P> {
  Stream<T> call(P param);
}

abstract class UseCaseStreamEither<L, R, P> {
  Stream<Either<L, R>> call(P param);
}

/// use cases with no params
abstract class UseCaseNoParams<T> {
  T call();
}

abstract class UseCaseFutureNoParams<T> {
  Future<T> call();
}

abstract class UseCaseEitherNoParams<L, R> {
  Either<L, R> call();
}

abstract class UseCaseEitherStringNoParams<R> {
  Either<String, R> call();
}

abstract class UseCaseFutureEitherNoParams<L, R> {
  Future<Either<L, R>> call();
}

abstract class UseCaseFutureEitherStringNoParams<R> {
  Future<Either<String, R>> call();
}

abstract class UseCaseStreamNoParams<T> {
  Stream<T> call();
}

abstract class UseCaseStreamEitherNoParams<L, R> {
  Stream<Either<L, R>> call();
}
