import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class NewVisitScreen extends StatelessWidget {
  const NewVisitScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                const Color(0xFF87CEEB), // Sky blue
                const Color(0xFFFFFFFF).withValues(alpha: 0.9), // White with opacity
                const Color(0xFF90EE90), // Light green
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: <Widget>[
                SizedBox(height: 30.h),

                // Logo
                Image.asset(
                  "assets/icons/logo.png",
                  height: 70.h,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: 30.h),

                // Title
                Text(
                  "Whoaouuuu !",
                  style: TextStyle(
                    fontSize: 36.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10.h),

                // Subtitle
                Text(
                  "Une nouvelle visite\nprogrammée !",
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40.h),

                // Trophy icon with +1 badge
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      width: 180.w,
                      height: 180.h,
                      decoration: BoxDecoration(
                        color: Colors.yellow.shade700.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          "🏆",
                          style: TextStyle(fontSize: 100.sp),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -10.h,
                      right: -10.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.yellow,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: Colors.white, width: 2.w),
                        ),
                        child: Text(
                          "+1",
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 40.h),

                // Message
                Text(
                  "Croisons les doigts.",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10.h),

                // Additional message
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    "Une nouvelle offre\npeut arriver !",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const Spacer(),

                // Retour button
                Padding(
                  padding: EdgeInsets.only(bottom: 40.h),
                  child: OutlinedButton(
                    onPressed: () {
                      // Navigate to home and clear stack
                      context.router.pushAndPopUntil(
                        const AppHostRoute(),
                        predicate: (_) => false,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.black54, width: 2.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 60.w, vertical: 16.h),
                    ),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
