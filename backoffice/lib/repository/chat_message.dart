import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String message;
  final String sender;
  final String senderName;
  final bool isSenderClient;
  final DateTime timestamp;
  final bool isReadByClient;
  final bool isReadBySupport;
  final String type; // "text", "image", "video", "file"
  final String? attachmentUrl;
  final String? attachmentFileName;
  final int? attachmentFileSize;
  final String? thumbnailUrl; // For videos

  ChatMessage({
    required this.id,
    required this.message,
    required this.sender,
    required this.senderName,
    required this.isSenderClient,
    required this.timestamp,
    required this.isReadByClient,
    required this.isReadBySupport,
    this.type = 'text',
    this.attachmentUrl,
    this.attachmentFileName,
    this.attachmentFileSize,
    this.thumbnailUrl,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Handle timestamp safely for web
    DateTime timestamp;
    if (data['timestamp'] != null) {
      if (data['timestamp'] is Timestamp) {
        timestamp = (data['timestamp'] as Timestamp).toDate();
      } else {
        timestamp = DateTime.now();
      }
    } else {
      timestamp = DateTime.now();
    }

    return ChatMessage(
      id: doc.id,
      message: data['message'] ?? '',
      sender: data['sender'] ?? '',
      senderName: data['senderName'] ?? 'Support',
      isSenderClient: data['isSenderClient'] ?? false,
      timestamp: timestamp,
      isReadByClient: data['isReadByClient'] ?? true,
      isReadBySupport: data['isReadBySupport'] ?? true,
      type: data['type'] ?? 'text',
      attachmentUrl: data['attachmentUrl'] as String?,
      attachmentFileName: data['attachmentFileName'] as String?,
      attachmentFileSize: data['attachmentFileSize'] as int?,
      thumbnailUrl: data['thumbnailUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'sender': sender,
      'senderName': senderName,
      'isSenderClient': isSenderClient,
      'timestamp': Timestamp.fromDate(timestamp),
      'isReadByClient': isReadByClient,
      'isReadBySupport': isReadBySupport,
      'type': type,
      'attachmentUrl': attachmentUrl,
      'attachmentFileName': attachmentFileName,
      'attachmentFileSize': attachmentFileSize,
      'thumbnailUrl': thumbnailUrl,
    };
  }
  
  String get formattedFileSize {
    if (attachmentFileSize == null) return '';
    final size = attachmentFileSize!;
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    }
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  
  bool get hasAttachment => attachmentUrl != null && attachmentUrl!.isNotEmpty;

  @override
  String toString() {
    return 'ChatMessage{id: $id, message: $message, sender: $sender, senderName: $senderName, isSenderClient: $isSenderClient, timestamp: $timestamp, isReadByClient: $isReadByClient, isReadBySupport: $isReadBySupport, type: $type, attachmentUrl: $attachmentUrl, attachmentFileName: $attachmentFileName, attachmentFileSize: $attachmentFileSize, thumbnailUrl: $thumbnailUrl}';
  }
}