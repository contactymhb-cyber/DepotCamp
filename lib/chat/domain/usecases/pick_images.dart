import "package:dartz/dartz.dart";
import "package:depotcamp/chat/domain/repository/chat_repository.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";

class UseCasePickImages
    implements UseCaseFutureEitherStringNoParams<List<String>> {
  final ChatRepository _repository;

  UseCasePickImages({required ChatRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, List<String>>> call() async {
    final Either<Failure, List<String>> result = await _repository.pickImages();

    return result.fold(
      (Failure failure) =>
          Left(failure.message ?? "Erreur lors de la sélection des images"),
      Right.new,
    );
  }
}
