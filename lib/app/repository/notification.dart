class Notification {
  final String id;
  final String title;
  final String message;
  final String target;
  final int successCount;
  final int failureCount;
  final int totalTargeted;
  final DateTime timestamp;

  Notification({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.successCount,
    required this.failureCount,
    required this.totalTargeted,
    required this.timestamp,
  });

  Notification copyWith({
    String? id,
    String? title,
    String? message,
    String? target,
    int? successCount,
    int? failureCount,
    int? totalTargeted,
    DateTime? timestamp,
  }) {
    return Notification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      target: target ?? this.target,
      successCount: successCount ?? this.successCount,
      failureCount: failureCount ?? this.failureCount,
      totalTargeted: totalTargeted ?? this.totalTargeted,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'].toString(),
      title: json['title'].toString(),
      message: json['message'].toString(),
      target: json['target'].toString(),
      successCount: json['successCount'] as int? ?? 0,
      failureCount: json['failureCount'] as int? ?? 0,
      totalTargeted: json['totalTargeted'] as int? ?? 0,
      timestamp: DateTime.parse(json['timestamp'].toString()),
    );
  }

  @override
  String toString() {
    return 'Notification{id: $id, title: $title, message: $message, target: $target, successCount: $successCount, failureCount: $failureCount, totalTargeted: $totalTargeted, timestamp: $timestamp}';
  }
}
