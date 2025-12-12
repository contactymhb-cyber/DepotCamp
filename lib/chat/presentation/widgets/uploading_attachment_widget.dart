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
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: ColorsManager.chatGreenColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12.r),
              topRight: Radius.circular(12.r),
              bottomLeft: Radius.circular(12.r),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Attachment preview with progress overlay
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // Preview
                  _buildAttachmentPreview(),

                  // Progress overlay
                  if (attachment.isUploading && attachment.errorMessage == null)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            CircularProgressIndicator(
                              value: attachment.uploadProgress,
                              backgroundColor: Colors.white.withValues(alpha: 0.3),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                              strokeWidth: 3,
                            ),
                            verticalSpace(8),
                            Text(
                              "${(attachment.uploadProgress * 100).toInt()}%",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Error overlay
                  if (attachment.errorMessage != null)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.error_outline,
                              color: Colors.white,
                              size: 32,
                            ),
                            verticalSpace(8),
                            Text(
                              "Échec",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              // Caption if present
              if (attachment.caption != null && attachment.caption!.isNotEmpty) ...<Widget>[
                verticalSpace(8),
                Text(
                  attachment.caption!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],

              verticalSpace(4),

              // Status text and cancel button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      attachment.errorMessage ??
                          (attachment.isUploading ? "Envoi..." : "En attente..."),
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: attachment.errorMessage != null
                            ? Colors.red.shade100
                            : Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (attachment.isUploading && attachment.errorMessage == null)
                    GestureDetector(
                      onTap: () {
                        context
                            .read<HomeCubit>()
                            .cancelAttachmentUpload(attachment.id);
                      },
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          "Annuler",
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _buildAttachmentPreview() {
    switch (attachment.type) {
      case AttachmentType.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Image.file(
            File(attachment.localPath),
            width: 200.w,
            fit: BoxFit.cover,
          ),
        );
      case AttachmentType.video:
        return Container(
          width: 200.w,
          height: 150.h,
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: const Center(
            child: Icon(
              Icons.videocam,
              size: 60,
              color: Colors.white54,
            ),
          ),
        );
      case AttachmentType.file:
        return Container(
          width: 200.w,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: ColorsManager.mainBlueColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.insert_drive_file,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      attachment.fileName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    verticalSpace(4),
                    Text(
                      AttachmentValidator.getFileSizeString(attachment.fileSize),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}
