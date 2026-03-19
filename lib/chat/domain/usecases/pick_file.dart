import "package:dartz/dartz.dart";
import "package:depotcamp/chat/domain/repository/chat_repository.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";

class UseCasePickFile
    implements UseCaseFutureEitherStringNoParams<String?> {
  final ChatRepository _repository;

  UseCasePickFile({required ChatRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, String?>> call() async {
    final Either<Failure, String?> result = await _repository.pickFile();

    return result.fold(
      (Failure failure) =>
          Left(failure.message ?? "Erreur lors de la sélection du fichier"),
      Right.new,
    );
  }
}
