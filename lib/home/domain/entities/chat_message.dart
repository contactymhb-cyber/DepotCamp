import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

class ChatMessage {
  final String id;
  final String message;
  final String sender;
  final String senderName;
  final bool isSenderClient;
  final DateTime timestamp;
  final bool isReadByClient;
  final bool isReadBySupport;
  final String type;
  final String? attachmentUrl;
  final String? attachmentFileName;
  final int? attachmentFileSize;
  final String? thumbnailUrl;

  const ChatMessage({
    required this.id,
    required this.message,
    required this.sender,
    required this.senderName,
    required this.isSenderClient,
    required this.timestamp,
    required this.isReadByClient,
    required this.isReadBySupport,
    this.type = "text",
    this.attachmentUrl,
    this.attachmentFileName,
    this.attachmentFileSize,
    this.thumbnailUrl,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data()! as Map<String, dynamic>;
    
    // Debug: Print ALL fields in Firestore document
    debugPrint("🔍 Firestore Document ID: ${doc.id}");
    debugPrint("🔍 ALL Firestore fields: ${data.keys.toList()}");
    debugPrint("🔍 message: ${data["message"]}");
    debugPrint("🔍 type: ${data["type"]}");
    debugPrint("🔍 attachmentUrl: ${data["attachmentUrl"]}");
    debugPrint("🔍 attachmentFileName: ${data["attachmentFileName"]}");
    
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
    
    final ChatMessage chatMessage = ChatMessage(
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
    
    debugPrint("✅ Created ChatMessage - hasAttachment: ${chatMessage.attachmentUrl != null}, type: ${chatMessage.type}");
    
    return chatMessage;
  }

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

  @override
  String toString() => "ChatMessage{id: $id, message: $message, sender: $sender, senderName: $senderName, isSenderClient: $isSenderClient, timestamp: $timestamp, isReadByClient: $isReadByClient, isReadBySupport: $isReadBySupport, type: $type, attachmentUrl: $attachmentUrl, attachmentFileName: $attachmentFileName, attachmentFileSize: $attachmentFileSize, thumbnailUrl: $thumbnailUrl}";
}
