import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

/// Custom switch widget that matches the specific design requirements
///
/// ON state: Green background with "ENVOYEE" text, white circle on right
/// OFF state: Grey background with "OFF" text, white circle on left
class CustomToggleSwitch extends StatelessWidget {
  const CustomToggleSwitch({
    required this.value,
    required this.onChanged,
    this.activeColor = const Color(0xFF3BC142),
    this.inactiveColor = const Color(0xFF6B6B6B),
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => onChanged(!value),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 90.w,
      height: 32.h,
      decoration: BoxDecoration(
        color: value ? activeColor : inactiveColor,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Stack(
        children: <Widget>[
          // Text label
          Positioned.fill(
            child: Align(
              alignment: value ? Alignment.centerLeft : Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Text(
                  value ? "ENVOYEE" : "OFF",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),

          // Animated thumb (white circle)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            left: value ? 64.w : 4.w,
            top: 4.h,
            child: Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
