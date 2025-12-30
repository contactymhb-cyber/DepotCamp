import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/presentation/widgets/message_attachment_widget.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:flutter/material.dart";

class MessageWidget extends StatelessWidget {
  final ChatMessage message;

  const MessageWidget({required this.message, super.key});

  @override
  Widget build(BuildContext context) {
    final bool isClientMessage = message.isSenderClient;
    final bool hasAttachment = message.attachmentUrl != null;
    
    return Align(
      alignment: isClientMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isClientMessage
              ? ColorsManager.chatBlueColor
              : const Color(0xFFE6E5EB), // #E6E5EB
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
                  color: isClientMessage
                      ? Colors.white
                      : const Color(0xFF767676), // #767676
                  fontSize: 14,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
