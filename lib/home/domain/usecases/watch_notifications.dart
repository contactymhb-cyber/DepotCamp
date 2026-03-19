import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/home/domain/entities/params.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseWatchNotifications {
  final HomeRepository _repository;

  UseCaseWatchNotifications({required HomeRepository repository})
    : _repository = repository;

  Stream<List<NotificationEntity>> call(ParamsWatchNotifications param) =>
      _repository.watchNotifications(
        clientUid: param.clientUid,
        clientEmail: param.clientEmail,
        vehicleStatus: param.vehicleStatus,
      );
}

