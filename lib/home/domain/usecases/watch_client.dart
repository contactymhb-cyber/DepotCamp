import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseWatchClient implements UseCaseStream<Client?, String> {
  final HomeRepository _repository;

  UseCaseWatchClient({required HomeRepository repository})
    : _repository = repository;

  @override
  Stream<Client?> call(String param) => _repository.watchClient(param);
}
