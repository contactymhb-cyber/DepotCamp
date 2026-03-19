import "package:depotcamp/anomaly/domain/entities/anomaly_severity.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

/// Badge widget to display anomaly severity level
///
/// Shows a colored pill-shaped badge with the severity label
class SeverityBadge extends StatelessWidget {
  final AnomalySeverity severity;
  final double? fontSize;
  final EdgeInsets? padding;

  const SeverityBadge({
    required this.severity,
    this.fontSize,
    this.padding,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
    decoration: BoxDecoration(
      color: severity.color,
      borderRadius: BorderRadius.circular(12.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Warning icon for major severity
        ...<Widget>[
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.white,
            size: (fontSize ?? 12.sp) + 4,
          ),
          SizedBox(width: 4.w),
        ],
        Text(
          severity.label,
          style: GoogleFonts.oswald(
            fontSize: fontSize ?? 10.sp,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.2,
            letterSpacing: 0.5,
          ),
        ),
      ],
    ),
  );
}
