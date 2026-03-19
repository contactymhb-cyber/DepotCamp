import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class AnomalyLoadingWidget extends StatelessWidget {
  const AnomalyLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: CircularProgressIndicator(
          color: ColorsManager.mainBlueColor,
          strokeWidth: 3.w,
        ),
      );
}
