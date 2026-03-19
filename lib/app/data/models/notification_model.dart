import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.title,
    required super.message,
    required super.target,
    required super.successCount,
    required super.failureCount,
    required super.totalTargeted,
    required super.timestamp,
    super.chat,
    super.readByClient,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // Handle timestamp - can be String (from API) or Timestamp (from Firestore)
    DateTime timestamp;
    final dynamic timestampValue = json["timestamp"];
    if (timestampValue is Timestamp) {
      timestamp = timestampValue.toDate();
    } else if (timestampValue is String) {
      timestamp = DateTime.parse(timestampValue);
    } else {
      timestamp = DateTime.now();
    }

    return NotificationModel(
      id: json["id"].toString(),
      title: json["title"].toString(),
      message: json["message"].toString(),
      target: json["target"].toString(),
      successCount: json["successCount"] as int? ?? 0,
      failureCount: json["failureCount"] as int? ?? 0,
      totalTargeted: json["totalTargeted"] as int? ?? 0,
      timestamp: timestamp,
      chat: json["chat"] as bool? ?? false,
      readByClient: json["readByClient"] as bool? ?? false,
    );
  }
}
