import "package:depotcamp/offers/domain/entities/offer.dart";

class OfferModel extends Offer {
  const OfferModel({
    required super.offerId,
    required super.clientUid,
    required super.price,
    required super.notificationTitle,
    required super.notificationBody,
    required super.status,
    required super.createdAt,
    super.activatedAt,
    super.expiresAt,
    super.actionTakenAt,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      offerId: json["offerId"].toString(),
      clientUid: json["clientUid"].toString(),
      price: (json["price"] is int)
          ? (json["price"] as int).toDouble()
          : (json["price"] as double),
      notificationTitle: json["notificationTitle"].toString(),
      notificationBody: json["notificationBody"].toString(),
      status: json["status"].toString().toOfferStatus,
      createdAt: DateTime.parse(json["createdAt"].toString()),
      activatedAt: json["activatedAt"] != null
          ? DateTime.parse(json["activatedAt"].toString())
          : null,
      expiresAt: json["expiresAt"] != null
          ? DateTime.parse(json["expiresAt"].toString())
          : null,
      actionTakenAt: json["actionTakenAt"] != null
          ? DateTime.parse(json["actionTakenAt"].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        "offerId": offerId,
        "clientUid": clientUid,
        "price": price,
        "notificationTitle": notificationTitle,
        "notificationBody": notificationBody,
        "status": status.value,
        "createdAt": createdAt.toIso8601String(),
        "activatedAt": activatedAt?.toIso8601String(),
        "expiresAt": expiresAt?.toIso8601String(),
        "actionTakenAt": actionTakenAt?.toIso8601String(),
      };
}
