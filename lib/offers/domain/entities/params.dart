import "package:depotcamp/core/domain/entities/params.dart";

class ParamsGetActiveOffer extends Params {
  final String clientUid;

  const ParamsGetActiveOffer({required this.clientUid});
}

class ParamsAcceptOffer extends Params {
  final String clientUid;
  final String offerId;

  const ParamsAcceptOffer({
    required this.clientUid,
    required this.offerId,
  });
}

class ParamsRejectOffer extends Params {
  final String clientUid;
  final String offerId;

  const ParamsRejectOffer({
    required this.clientUid,
    required this.offerId,
  });
}
