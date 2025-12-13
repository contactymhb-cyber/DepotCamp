import "package:cached_network_image/cached_network_image.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/domain/validators/attachment_validator.dart";
import "package:depotcamp/chat/presentation/screens/full_screen_media_viewer.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class MessageAttachmentWidget extends StatelessWidget {
  final ChatMessage message;
  final bool isClientMessage;

  const MessageAttachmentWidget({
    required this.message,
    required this.isClientMessage,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (message.attachmentUrl == null || message.attachmentUrl!.isEmpty) {
      debugPrint("⚠️ MessageAttachmentWidget - No attachment URL");
      return const SizedBox.shrink();
    }

    final String messageType = message.type.trim().toLowerCase();
    
    // Debug: Print message type to console
    debugPrint("📎 MessageAttachmentWidget - Type: '$messageType', URL: ${message.attachmentUrl}");

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (BuildContext context) => FullScreenMediaViewer(
              message: message,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Attachment preview with fallback for unknown types
          if (messageType == "image")
            _buildImageAttachment()
          else if (messageType == "video")
            _buildVideoAttachment()
          else if (messageType == "file")
            _buildFileAttachment()
          else
            // Fallback: Detect type from URL if type is unknown
            _buildFallbackAttachment(),

          // Caption (if present)
          if (message.message.isNotEmpty) ...<Widget>[
            verticalSpace(8),
            Text(
              message.message,
              style: TextStyle(
                color: isClientMessage ? Colors.white : Colors.black87,
                fontSize: 14.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFallbackAttachment() {
    // Try to detect type from URL
    final String urlLower = message.attachmentUrl!.toLowerCase();
    
    debugPrint("⚠️ Unknown attachment type: '${message.type}', detecting from URL");
    
    if (urlLower.contains(".jpg") ||
        urlLower.contains(".jpeg") ||
        urlLower.contains(".png") ||
        urlLower.contains(".gif") ||
        urlLower.contains(".webp")) {
      return _buildImageAttachment();
    } else if (urlLower.contains(".mp4") ||
        urlLower.contains(".mov") ||
        urlLower.contains(".avi") ||
        urlLower.contains(".webm")) {
      return _buildVideoAttachment();
    } else {
      // Default to file preview
      return _buildFileAttachment();
    }
  }

  Widget _buildImageAttachment() => ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 200.w,
            maxHeight: 300.h, // Maximum height to prevent extremely tall images
          ),
          child: CachedNetworkImage(
            imageUrl: message.attachmentUrl!,
            width: 200.w,
            fit: BoxFit.cover,
            // Set a fixed height to maintain consistent layout
            height: 200.h,
            placeholder: (BuildContext context, String url) => Container(
              width: 200.w,
              height: 200.h,
              color: Colors.grey.shade200,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
            errorWidget: (BuildContext context, String url, Object error) =>
                Container(
              width: 200.w,
              height: 200.h,
              color: Colors.grey.shade200,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 40.sp,
                  ),
                  verticalSpace(8),
                  Text(
                    "Erreur de chargement",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buildVideoAttachment() => Container(
        width: 200.w,
        height: 150.h,
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (message.thumbnailUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: CachedNetworkImage(
                  imageUrl: message.thumbnailUrl!,
                  width: 200.w,
                  height: 150.h,
                  fit: BoxFit.cover,
                  placeholder: (BuildContext context, String url) => Container(
                    color: Colors.grey.shade900,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  errorWidget:
                      (BuildContext context, String url, Object error) =>
                          Container(
                    color: Colors.grey.shade900,
                    child: const Icon(
                      Icons.videocam,
                      size: 60,
                      color: Colors.white54,
                    ),
                  ),
                ),
              )
            else
              const Icon(
                Icons.videocam,
                size: 60,
                color: Colors.white54,
              ),
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                size: 35,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );

  Widget _buildFileAttachment() => Container(
        width: 200.w,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isClientMessage
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isClientMessage
                ? Colors.white.withValues(alpha: 0.3)
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: ColorsManager.mainBlueColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.insert_drive_file,
                color: ColorsManager.mainBlueColor,
                size: 24.sp,
              ),
            ),
            horizontalSpace(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    message.attachmentFileName ?? "Fichier",
                    style: TextStyle(
                      color: isClientMessage ? Colors.white : Colors.black87,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (message.attachmentFileSize != null) ...<Widget>[
                    verticalSpace(4),
                    Text(
                      AttachmentValidator.getFileSizeString(
                        message.attachmentFileSize!,
                      ),
                      style: TextStyle(
                        color: isClientMessage
                            ? Colors.white.withValues(alpha: 0.7)
                            : Colors.grey.shade600,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            horizontalSpace(8),
            Icon(
              Icons.download,
              color: isClientMessage
                  ? Colors.white.withValues(alpha: 0.7)
                  : Colors.grey.shade600,
              size: 20.sp,
            ),
          ],
        ),
      );
}
