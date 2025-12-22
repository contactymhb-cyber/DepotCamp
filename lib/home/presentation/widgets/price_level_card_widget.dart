import "package:depotcamp/home/domain/entities/price_level.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

class PriceLevelCardWidget extends StatelessWidget {
  final PriceLevel? priceLevel;

  const PriceLevelCardWidget({
    required this.priceLevel,
    super.key,
  });

  /// Convert hex color string to Color object
  Color _getColorFromHex(String hexColor) {
    String hex = hexColor.replaceAll("#", "");
    if (hex.length == 6) {
      hex = "FF$hex"; // Add alpha if not present
    }
    return Color(int.parse(hex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    if (priceLevel == null) {
      return const SizedBox.shrink();
    }

    const double iconSize = 50.0;
    final Color backgroundColor = _getColorFromHex(priceLevel!.colorCode);
    
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        // Main card with message
        Container(
          margin: EdgeInsets.only(top: (iconSize / 2).h, left: (iconSize / 2).w),
          padding: EdgeInsets.only(
            left: (iconSize / 2 + 14).w,
            right: 18.w,
            top: 16.h,
            bottom: 16.h,
          ),
          decoration: BoxDecoration(
            // Dynamic color based on price level
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            priceLevel!.message,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              height: 1.4,
              letterSpacing: 0.2,
            ),
          ),
        ),
        
        // Light bulb icon positioned at top-left corner (50% in, 50% out)
        // Moved down by 20px relative to the card
        Positioned(
          top: 20.h, // Moved down by 20px (10px + 10px more)
          left: 0,
          child: Container(
            width: iconSize.w,
            height: iconSize.h,
            decoration: BoxDecoration(
              // Yellow/white glow background
              color: Colors.white.withValues(alpha: 0.35),
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.lightbulb_rounded,
                color: Colors.white,
                size: 26.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

