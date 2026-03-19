import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/offers/domain/entities/params.dart";
import "package:depotcamp/offers/domain/repository/offer_repository.dart";
import "package:flutter/foundation.dart";

class UseCaseRejectOffer
    implements UseCaseFutureEitherString<String, ParamsRejectOffer> {
  final OfferRepository _repository;

  UseCaseRejectOffer({required OfferRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, String>> call(ParamsRejectOffer param) async {
    final Either<Failure, String> result = await _repository.rejectOffer(
      clientUid: param.clientUid,
      offerId: param.offerId,
    );

    return result.fold((Failure failure) {
      debugPrint("Reject offer failure: ${failure.message}");
      return Left(failure.message ?? "Erreur lors du rejet de l'offre");
    }, Right.new);
  }
}
