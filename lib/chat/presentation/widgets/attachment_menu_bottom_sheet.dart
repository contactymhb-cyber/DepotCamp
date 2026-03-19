import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class AttachmentMenuBottomSheet extends StatelessWidget {
  final void Function(List<AttachmentItem> attachments)? onAttachmentsSelected;

  const AttachmentMenuBottomSheet({
    this.onAttachmentsSelected,
    super.key,
  });

  static Future<void> show(
    BuildContext context, {
    void Function(List<AttachmentItem> attachments)? onAttachmentsSelected,
  }) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) => AttachmentMenuBottomSheet(
        onAttachmentsSelected: onAttachmentsSelected,
      ),
    );

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20.r),
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 24.h,
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Drag handle
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              verticalSpace(20),

              // Title
              Text(
                "Envoyer un fichier",
                style: CustomTextStyles.font18MainBlueBold,
              ),

              verticalSpace(24),

              // Options
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  _AttachmentOption(
                    icon: Icons.image,
                    label: "Photo",
                    color: Colors.purple,
                    onTap: () async {
                      Navigator.pop(context);
                      final List<AttachmentItem>? attachments =
                          await context.read<HomeCubit>().pickImages();
                      if (attachments != null && attachments.isNotEmpty) {
                        onAttachmentsSelected?.call(attachments);
                      }
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.videocam,
                    label: "Vidéo",
                    color: Colors.red,
                    onTap: () async {
                      Navigator.pop(context);
                      final AttachmentItem? attachment =
                          await context.read<HomeCubit>().pickVideo();
                      if (attachment != null) {
                        onAttachmentsSelected?.call(<AttachmentItem>[attachment]);
                      }
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.insert_drive_file,
                    label: "Fichier",
                    color: Colors.blue,
                    onTap: () async {
                      Navigator.pop(context);
                      final AttachmentItem? attachment =
                          await context.read<HomeCubit>().pickFile();
                      if (attachment != null) {
                        onAttachmentsSelected?.call(<AttachmentItem>[attachment]);
                      }
                    },
                  ),
                ],
              ),

              verticalSpace(24),
            ],
          ),
        ),
      );
}

class _AttachmentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AttachmentOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 30.sp,
                color: color,
              ),
            ),
            verticalSpace(8),
            Text(
              label,
              style: CustomTextStyles.font14GreyMedium.copyWith(
                color: ColorsManager.darkGreyColor,
              ),
            ),
          ],
        ),
      );
}
