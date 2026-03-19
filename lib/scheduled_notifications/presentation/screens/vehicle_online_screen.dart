import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class VehicleOnlineScreen extends StatefulWidget {
  final String? notificationId;
  final String? clientUid;

  const VehicleOnlineScreen({
    super.key,
    this.notificationId,
    this.clientUid,
  });

  @override
  State<VehicleOnlineScreen> createState() => _VehicleOnlineScreenState();
}

class _VehicleOnlineScreenState extends State<VehicleOnlineScreen> {
  @override
  void initState() {
    super.initState();
    
    // Mark notification as read after screen is displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markNotificationAsRead();
    });
  }

  void _markNotificationAsRead() {
    if (widget.notificationId != null && 
        widget.notificationId!.isNotEmpty &&
        widget.clientUid != null && 
        widget.clientUid!.isNotEmpty) {
      NotificationService.markNotificationAsRead(
        widget.notificationId!,
        widget.clientUid!,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icons/background-vehicle-online.png"),
          fit: BoxFit.cover,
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

            SizedBox(height: 40.h),

            // Title
            Text(
              "Rien à l'horizon !",
              style: TextStyle(
                fontSize: 40.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 15.h),

            // Subtitle
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      "Ajustez maintenant votre prix net vendeur pour faire revenir la demande. Il y a urgence.",
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF87AC61),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30.h),

            const Spacer(),

            // Action button
            ElevatedButton(
              onPressed: () {
                // Navigate to home and clear stack
                context.router.pushAndPopUntil(
                  AppHostRoute(),
                  predicate: (_) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5F935B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 16.h),
              ),
              child: Text(
                "Ajuster mon prix",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontFamily: "ArialRounded",
                  color: const Color(0xFF6C243B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    ),
  );
}
