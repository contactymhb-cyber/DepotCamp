import "package:depotcamp/core/domain/entities/params.dart";

class ParamsSendMessage extends Params {
  final String message;
  final bool isSenderClient;
  final String clientUid;
  final String senderUid;
  final String? type;
  final String? attachmentUrl;
  final String? attachmentFileName;
  final int? attachmentFileSize;
  final String? thumbnailUrl;

  const ParamsSendMessage({
    required this.message,
    required this.isSenderClient,
    required this.clientUid,
    required this.senderUid,
    this.type,
    this.attachmentUrl,
    this.attachmentFileName,
    this.attachmentFileSize,
    this.thumbnailUrl,
  });
}

class ParamsSetMode extends Params {
  final String uid;
  final bool? isModeHivernage;
  final bool? isModeChargeComplete;
  final bool? isModeTestEtancheite;
  final bool? lockNonScheduledVisitors;

  const ParamsSetMode({
    required this.uid,
    this.isModeHivernage,
    this.isModeChargeComplete,
    this.isModeTestEtancheite,
    this.lockNonScheduledVisitors,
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

class ParamsWatchNotifications extends Params {
  final String clientUid;
  final String clientEmail;
  final String? vehicleStatus;

  const ParamsWatchNotifications({
    required this.clientUid,
    required this.clientEmail,
    this.vehicleStatus,
  });
}
