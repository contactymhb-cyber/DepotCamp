import "package:depotcamp/scheduled_notifications/domain/entities/notification_status.dart";
import "package:depotcamp/scheduled_notifications/domain/entities/notification_type.dart";

class ScheduledNotification {
  final String notificationId;
  final String clientUid;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime scheduleTime;
  final NotificationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? sentAt;

  const ScheduledNotification({
    required this.notificationId,
    required this.clientUid,
    required this.title,
    required this.body,
    required this.type,
    required this.scheduleTime,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.sentAt,
  });

  ScheduledNotification copyWith({
    String? notificationId,
    String? clientUid,
    String? title,
    String? body,
    NotificationType? type,
    DateTime? scheduleTime,
    NotificationStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? sentAt,
  }) =>
      ScheduledNotification(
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

  @override
  String toString() =>
      "ScheduledNotification{notificationId: $notificationId, type: $type, status: $status, scheduleTime: $scheduleTime}";
}
