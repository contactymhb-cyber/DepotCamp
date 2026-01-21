class Offer {
  final String offerId;
  final String clientUid;
  final double price;
  final String notificationTitle;
  final String notificationBody;
  final String status; // pending, active, accepted, rejected
  final DateTime createdAt;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final DateTime? actionTakenAt;
  final DateTime? reminderSentAt;
  final DateTime? scheduleTime;

  Offer({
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
    this.reminderSentAt,
    this.scheduleTime,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      offerId: json['offerId'] as String,
      clientUid: json['clientUid'] as String,
      price: (json['price'] as num).toDouble(),
      notificationTitle: json['notificationTitle'] as String,
      notificationBody: json['notificationBody'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      activatedAt: json['activatedAt'] != null
          ? DateTime.parse(json['activatedAt'] as String)
          : null,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      actionTakenAt: json['actionTakenAt'] != null
          ? DateTime.parse(json['actionTakenAt'] as String)
          : null,
      reminderSentAt: json['reminderSentAt'] != null
          ? DateTime.parse(json['reminderSentAt'] as String)
          : null,
      scheduleTime: json['scheduleTime'] != null
          ? DateTime.parse(json['scheduleTime'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'offerId': offerId,
      'clientUid': clientUid,
      'price': price,
      'notificationTitle': notificationTitle,
      'notificationBody': notificationBody,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'activatedAt': activatedAt?.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'actionTakenAt': actionTakenAt?.toIso8601String(),
      'reminderSentAt': reminderSentAt?.toIso8601String(),
      'scheduleTime': scheduleTime?.toIso8601String(),
    };
  }

  Offer copyWith({
    String? offerId,
    String? clientUid,
    double? price,
    String? notificationTitle,
    String? notificationBody,
    String? status,
    DateTime? createdAt,
    DateTime? activatedAt,
    DateTime? expiresAt,
    DateTime? actionTakenAt,
    DateTime? reminderSentAt,
    DateTime? scheduleTime,
  }) {
    return Offer(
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
      reminderSentAt: reminderSentAt ?? this.reminderSentAt,
      scheduleTime: scheduleTime ?? this.scheduleTime,
    );
  }

  @override
  String toString() {
    return 'Offer{offerId: $offerId, clientUid: $clientUid, price: $price, status: $status, createdAt: $createdAt}';
  }
}
