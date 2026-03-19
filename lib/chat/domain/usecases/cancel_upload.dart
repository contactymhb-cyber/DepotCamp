import "package:dartz/dartz.dart";
import "package:depotcamp/chat/domain/repository/chat_repository.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";

class UseCaseCancelUpload implements UseCaseFutureEitherString<void, String> {
  final ChatRepository _repository;

  UseCaseCancelUpload({required ChatRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, void>> call(String remotePath) async {
    final Either<Failure, void> result =
        await _repository.cancelUpload(remotePath);

    return result.fold(
      (Failure failure) =>
          Left(failure.message ?? "Erreur lors de l'annulation"),
      Right.new,
    );
  }
}

