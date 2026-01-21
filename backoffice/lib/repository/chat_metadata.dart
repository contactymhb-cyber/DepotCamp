import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMetadata {
  final String uid;
  final DateTime dateCreated;
  final String lastMessage;
  final DateTime lastMessageDate;
  final bool readByClient;
  final bool readBySupport;
  final int unreadCountForClient;
  final int unreadCountForSupport;

  ChatMetadata({
    required this.uid,
    required this.dateCreated,
    required this.lastMessage,
    required this.lastMessageDate,
    required this.readByClient,
    required this.readBySupport,
    required this.unreadCountForClient,
    required this.unreadCountForSupport,
  });

  factory ChatMetadata.fromMap(Map<String, dynamic> data) {
    // Handle timestamps safely for web
    DateTime safeTimestamp(dynamic value, {DateTime? fallback}) {
      if (value == null) return fallback ?? DateTime.now();
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return fallback ?? DateTime.now();
    }

    return ChatMetadata(
      uid: data['uid'] ?? '',
      dateCreated: safeTimestamp(data['dateCreated']),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageDate: safeTimestamp(data['lastMessageDate']),
      readByClient: data['readByClient'] ?? true,
      readBySupport: data['readBySupport'] ?? true,
      unreadCountForClient: data['unreadCountForClient'] ?? 0,
      unreadCountForSupport: data['unreadCountForSupport'] ?? 0,
    );
  }

  @override
  String toString() {
    return 'ChatMetadata{uid: $uid, dateCreated: $dateCreated, lastMessage: $lastMessage, lastMessageDate: $lastMessageDate, readByClient: $readByClient, readBySupport: $readBySupport, unreadCountForClient: $unreadCountForClient, unreadCountForSupport: $unreadCountForSupport}';
  }
}