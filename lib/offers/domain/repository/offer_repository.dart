import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/offers/domain/entities/offer.dart";

abstract class OfferRepository {
  Future<Either<Failure, Offer?>> getActiveOffer({
    required String clientUid,
  });

  Future<Either<Failure, String>> acceptOffer({
    required String clientUid,
    required String offerId,
  });

  Future<Either<Failure, String>> rejectOffer({
    required String clientUid,
    required String offerId,
  });
}
