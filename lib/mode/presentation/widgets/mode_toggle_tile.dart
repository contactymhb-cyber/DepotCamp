import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class ModeToggleTile extends StatelessWidget {
  const ModeToggleTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
    super.key,
    this.isUpdating = false,
    this.activeColor = ColorsManager.mainGreenColor,
  });

  final String icon;
  final String title;
  final String description;
  final bool value;
  final Function(bool) onChanged;
  final bool isUpdating;
  final Color activeColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.15),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Icon
            Image.asset(icon, width: 100.w, height: 100.w),

            horizontalSpace(12),

            // Title + Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          style: CustomTextStyles.font14GreyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: ColorsManager.darkGreyColor,
                            fontSize: 18.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isUpdating)
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color:
                                ColorsManager.mainGreenColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                ColorsManager.mainGreenColor,
                              ),
                            ),
                          ),
                        )
                      else
                        Switch(
                          value: value,
                          onChanged: onChanged,
                          activeThumbColor: Colors.white,
                          inactiveThumbColor: Colors.white,
                          activeTrackColor: activeColor,
                          inactiveTrackColor:
                              ColorsManager.greyColor.withValues(alpha: 0.3),
                          trackOutlineColor: WidgetStateProperty.all(
                            Colors.transparent,
                          ),
                          thumbIcon:
                              WidgetStateProperty.resolveWith<Icon?>((
                            Set<WidgetState> states,
                          ) {
                            if (states.contains(WidgetState.selected)) {
                              return const Icon(
                                Icons.check,
                                color: ColorsManager.mainGreenColor,
                              );
                            }
                            return const Icon(
                              Icons.close,
                              color: ColorsManager.greyColor,
                            );
                          }),
                        ),
                    ],
                  ),
                  Text(description, style: CustomTextStyles.font14GreyRegular),
                ],
              ),
            ),
          ],
        ),
      );
}
