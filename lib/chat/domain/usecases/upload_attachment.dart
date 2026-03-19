import "package:dartz/dartz.dart";
import "package:depotcamp/chat/domain/repository/chat_repository.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/entities/params.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";

class ParamsUploadAttachment extends Params {
  final String localPath;
  final String clientUid;
  final String messageId;
  final void Function(double progress) onProgress;
  final String? fileName; // Optional custom filename (for thumbnails)

  const ParamsUploadAttachment({
    required this.localPath,
    required this.clientUid,
    required this.messageId,
    required this.onProgress,
    this.fileName,
  });
}

class UseCaseUploadAttachment
    implements
        UseCaseFutureEitherString<String, ParamsUploadAttachment> {
  final ChatRepository _repository;

  UseCaseUploadAttachment({required ChatRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsUploadAttachment param) async {
    final Either<Failure, String> result = await _repository.uploadAttachment(
      localPath: param.localPath,
      clientUid: param.clientUid,
      messageId: param.messageId,
      onProgress: param.onProgress,
      fileName: param.fileName,
    );

    return result.fold(
      (Failure failure) =>
          Left(failure.message ?? "Erreur lors du téléchargement"),
      Right.new,
    );
  }
}
