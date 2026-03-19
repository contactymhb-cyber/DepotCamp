import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/presentation/widgets/message_attachment_widget.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:flutter/material.dart";

/// Configuration for chat bubble appearance
///
/// Adjust these values to fine-tune the bubble shape and tail appearance
class ChatBubbleConfig {
  /// Corner radius for the bubble (default: 20.0)
  static const double cornerRadius = 24.0;

  /// Width of the tail base (default: 16.0)
  static const double tailWidth = 12.0;

  /// Height of the tail (default: 14.0)
  static const double tailHeight = 32.0;

  /// Distance from bottom where tail starts (default: 8.0)
  /// Increase to move tail higher, decrease to move it lower
  static const double tailStartOffset = 8.0;

  /// How far the tail tip extends outward (default: 10.0)
  /// Increase for longer tail, decrease for shorter tail
  static const double tailTipOffset = 10.0;

  /// Controls smoothness of tail curves (default: 0.6)
  /// Range: 0.0 (sharp) to 1.0 (very smooth)
  static const double tailCurveIntensity = 0.6;

  /// Padding inside the bubble
  static const EdgeInsets bubblePadding = EdgeInsets.only(
    left: 16,
    right: 16,
    bottom: 16,
    top: 8,
  );
}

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
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: CustomPaint(
          painter: ChatBubblePainter(
            color: isClientMessage
                ? ColorsManager.chatBlueColor
                : const Color(0xFFE6E5EB), // #E6E5EB for support messages
            isClient: isClientMessage,
            cornerRadius: ChatBubbleConfig.cornerRadius,
            tailWidth: ChatBubbleConfig.tailWidth,
            tailHeight: ChatBubbleConfig.tailHeight,
            tailStartOffset: ChatBubbleConfig.tailStartOffset,
            tailTipOffset: ChatBubbleConfig.tailTipOffset,
            tailCurveIntensity: ChatBubbleConfig.tailCurveIntensity,
          ),
          child: Container(
            padding: ChatBubbleConfig.bubblePadding,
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
                          : const Color(
                              0xFF767676,
                            ), // #767676 for support messages
                      fontSize: 14,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter for chat bubble with tail
///
/// Configurable parameters allow fine-tuning of the bubble appearance
class ChatBubblePainter extends CustomPainter {
  final Color color;
  final bool isClient;

  // Configurable parameters with default values
  final double cornerRadius;
  final double tailWidth;
  final double tailHeight;
  final double tailStartOffset; // Distance from bottom where tail starts
  final double tailTipOffset; // How far the tail extends outward
  final double
  tailCurveIntensity; // Controls smoothness of tail curves (0.0-1.0)

  ChatBubblePainter({
    required this.color,
    required this.isClient,
    this.cornerRadius = 20.0,
    this.tailWidth = 16.0,
    this.tailHeight = 14.0,
    this.tailStartOffset = 8.0,
    this.tailTipOffset = 10.0,
    this.tailCurveIntensity = 0.6,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path path = Path();

    if (isClient) {
      // Calculate tail control points
      final double tailStart = size.height - tailStartOffset - tailHeight;
      final double tailMid = size.height - tailStartOffset - (tailHeight / 2);
      final double tailBottom = size.height - tailStartOffset;

      // Top-left corner
      path.moveTo(cornerRadius, 0);

      // Top edge
      path.lineTo(size.width - cornerRadius, 0);

      // Top-right corner (smooth curve)
      path.quadraticBezierTo(size.width, 0, size.width, cornerRadius);

      // Right edge until tail starts
      path.lineTo(size.width, tailStart - 32);

      // Curve smoothly into tail (upper transition)
      path.quadraticBezierTo(
        size.width,
        tailStart + (tailHeight * 0.3 * tailCurveIntensity) - 24,
        size.width,
        tailStart + (tailHeight * 0.2) + 10,
      );

      // Outer curve of tail (creates the pointy tip)
      path.quadraticBezierTo(
        size.width - 2,
        tailMid,
        size.width + tailTipOffset - 4,
        tailBottom - 6,
      );

      // Tail tip point
      path.quadraticBezierTo(
        size.width + tailTipOffset - 1,
        tailBottom - 1,
        size.width + tailTipOffset + 3,
        tailBottom + 1,
      );

      // Return from tip (inner curve of tail)
      path.quadraticBezierTo(
        size.width + tailTipOffset - 10,
        tailBottom - 5,
        size.width - (tailWidth * 0.3),
        tailBottom - 5,
      );

      // Complete tail return and transition to bottom edge
      path.quadraticBezierTo(
        size.width - tailWidth + 10,
        tailBottom - 3,
        size.width - tailWidth - 2,
        tailBottom,
      );

      // Bottom edge
      path.lineTo(cornerRadius, tailBottom);

      // Bottom-left corner (smooth curve)
      path.quadraticBezierTo(0, tailBottom, 0, tailBottom - cornerRadius);

      // Left edge
      path.lineTo(0, cornerRadius);

      // Top-left corner (smooth curve)
      path.quadraticBezierTo(0, 0, cornerRadius, 0);
    } else {
      // SUPPORT MESSAGE - Tail on the LEFT side (mirrored)
      // Calculate tail control points
      final double tailStart = size.height - tailStartOffset - tailHeight;
      final double tailMid = size.height - tailStartOffset - (tailHeight / 2);
      final double tailBottom = size.height - tailStartOffset;

      // Top-right corner
      path.moveTo(size.width - cornerRadius, 0);

      // Top edge (going left)
      path.lineTo(cornerRadius, 0);

      // Top-left corner (smooth curve)
      path.quadraticBezierTo(0, 0, 0, cornerRadius);

      // Left edge until tail starts
      path.lineTo(0, tailStart - 32);

      // Curve smoothly into tail (upper transition)
      path.quadraticBezierTo(
        0,
        tailStart + (tailHeight * 0.3 * tailCurveIntensity) - 24,
        0,
        tailStart + (tailHeight * 0.2) + 10,
      );

      // Outer curve of tail (creates the pointy tip)
      path.quadraticBezierTo(
        0,
        tailMid - 2,
        -tailTipOffset + 4,
        tailBottom - 6,
      );

      // Tail tip point
      path.quadraticBezierTo(
        -tailTipOffset + 1,
        tailBottom - 1,
        -tailTipOffset - 3,
        tailBottom + 1,
      );

      // Return from tip (inner curve of tail)
      path.quadraticBezierTo(
        -tailTipOffset + 10,
        tailBottom - 5,
        tailWidth * 0.3,
        tailBottom - 5,
      );

      // Complete tail return and transition to bottom edge
      path.quadraticBezierTo(
        tailWidth - 10,
        tailBottom - 3,
        tailWidth + 2,
        tailBottom,
      );

      // Bottom edge (going right)
      path.lineTo(size.width - cornerRadius, tailBottom);

      // Bottom-right corner (smooth curve)
      path.quadraticBezierTo(
        size.width,
        tailBottom,
        size.width,
        tailBottom - cornerRadius,
      );

      // Right edge
      path.lineTo(size.width, cornerRadius);

      // Top-right corner (smooth curve)
      path.quadraticBezierTo(size.width, 0, size.width - cornerRadius, 0);
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    if (oldDelegate is ChatBubblePainter) {
      return color != oldDelegate.color ||
          isClient != oldDelegate.isClient ||
          cornerRadius != oldDelegate.cornerRadius ||
          tailWidth != oldDelegate.tailWidth ||
          tailHeight != oldDelegate.tailHeight ||
          tailStartOffset != oldDelegate.tailStartOffset ||
          tailTipOffset != oldDelegate.tailTipOffset ||
          tailCurveIntensity != oldDelegate.tailCurveIntensity;
    }
    return true;
  }
}
