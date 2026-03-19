import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseWatchMessages implements UseCaseStream<List<ChatMessage>, String> {
  final HomeRepository _repository;

  UseCaseWatchMessages({required HomeRepository repository})
    : _repository = repository;

  @override
  Stream<List<ChatMessage>> call(String param) => _repository.watchMessages(param);
}
