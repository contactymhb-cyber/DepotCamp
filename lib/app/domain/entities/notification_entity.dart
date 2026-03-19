class NotificationEntity {
  final String id;
  final String title;
  final String message;
  final String target;
  final int successCount;
  final int failureCount;
  final int totalTargeted;
  final DateTime timestamp;
  final bool chat;
  final bool readByClient;

  const NotificationEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.successCount,
    required this.failureCount,
    required this.totalTargeted,
    required this.timestamp,
    this.chat = false,
    this.readByClient = false,
  });

  NotificationEntity copyWith({
    String? id,
    String? title,
    String? message,
    String? target,
    int? successCount,
    int? failureCount,
    int? totalTargeted,
    DateTime? timestamp,
    bool? chat,
    bool? readByClient,
  }) => NotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      target: target ?? this.target,
      successCount: successCount ?? this.successCount,
      failureCount: failureCount ?? this.failureCount,
      totalTargeted: totalTargeted ?? this.totalTargeted,
      timestamp: timestamp ?? this.timestamp,
      chat: chat ?? this.chat,
      readByClient: readByClient ?? this.readByClient,
    );

  @override
  String toString() => "NotificationEntity{id: $id, title: $title, message: $message, target: $target, successCount: $successCount, failureCount: $failureCount, totalTargeted: $totalTargeted, timestamp: $timestamp, chat: $chat, readByClient: $readByClient}";
}
