enum NotificationStatus {
  pending,
  sent,
  failed,
  cancelled;

  String get value {
    switch (this) {
      case NotificationStatus.pending:
        return "pending";
      case NotificationStatus.sent:
        return "sent";
      case NotificationStatus.failed:
        return "failed";
      case NotificationStatus.cancelled:
        return "cancelled";
    }
  }
}

extension NotificationStatusStringExtensions on String {
  NotificationStatus get toNotificationStatus {
    switch (toLowerCase()) {
      case "pending":
        return NotificationStatus.pending;
      case "sent":
        return NotificationStatus.sent;
      case "failed":
        return NotificationStatus.failed;
      case "cancelled":
        return NotificationStatus.cancelled;
      default:
        throw Exception("Invalid notification status: $this");
    }
  }
}
