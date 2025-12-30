import "package:depotcamp/home/domain/entities/price_level.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

class PriceLevelCardWidget extends StatelessWidget {
  final PriceLevel? priceLevel;

  const PriceLevelCardWidget({required this.priceLevel, super.key});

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
    // final Color backgroundColor = _getColorFromHex(priceLevel!.colorCode);
    // const Color backgroundColor = Color(0xFF94B355);
    final Color backgroundColor = const Color(0xFFCBCBCB).withAlpha(100);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        // Main card with message
        Container(
          margin: EdgeInsets.only(
            top: (iconSize / 2).h,
            left: (iconSize / 2).w,
          ),
          padding: EdgeInsets.only(
            left: (iconSize / 2 + 10).w,
            right: 10.w,
            top: 10.h,
            bottom: 10.h,
          ),
          decoration: BoxDecoration(
            // Dynamic color based on price level
            color: backgroundColor,
            border: Border.all(color: backgroundColor),
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 6),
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
          top: 10.h, // Moved down by 20px (10px + 10px more)
          left: 0,
          child: Container(
            width: iconSize.w,
            height: iconSize.h,
            child: const Image(image: AssetImage("assets/icons/light-ball.png")),
          ),
        ),
      ],
    );
  }
}
