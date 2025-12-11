import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.message,
    required super.sender,
    required super.senderName,
    required super.isSenderClient,
    required super.timestamp,
    required super.isReadByClient,
    required super.isReadBySupport,
    super.type = "text",
  });

  factory ChatMessageModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data()! as Map<String, dynamic>;
    return ChatMessageModel(
      id: doc.id,
      message: data["message"] ?? "",
      sender: data["sender"] ?? "",
      senderName: data["senderName"] ?? "Support",
      isSenderClient: data["isSenderClient"] ?? false,
      timestamp: (data["timestamp"] as Timestamp).toDate(),
      isReadByClient: data["isReadByClient"] ?? false,
      isReadBySupport: data["isReadBySupport"] ?? false,
      type: data["type"] ?? "text",
    );
  }

  @override
  Map<String, dynamic> toMap() => <String, dynamic>{
      "message": message,
      "sender": sender,
      "senderName": senderName,
      "isSenderClient": isSenderClient,
      "timestamp": Timestamp.fromDate(timestamp),
      "isReadByClient": isReadByClient,
      "isReadBySupport": isReadBySupport,
      "type": type,
    };
}
