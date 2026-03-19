import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseGetClientNotifications
    implements UseCaseFutureEitherString<List<NotificationEntity>, String> {
  final HomeRepository _repository;

  UseCaseGetClientNotifications({required HomeRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, List<NotificationEntity>>> call(String param) async {
    final Either<Failure, List<NotificationEntity>> result = await _repository.getClientNotifications(uid: param);

    return result.fold((Failure failure) {
      debugPrint("Get client notifications failure: ${failure.message}");
      return Left(
        failure.message ?? "Erreur de récupération des notifications",
      );
    }, Right.new);
  }
}
