import 'package:depotcamp_backoffice/repository/chat_message.dart';
import 'package:depotcamp_backoffice/ui/widgets/message_attachment_widget.dart';
import 'package:flutter/material.dart';
import "package:intl/intl.dart";

class MessageWidget extends StatelessWidget {
  final ChatMessage message;

  const MessageWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isClientMessage = !message.isSenderClient;

    return Align(
      alignment: isClientMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isClientMessage ? Colors.blue : Colors.grey[300],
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
          children: [
            if (!isClientMessage)
              Text(
                message.senderName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            if (!isClientMessage) const SizedBox(height: 2),
            
            // Show attachment if present, otherwise show text message
            if (message.hasAttachment)
              MessageAttachmentWidget(
                message: message,
                isClientMessage: isClientMessage,
              )
            else
              Text(
                message.message,
                style: TextStyle(
                  color: isClientMessage ? Colors.white : Colors.black87,
                  fontSize: 14,
                ),
              ),
            
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm').format(message.timestamp),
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
