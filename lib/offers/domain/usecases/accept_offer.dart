import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/offers/domain/entities/params.dart";
import "package:depotcamp/offers/domain/repository/offer_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseAcceptOffer
    implements UseCaseFutureEitherString<String, ParamsAcceptOffer> {
  final OfferRepository _repository;

  UseCaseAcceptOffer({required OfferRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsAcceptOffer param) async {
    final Either<Failure, String> result = await _repository.acceptOffer(
      clientUid: param.clientUid,
      offerId: param.offerId,
    );

    return result.fold((Failure failure) {
      debugPrint("Accept offer failure: ${failure.message}");
      return Left(failure.message ?? "Erreur lors de l'acceptation de l'offre");
    }, Right.new);
  }
}
