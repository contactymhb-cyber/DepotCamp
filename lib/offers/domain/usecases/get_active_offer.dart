import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/offers/domain/entities/offer.dart";
import "package:depotcamp/offers/domain/entities/params.dart";
import "package:depotcamp/offers/domain/repository/offer_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseGetActiveOffer
    implements
        UseCaseFutureEitherString<Offer?, ParamsGetActiveOffer> {
  final OfferRepository _repository;

  UseCaseGetActiveOffer({required OfferRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, Offer?>> call(ParamsGetActiveOffer param) async {
    final Either<Failure, Offer?> result =
        await _repository.getActiveOffer(clientUid: param.clientUid);

    return result.fold((Failure failure) {
      debugPrint("Get active offer failure: ${failure.message}");
      return Left(failure.message ?? "Erreur lors de la récupération de l'offre");
    }, Right.new);
  }
}
