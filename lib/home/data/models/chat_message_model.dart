import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:flutter/foundation.dart";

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
    super.attachmentUrl,
    super.attachmentFileName,
    super.attachmentFileSize,
    super.thumbnailUrl,
  });

  factory ChatMessageModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data()! as Map<String, dynamic>;
    
    // Debug: Print ALL fields in Firestore document
    debugPrint("🔍 ChatMessageModel - Document ID: ${doc.id}");
    debugPrint("🔍 ChatMessageModel - ALL fields: ${data.keys.toList()}");
    debugPrint("🔍 ChatMessageModel - attachmentUrl: ${data["attachmentUrl"]}");
    debugPrint("🔍 ChatMessageModel - type: ${data["type"]}");
    
    final String? attachmentUrl = data["attachmentUrl"] as String?;
    
    // Infer type from attachmentUrl if type is missing or set to "text"
    String messageType = data["type"] ?? "text";
    if (attachmentUrl != null && messageType == "text") {
      // Smart type detection for old messages without type field
      final String urlLower = attachmentUrl.toLowerCase();
      if (urlLower.contains(".jpg") ||
          urlLower.contains(".jpeg") ||
          urlLower.contains(".png") ||
          urlLower.contains(".gif") ||
          urlLower.contains(".webp")) {
        messageType = "image";
      } else if (urlLower.contains(".mp4") ||
          urlLower.contains(".mov") ||
          urlLower.contains(".avi") ||
          urlLower.contains(".webm")) {
        messageType = "video";
      } else if (attachmentUrl.isNotEmpty) {
        messageType = "file";
      }
    }
    
    final ChatMessageModel model = ChatMessageModel(
      id: doc.id,
      message: data["message"] ?? "",
      sender: data["sender"] ?? "",
      senderName: data["senderName"] ?? "Support",
      isSenderClient: data["isSenderClient"] ?? false,
      timestamp: (data["timestamp"] as Timestamp).toDate(),
      isReadByClient: data["isReadByClient"] ?? false,
      isReadBySupport: data["isReadBySupport"] ?? false,
      type: messageType,
      attachmentUrl: attachmentUrl,
      attachmentFileName: data["attachmentFileName"] as String?,
      attachmentFileSize: data["attachmentFileSize"] as int?,
      thumbnailUrl: data["thumbnailUrl"] as String?,
    );
    
    debugPrint("✅ ChatMessageModel created - hasAttachment: ${model.attachmentUrl != null}, type: ${model.type}");
    
    return model;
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
      if (attachmentUrl != null) "attachmentUrl": attachmentUrl,
      if (attachmentFileName != null) "attachmentFileName": attachmentFileName,
      if (attachmentFileSize != null) "attachmentFileSize": attachmentFileSize,
      if (thumbnailUrl != null) "thumbnailUrl": thumbnailUrl,
    };
}
