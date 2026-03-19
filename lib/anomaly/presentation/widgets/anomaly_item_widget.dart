import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:depotcamp/anomaly/presentation/widgets/severity_badge.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

class AnomalyItemWidget extends StatelessWidget {
  final Anomaly anomaly;
  final VoidCallback onTap;
  final VoidCallback onImageTap;
  final bool forceReadAppearance; // Forces appearance as "read" but with red X

  const AnomalyItemWidget({
    required this.anomaly,
    required this.onTap,
    required this.onImageTap,
    this.forceReadAppearance = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isUnread = !forceReadAppearance && !anomaly.readByClient;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: isUnread ? Colors.red.withValues(alpha: 0.3) : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          splashColor: isUnread
              ? Colors.red.withValues(alpha: 0.1)
              : Colors.grey.withValues(alpha: 0.1),
          highlightColor: isUnread
              ? Colors.red.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.05),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: <Widget>[
                // Severity badge as leading
                SeverityBadge(severity: anomaly.severityLevel),

                SizedBox(width: 12.w),

                // Title
                Expanded(
                  child: Text(
                    anomaly.title,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                      color: isUnread ? Colors.black87 : Colors.black87,
                    ),
                  ),
                ),

                SizedBox(width: 8.w),

                // Camera icon button
                InkWell(
                  onTap: onImageTap,
                  borderRadius: BorderRadius.circular(8.r),
                  splashColor: ColorsManager.mainBlueColor.withValues(
                    alpha: 0.2,
                  ),
                  highlightColor: ColorsManager.mainBlueColor.withValues(
                    alpha: 0.1,
                  ),
                  child: Image.asset(
                    "assets/icons/camera.png",
                    width: 24.sp,
                    height: 24.sp,
                    fit: BoxFit.contain,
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
