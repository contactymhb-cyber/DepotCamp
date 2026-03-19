import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";

class ChatMetadataModel extends ChatMetadata {
  const ChatMetadataModel({
    required super.uid,
    required super.dateCreated,
    required super.lastMessage,
    required super.lastMessageDate,
    required super.readByClient,
    required super.readBySupport,
    required super.unreadCountForClient,
    required super.unreadCountForSupport,
  });

  factory ChatMetadataModel.fromMap(Map<String, dynamic> data) => ChatMetadataModel(
      uid: data["uid"] ?? "",
      dateCreated: (data["dateCreated"] as Timestamp).toDate(),
      lastMessage: data["lastMessage"] ?? "",
      lastMessageDate: (data["lastMessageDate"] as Timestamp).toDate(),
      readByClient: data["readByClient"] ?? true,
      readBySupport: data["readBySupport"] ?? true,
      unreadCountForClient: data["unreadCountForClient"] ?? 0,
      unreadCountForSupport: data["unreadCountForSupport"] ?? 0,
    );
}
