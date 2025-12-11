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
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
      id: json["id"].toString(),
      title: json["title"].toString(),
      message: json["message"].toString(),
      target: json["target"].toString(),
      successCount: json["successCount"] as int? ?? 0,
      failureCount: json["failureCount"] as int? ?? 0,
      totalTargeted: json["totalTargeted"] as int? ?? 0,
      timestamp: DateTime.parse(json["timestamp"].toString()),
    );
}
