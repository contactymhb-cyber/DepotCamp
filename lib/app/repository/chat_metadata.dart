import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMetadata {
  final String uid;
  final DateTime dateCreated;
  final String lastMessage;
  final DateTime lastMessageDate;
  final bool read;
  final int unreadCount;

  ChatMetadata({
    required this.uid,
    required this.dateCreated,
    required this.lastMessage,
    required this.lastMessageDate,
    required this.read,
    required this.unreadCount,
  });

  factory ChatMetadata.fromMap(Map<String, dynamic> data) {
    return ChatMetadata(
      uid: data['uid'] ?? '',
      dateCreated: (data['dateCreated'] as Timestamp).toDate(),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageDate: (data['lastMessageDate'] as Timestamp).toDate(),
      read: data['read'] ?? true,
      unreadCount: data['unreadCount'] ?? 0,
    );
  }

  @override
  String toString() {
    return 'ChatMetadata{uid: $uid, dateCreated: $dateCreated, lastMessage: $lastMessage, lastMessageDate: $lastMessageDate, read: $read, unreadCount: $unreadCount}';
  }
}
