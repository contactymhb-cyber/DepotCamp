import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class PlateItemWidget extends StatelessWidget {
  const PlateItemWidget({
    required this.plateValue,
    required this.onTap,
    super.key,
  });

  final String plateValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60.h,
          decoration: BoxDecoration(
            color: ColorsManager.greyColor.withValues(alpha: 0.07),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.8),
              width: 2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 40.w,
                height: 60.h,
                color: const Color(0xFF002DB9),
                alignment: Alignment.center,
                child: Image.asset(
                  "assets/icons/eu_stars.png",
                  fit: BoxFit.contain,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Center(
                    child: Text(
                      plateValue.isNotEmpty ? plateValue : "XX-XXX-XX",
                      style: plateValue.isNotEmpty
                          ? CustomTextStyles.font28GreenBold.copyWith(
                              color: Colors.black,
                            )
                          : CustomTextStyles.font28MainBlueBold.copyWith(
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
