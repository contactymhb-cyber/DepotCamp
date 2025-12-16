import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class VehicleOnlineScreen extends StatelessWidget {
  const VehicleOnlineScreen({super.key});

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
                const Color(0xFFDEB887), // Burlywood/desert
                const Color(0xFFD2691E), // Chocolate brown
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
                  "Rien à l'horizon !",
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 15.h),

                // Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    "Ajustez maintenant votre prix net vendeur pour faire revenir la demande. Il y a urgence.",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: 30.h),

                // Desert/horizon placeholder
                Container(
                  width: 300.w,
                  height: 200.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text("🏜️", style: TextStyle(fontSize: 80.sp)),
                        SizedBox(height: 10.h),
                        Text("🌵", style: TextStyle(fontSize: 60.sp)),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 30.h),

                // Action button
                ElevatedButton(
                  onPressed: () {
                    // Navigate to home and clear stack
                    context.router.pushAndPopUntil(
                      const AppHostRoute(),
                      predicate: (_) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF90EE90),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 16.h),
                  ),
                  child: Text(
                    "Ajuster mon prix",
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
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
                      side: BorderSide(color: Colors.white, width: 2.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 60.w, vertical: 16.h),
                    ),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.white,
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
