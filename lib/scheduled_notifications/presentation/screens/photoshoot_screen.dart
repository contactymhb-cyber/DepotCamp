import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class PhotoshootScreen extends StatelessWidget {
  const PhotoshootScreen({super.key});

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
                  "Shooting !",
                  style: TextStyle(
                    fontSize: 36.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10.h),

                // Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    "Votre véhicule vient de passer à la photo & vidéo ! Les annonces seront bientôt en ligne...",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: 30.h),

                // Camera icons placeholder
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text("📷", style: TextStyle(fontSize: 80.sp)),
                    SizedBox(width: 20.w),
                    Text("📷", style: TextStyle(fontSize: 80.sp)),
                  ],
                ),

                SizedBox(height: 30.h),

                // RV/Vehicle with red carpet placeholder
                Container(
                  width: 320.w,
                  height: 180.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text("🚐", style: TextStyle(fontSize: 80.sp)),
                      SizedBox(height: 10.h),
                      Container(
                        width: 200.w,
                        height: 10.h,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                      ),
                    ],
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
