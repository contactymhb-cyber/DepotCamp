class ScheduledNotification {
  final String notificationId;
  final String clientUid;
  final String title;
  final String body;
  final String type; // lavage, photoshoot, vehicleOnline, newVisite
  final DateTime scheduleTime;
  final String status; // pending, sent, failed, cancelled
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? sentAt;

  ScheduledNotification({
    required this.notificationId,
    required this.clientUid,
    required this.title,
    required this.body,
    required this.type,
    required this.scheduleTime,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.sentAt,
  });

  factory ScheduledNotification.fromJson(Map<String, dynamic> json) {
    return ScheduledNotification(
      notificationId: json['notificationId'] as String,
      clientUid: json['clientUid'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: json['type'] as String,
      scheduleTime: json['scheduleTime'] != null
          ? DateTime.parse(json['scheduleTime'] as String)
          : DateTime.now(),
      status: json['status'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      sentAt: json['sentAt'] != null
          ? DateTime.parse(json['sentAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notificationId': notificationId,
      'clientUid': clientUid,
      'title': title,
      'body': body,
      'type': type,
      'scheduleTime': scheduleTime.toIso8601String(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'sentAt': sentAt?.toIso8601String(),
    };
  }

  ScheduledNotification copyWith({
    String? notificationId,
    String? clientUid,
    String? title,
    String? body,
    String? type,
    DateTime? scheduleTime,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? sentAt,
  }) {
    return ScheduledNotification(
      notificationId: notificationId ?? this.notificationId,
      clientUid: clientUid ?? this.clientUid,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      scheduleTime: scheduleTime ?? this.scheduleTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sentAt: sentAt ?? this.sentAt,
    );
  }

  @override
  String toString() {
    return 'ScheduledNotification{notificationId: $notificationId, clientUid: $clientUid, title: $title, type: $type, status: $status, scheduleTime: $scheduleTime}';
  }
}
