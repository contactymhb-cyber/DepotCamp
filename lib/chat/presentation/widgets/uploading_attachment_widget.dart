import "dart:io";

import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:depotcamp/chat/domain/validators/attachment_validator.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class UploadingAttachmentWidget extends StatelessWidget {
  final AttachmentItem attachment;

  const UploadingAttachmentWidget({
    required this.attachment,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerRight,
        child: IntrinsicWidth(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            padding: EdgeInsets.all(14.w),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
              minWidth: 200.w,
            ),
            decoration: BoxDecoration(
              color: ColorsManager.chatBlueColor.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Top row: Icon, filename, circular progress, cancel
                Row(
                  children: <Widget>[
                    // Icon/Thumbnail
                    _buildIcon(),
                    horizontalSpace(12),

                    // Filename
                    Expanded(
                      child: Text(
                        attachment.fileName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    horizontalSpace(12),

                    // Circular progress with percentage
                    if (attachment.isUploading && attachment.errorMessage == null)
                      SizedBox(
                        width: 50.w,
                        height: 50.w,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            // Circular progress
                            SizedBox(
                              width: 50.w,
                              height: 50.w,
                              child: CircularProgressIndicator(
                                value: attachment.uploadProgress,
                                backgroundColor: Colors.white.withValues(alpha: 0.3),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                                strokeWidth: 3,
                              ),
                            ),
                            // Percentage text
                            Text(
                              "${(attachment.uploadProgress * 100).toInt()}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Cancel button
                    if (attachment.isUploading && attachment.errorMessage == null) ...<Widget>[
                      horizontalSpace(8),
                      GestureDetector(
                        onTap: () {
                          context
                              .read<HomeCubit>()
                              .cancelAttachmentUpload(attachment.id);
                        },
                        child: Container(
                          width: 28.w,
                          height: 28.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18.sp,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                verticalSpace(10),

                // Progress bar
                if (attachment.isUploading && attachment.errorMessage == null) ...<Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: LinearProgressIndicator(
                      value: attachment.uploadProgress,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                      minHeight: 6.h,
                    ),
                  ),
                  verticalSpace(8),

                  // Progress percentage and file size
                  Text(
                    "${(attachment.uploadProgress * 100).toInt()}% • ${AttachmentValidator.getFileSizeString(attachment.fileSize)}",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13.sp,
                    ),
                  ),
                  verticalSpace(8),

                  // Status text with clock icon
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.access_time,
                        size: 14.sp,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      horizontalSpace(6),
                      Text(
                        "En cours d'envoi",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ] else if (attachment.errorMessage != null) ...<Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.error_outline,
                        color: Colors.red.shade200,
                        size: 16.sp,
                      ),
                      horizontalSpace(6),
                      Expanded(
                        child: Text(
                          "Échec de l'envoi",
                          style: TextStyle(
                            color: Colors.red.shade200,
                            fontSize: 13.sp,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                // Caption if present
                if (attachment.caption != null && attachment.caption!.isNotEmpty) ...<Widget>[
                  verticalSpace(10),
                  Text(
                    attachment.caption!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );

  Widget _buildIcon() {
    switch (attachment.type) {
      case AttachmentType.image:
        // For images, show a small thumbnail
        return ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: Image.file(
            File(attachment.localPath),
            width: 42.w,
            height: 42.w,
            fit: BoxFit.cover,
          ),
        );
      case AttachmentType.video:
        // Video icon in a rounded container
        return Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Icon(
            Icons.videocam,
            size: 24.sp,
            color: Colors.white,
          ),
        );
      case AttachmentType.file:
        // File icon in a rounded container
        return Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Icon(
            Icons.description,
            size: 24.sp,
            color: Colors.white,
          ),
        );
    }
  }
}
