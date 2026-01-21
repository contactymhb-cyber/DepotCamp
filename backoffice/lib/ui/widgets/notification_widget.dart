import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationWidget extends StatelessWidget {
  final String title;
  final String message;
  final String? clientEmail;
  final VoidCallback? onTap;

  const NotificationWidget({
    super.key,
    required this.title,
    required this.message,
    this.clientEmail,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      margin: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            SmartDialog.dismiss();
            onTap?.call();
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.message,
                        color: Colors.blue.shade600,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          if (clientEmail != null)
                            Text(
                              clientEmail!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        size: 20,
                        color: Colors.grey.shade400,
                      ),
                      onPressed: () => SmartDialog.dismiss(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NotificationHandler {
  static final AudioPlayer _audioPlayer = AudioPlayer();

  static void showNotification(RemoteMessage message) async {
    // Play notification sound
    try {
      await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }

    // Extract data
    String title = message.notification?.title ?? 'Nouveau message';
    String body = message.notification?.body ?? '';
    String? clientEmail = message.data['clientEmail'];
    String? chatId = message.data['chatId'];

    // Show beautiful notification
    SmartDialog.show(
      tag: 'notification',
      alignment: Alignment.bottomRight,
      maskColor: Colors.transparent,
      clickMaskDismiss: false,
      builder: (BuildContext context) => NotificationWidget(
        title: title,
        message: body,
        clientEmail: clientEmail,
        onTap: () {
          if (chatId != null) {
            debugPrint('Navigate to chat: $chatId');
          }
        },
      ),
    );

    // Auto dismiss after 5 seconds
    Future.delayed(const Duration(seconds: 10), () {
      SmartDialog.dismiss(tag: 'notification');
    });
  }
}
