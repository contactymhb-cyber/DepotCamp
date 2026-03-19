import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/offers/data/datasource/offer_source_api.dart";
import "package:depotcamp/offers/domain/entities/offer.dart";
import "package:depotcamp/offers/domain/repository/offer_repository.dart";

class OfferRepositoryImpl implements OfferRepository {
  final OfferSourceApi _sourceApi;

  OfferRepositoryImpl({required OfferSourceApi sourceApi})
      : _sourceApi = sourceApi;

  @override
  Future<Either<Failure, Offer?>> getActiveOffer({
    required String clientUid,
  }) async {
    try {
      final Offer? offer =
          await _sourceApi.getActiveOffer(clientUid: clientUid);
      return Right(offer);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> acceptOffer({
    required String clientUid,
    required String offerId,
  }) async {
    try {
      final String message = await _sourceApi.acceptOffer(
        clientUid: clientUid,
        offerId: offerId,
      );
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> rejectOffer({
    required String clientUid,
    required String offerId,
  }) async {
    try {
      final String message = await _sourceApi.rejectOffer(
        clientUid: clientUid,
        offerId: offerId,
      );
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }
}
