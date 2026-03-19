import "package:cloud_firestore/cloud_firestore.dart";

class ChatMetadata {
  final String uid;
  final DateTime dateCreated;
  final String lastMessage;
  final DateTime lastMessageDate;
  final bool readByClient;
  final bool readBySupport;
  final int unreadCountForClient;
  final int unreadCountForSupport;

  const ChatMetadata({
    required this.uid,
    required this.dateCreated,
    required this.lastMessage,
    required this.lastMessageDate,
    required this.readByClient,
    required this.readBySupport,
    required this.unreadCountForClient,
    required this.unreadCountForSupport,
  });

  factory ChatMetadata.fromMap(Map<String, dynamic> data) => ChatMetadata(
      uid: data["uid"] ?? "",
      dateCreated: (data["dateCreated"] as Timestamp).toDate(),
      lastMessage: data["lastMessage"] ?? "",
      lastMessageDate: (data["lastMessageDate"] as Timestamp).toDate(),
      readByClient: data["readByClient"] ?? true,
      readBySupport: data["readBySupport"] ?? true,
      unreadCountForClient: data["unreadCountForClient"] ?? 0,
      unreadCountForSupport: data["unreadCountForSupport"] ?? 0,
    );

  @override
  String toString() => "ChatMetadata{uid: $uid, dateCreated: $dateCreated, lastMessage: $lastMessage, lastMessageDate: $lastMessageDate, readByClient: $readByClient, readBySupport: $readBySupport, unreadCountForClient: $unreadCountForClient, unreadCountForSupport: $unreadCountForSupport}";
}
