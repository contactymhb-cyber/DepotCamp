import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

class AnomalyItemWidget extends StatelessWidget {
  final Anomaly anomaly;
  final VoidCallback onTap;
  final VoidCallback onImageTap;

  const AnomalyItemWidget({
    required this.anomaly,
    required this.onTap,
    required this.onImageTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: Colors.grey.shade300,
              width: 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              // Red X icon
              Icon(
                Icons.close,
                color: Colors.red,
                size: 32.sp,
              ),
              SizedBox(width: 16.w),
              
              // Title
              Expanded(
                child: Text(
                  anomaly.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
              
              SizedBox(width: 8.w),
              
              // Camera icon button
              GestureDetector(
                onTap: onImageTap,
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.camera_alt,
                    color: ColorsManager.mainBlueColor,
                    size: 24.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
