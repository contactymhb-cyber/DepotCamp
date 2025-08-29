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
  final String type;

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
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      message: data['message'] ?? '',
      sender: data['sender'] ?? '',
      senderName: data['senderName'] ?? 'Support',
      isSenderClient: data['isSenderClient'] ?? false,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isReadByClient: data['isReadByClient'] ?? false,
      isReadBySupport: data['isReadBySupport'] ?? false,
      type: data['type'] ?? 'text',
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
    };
  }

  @override
  String toString() {
    return 'ChatMessage{id: $id, message: $message, sender: $sender, senderName: $senderName, isSenderClient: $isSenderClient, timestamp: $timestamp, isReadByClient: $isReadByClient, isReadBySupport: $isReadBySupport, type: $type}';
  }
}