class Offer {
  final String offerId;
  final String clientUid;
  final double price;
  final String notificationTitle;
  final String notificationBody;
  final OfferStatus status;
  final DateTime createdAt;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final DateTime? actionTakenAt;

  const Offer({
    required this.offerId,
    required this.clientUid,
    required this.price,
    required this.notificationTitle,
    required this.notificationBody,
    required this.status,
    required this.createdAt,
    this.activatedAt,
    this.expiresAt,
    this.actionTakenAt,
  });

  Offer copyWith({
    String? offerId,
    String? clientUid,
    double? price,
    String? notificationTitle,
    String? notificationBody,
    OfferStatus? status,
    DateTime? createdAt,
    DateTime? activatedAt,
    DateTime? expiresAt,
    DateTime? actionTakenAt,
  }) =>
      Offer(
        offerId: offerId ?? this.offerId,
        clientUid: clientUid ?? this.clientUid,
        price: price ?? this.price,
        notificationTitle: notificationTitle ?? this.notificationTitle,
        notificationBody: notificationBody ?? this.notificationBody,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        activatedAt: activatedAt ?? this.activatedAt,
        expiresAt: expiresAt ?? this.expiresAt,
        actionTakenAt: actionTakenAt ?? this.actionTakenAt,
      );

  @override
  String toString() =>
      "Offer{offerId: $offerId, clientUid: $clientUid, price: $price, status: $status, expiresAt: $expiresAt}";
}

enum OfferStatus {
  pending,
  active,
  accepted,
  rejected;

  String get value {
    switch (this) {
      case OfferStatus.pending:
        return "pending";
      case OfferStatus.active:
        return "active";
      case OfferStatus.accepted:
        return "accepted";
      case OfferStatus.rejected:
        return "rejected";
    }
  }
}

extension OfferStatusStringExtensions on String {
  OfferStatus get toOfferStatus {
    switch (toLowerCase()) {
      case "pending":
        return OfferStatus.pending;
      case "active":
        return OfferStatus.active;
      case "accepted":
        return OfferStatus.accepted;
      case "rejected":
        return OfferStatus.rejected;
      default:
        throw Exception("Invalid offer status: $this");
    }
  }
}
