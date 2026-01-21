import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depotcamp_backoffice/repository/chat_metadata.dart';
import 'package:equatable/equatable.dart';

import 'chat_message.dart';

class ChatConversation extends Equatable {
  final ChatMetadata metadata;
  final List<ChatMessage> messages;

  const ChatConversation({required this.metadata, required this.messages});

  factory ChatConversation.fromFirestore({
    required DocumentSnapshot metadataDoc,
    required QuerySnapshot messagesCollection,
  }) {
    // Ensure data exists before processing
    final data = metadataDoc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Chat metadata is null');
    }

    return ChatConversation(
      metadata: ChatMetadata.fromMap({...data, 'uid': metadataDoc.id}),
      messages: messagesCollection.docs
          .map((e) => ChatMessage.fromFirestore(e))
          .toList(),
    );
  }

  @override
  String toString() {
    return 'ChatConversation{metadata: $metadata, messages: $messages}';
  }

  @override
  List<Object?> get props => [metadata, messages];
}
