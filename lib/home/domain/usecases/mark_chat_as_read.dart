import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseMarkChatAsRead
    implements UseCaseFutureEitherString<String, String> {
  final HomeRepository _repository;

  UseCaseMarkChatAsRead({required HomeRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, String>> call(String param) async {
    final Either<Failure, String> result = await _repository.markChatAsReadByClient(param);

    return result.fold((Failure failure) {
      debugPrint("Mark chat as read failure: ${failure.message}");
      return Left(failure.message ?? "Erreur");
    }, Right.new);
  }
}
