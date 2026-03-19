import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

class BoostButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;
  final bool loading;
  final bool disabled;

  const BoostButtonWidget({
    required this.onPressed,
    this.loading = false,
    this.disabled = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 200.w,
        child: Container(
          decoration: BoxDecoration(
            gradient: disabled
                ? null
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0xFFFFD700), // Gold
                      Color(0xFFFFA500), // Orange
                    ],
                  ),
            color: disabled ? Colors.grey[300] : null,
            borderRadius: BorderRadius.circular(50.r),
          ),
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: disabled ? Colors.grey[500] : Colors.white,
              padding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 24,
              ),
            ),
            onPressed: (disabled || loading) ? null : onPressed,
            child: loading
                ? SizedBox(
                    height: 20.h,
                    width: 20.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.flash_on, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        "BOOST",
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: disabled ? Colors.grey[500] : Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
}

