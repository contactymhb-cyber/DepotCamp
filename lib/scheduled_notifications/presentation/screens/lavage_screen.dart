import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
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
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/icons/background-lavage-no-foam.png"),
              fit: BoxFit.fill,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: <Widget>[
                SizedBox(height: 30.h),

                // Logo
                Image.asset(
                  "assets/icons/logo-nobg.png",
                  height: 150.h,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: 20.h),

                // Title
                Text(
                  "À la douche !",
                  style: TextStyle(
                    fontSize: 45.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 20.h),

                // Placeholder icon/image
                Image.asset(
                  "assets/icons/soap.png",
                  height: 150.h,
                  fit: BoxFit.contain,
                ),

                const Spacer(),

                // Body text
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    "Votre véhicule nécessite un bon lavage !",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontFamily: "ArialRounded",
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withAlpha(50),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 16),

                // Retour button
                SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () {
                      // Navigate to home and clear stack
                      context.router.pushAndPopUntil(
                        AppHostRoute(),
                        predicate: (_) => false,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.black54, width: 2.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 60.w, vertical: 4.h),
                    ),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontFamily: "ArialRounded",
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF6C243B),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      );
}
