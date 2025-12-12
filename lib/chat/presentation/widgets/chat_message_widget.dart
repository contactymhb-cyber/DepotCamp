import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/presentation/widgets/message_attachment_widget.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

class MessageWidget extends StatelessWidget {
  final ChatMessage message;

  const MessageWidget({required this.message, super.key});

  @override
  Widget build(BuildContext context) {
    final bool isClientMessage = message.isSenderClient;
    final bool hasAttachment = message.attachmentUrl != null;
    
    // Debug: Log message rendering
    debugPrint("🎨 Rendering message ID: ${message.id}, message.message: ${message.message}");
    debugPrint("🎨 hasAttachment: $hasAttachment, attachmentUrl: ${message.attachmentUrl}");
    debugPrint("🎨 message.type: ${message.type}, thumbnailUrl: ${message.thumbnailUrl}");

    return Align(
      alignment: isClientMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isClientMessage ? ColorsManager.chatGreenColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: isClientMessage
                ? const Radius.circular(12)
                : Radius.zero,
            bottomRight: isClientMessage
                ? Radius.zero
                : const Radius.circular(12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (!isClientMessage)
              Text(
                message.senderName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            const SizedBox(height: 2),
            
            // Show attachment if present
            if (hasAttachment)
              MessageAttachmentWidget(
                message: message,
                isClientMessage: isClientMessage,
              ),
            
            // Show text if no attachment OR there's text accompanying the attachment
            if (!hasAttachment && message.message.isNotEmpty)
              Text(
                message.message,
                style: TextStyle(
                  color: isClientMessage ? Colors.white : Colors.black87,
                  fontSize: 14,
                ),
              ),
            
            const SizedBox(height: 4),
            Text(
              DateFormat("HH:mm").format(message.timestamp),
              style: TextStyle(
                fontSize: 10,
                color: isClientMessage ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
