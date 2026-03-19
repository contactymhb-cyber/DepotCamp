import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class NotificationsEmptyWidget extends StatelessWidget {
  const NotificationsEmptyWidget({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 40.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.notifications_off_outlined,
                size: 72.sp,
                color: ColorsManager.greyColor.withValues(alpha: 0.4),
              ),
              verticalSpace(16),
              Text(
                "Aucune notification",
                style: CustomTextStyles.font18MainBlueBold.copyWith(
                  color: ColorsManager.darkGreyColor,
                ),
              ),
              verticalSpace(8),
              Text(
                "Vous serez notifié dès qu'il y aura de nouvelles informations importantes.",
                style: CustomTextStyles.font14GreyRegular.copyWith(
                  color: ColorsManager.greyColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}
