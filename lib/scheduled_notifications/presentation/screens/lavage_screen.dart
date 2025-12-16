import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class LavageScreen extends StatelessWidget {
  const LavageScreen({super.key});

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
                  height: 80.h,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: 40.h),

                // Title
                Text(
                  "À la douche !",
                  style: TextStyle(
                    fontSize: 36.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 20.h),

                // Placeholder icon/image
                Container(
                  width: 200.w,
                  height: 200.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Center(
                    child: Text(
                      "🧼",
                      style: TextStyle(fontSize: 100.sp),
                    ),
                  ),
                ),

                SizedBox(height: 30.h),

                // RV/Vehicle placeholder
                Container(
                  width: 300.w,
                  height: 150.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Center(
                    child: Text(
                      "🚐",
                      style: TextStyle(fontSize: 80.sp),
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Body text
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    "Votre véhicule nécessite un bon lavage !",
                    style: TextStyle(
                      fontSize: 16.sp,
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
