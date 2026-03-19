import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/entities/params.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseSendMessage
    implements UseCaseFutureEitherString<void, ParamsSendMessage> {
  final HomeRepository _repository;

  UseCaseSendMessage({required HomeRepository repository})
    : _repository = repository;

  @override
  Future<Either<String, void>> call(ParamsSendMessage param) async {
    final Either<Failure, void> result = await _repository.sendMessage(
      message: param.message,
      isSenderClient: param.isSenderClient,
      clientUid: param.clientUid,
      senderUid: param.senderUid,
      type: param.type,
      attachmentUrl: param.attachmentUrl,
      attachmentFileName: param.attachmentFileName,
      attachmentFileSize: param.attachmentFileSize,
      thumbnailUrl: param.thumbnailUrl,
    );

    return result.fold((Failure failure) {
      debugPrint("Send message failure: ${failure.message}");
      return Left(failure.message ?? "Erreur d'envoi du message");
    }, (_) => const Right(null));
  }
}
