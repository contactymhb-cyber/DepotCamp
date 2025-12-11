import "package:depotcamp/core/domain/entities/params.dart";

class ParamsSendMessage extends Params {
  final String message;
  final bool isSenderClient;
  final String clientUid;
  final String senderUid;

  const ParamsSendMessage({
    required this.message,
    required this.isSenderClient,
    required this.clientUid,
    required this.senderUid,
  });
}

class ParamsSetMode extends Params {
  final String uid;
  final bool? isModeHivernage;
  final bool? isModeChargeComplete;
  final bool? isModeTestEtancheite;

  const ParamsSetMode({
    required this.uid,
    this.isModeHivernage,
    this.isModeChargeComplete,
    this.isModeTestEtancheite,
  });
}

class ParamsUpdateReferrals extends Params {
  final String uid;
  final List<String> referrals;

  const ParamsUpdateReferrals({required this.uid, required this.referrals});
}

class ParamsUpdateSellPrice extends Params {
  final String uid;
  final double newPrice;

  const ParamsUpdateSellPrice({required this.uid, required this.newPrice});
}
