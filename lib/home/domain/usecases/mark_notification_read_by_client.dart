import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseMarkNotificationReadByClient {
  final HomeRepository _repository;

  UseCaseMarkNotificationReadByClient({required HomeRepository repository})
    : _repository = repository;

  Future<Either<String, String>> call({
    required String notificationId,
    required String clientUid,
  }) async {
    final Either<Failure, String> result = await _repository.markNotificationReadByClient(
      notificationId: notificationId,
      clientUid: clientUid,
    );

    return result.fold((Failure failure) {
      debugPrint("Mark notification read failure: ${failure.message}");
      return Left(
        failure.message ?? "Erreur lors du marquage de la notification",
      );
    }, Right.new);
  }
}

