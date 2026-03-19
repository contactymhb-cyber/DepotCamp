import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseGetChatMetadata implements UseCaseStream<ChatMetadata?, String> {
  final HomeRepository _repository;

  UseCaseGetChatMetadata({required HomeRepository repository})
    : _repository = repository;

  @override
  Stream<ChatMetadata?> call(String param) => _repository.getChatMetadata(param);
}
