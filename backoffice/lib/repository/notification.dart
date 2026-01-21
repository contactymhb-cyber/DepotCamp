import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationTarget { enVente, vendu, all }

extension GroupNotificationTargetExtension on NotificationTarget {
  String get value => switch (this) {
    NotificationTarget.enVente => "enVente",
    NotificationTarget.vendu => "vendu",
    NotificationTarget.all => "all",
  };
}

class Notification {
  final String id;
  final String title;
  final String message;
  final String target;
  final DateTime timestamp;
  final String? client;

  Notification({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.timestamp,
    this.client,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      target: json['target'] ?? '',
      client: json['client'],
      timestamp: _parseTimestamp(json['timestamp']),
    );
  }

  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    } else if (timestamp is Map) {
      return DateTime.fromMillisecondsSinceEpoch(
          timestamp['seconds'] * 1000 +
              timestamp['nanoseconds'] ~/ 1000000
      );
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'target': target,
      'client': client,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Notification{id: $id, title: $title, message: $message, target: $target, timestamp: $timestamp, client: $client}';
  }
}
