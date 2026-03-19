import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/mode/presentation/widgets/custom_toggle_switch.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class ModeToggleTile extends StatelessWidget {
  const ModeToggleTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    this.subDescription,
    required this.onChanged,
    super.key,
    this.isUpdating = false,
    this.activeColor = ColorsManager.mainGreenColor,
  });

  final String icon;
  final String title;
  final String description;
  final String? subDescription;
  final bool value;
  final Function(bool) onChanged;
  final bool isUpdating;
  final Color activeColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(vertical: 14.w),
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
        SizedBox(
          width: 100.w,
          height: 100.w,
          child: Padding(
            padding: EdgeInsets.all(icon.endsWith("/padlock.png") ? 12 : 0),
            child: Center(child: Image.asset(icon, fit: BoxFit.contain)),
          ),
        ),

        horizontalSpace(12),

        // Title + Description
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  if (isUpdating)
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: ColorsManager.mainGreenColor.withValues(
                          alpha: 0.1,
                        ),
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
                    CustomToggleSwitch(
                      value: value,
                      onChanged: onChanged,
                      activeColor: activeColor,
                    ),
                  const SizedBox(width: 12),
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
                ],
              ),
              Text(description, style: CustomTextStyles.font14GreyRegular),
              if (subDescription != null)
                Text(
                  subDescription!,
                  style: CustomTextStyles.font14GreyRegular,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
