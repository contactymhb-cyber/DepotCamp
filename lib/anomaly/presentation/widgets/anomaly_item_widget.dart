import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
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
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isUnread 
            ? Colors.red.shade50.withValues(alpha: 0.3)
            : Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: isUnread 
              ? Colors.red.shade300
              : Colors.grey.shade300,
          width: isUnread ? 2 : 1,
        ),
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
                // Red X icon with badge for unread
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Icon(
                      Icons.close,
                      // Always red if forceReadAppearance, otherwise red if unread
                      color: forceReadAppearance || isUnread 
                          ? Colors.red 
                          : Colors.grey.shade600,
                      size: 32.sp,
                    ),
                    if (isUnread && !forceReadAppearance)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          width: 12.w,
                          height: 12.h,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(width: 16.w),
                
                // Title
                Expanded(
                  child: Text(
                    anomaly.title,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                      color: isUnread ? Colors.black87 : Colors.grey.shade700,
                    ),
                  ),
                ),
                
                SizedBox(width: 8.w),
                
                // Camera icon button
                InkWell(
                  onTap: onImageTap,
                  borderRadius: BorderRadius.circular(8.r),
                  splashColor: ColorsManager.mainBlueColor.withValues(alpha: 0.2),
                  highlightColor: ColorsManager.mainBlueColor.withValues(alpha: 0.1),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: isUnread 
                          ? ColorsManager.mainBlueColor.withValues(alpha: 0.1)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      color: isUnread 
                          ? ColorsManager.mainBlueColor
                          : Colors.grey.shade600,
                      size: 24.sp,
                    ),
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
