import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class NewVisitScreen extends StatefulWidget {
  final String? notificationId;
  final String? clientUid;

  const NewVisitScreen({
    super.key,
    this.notificationId,
    this.clientUid,
  });

  @override
  State<NewVisitScreen> createState() => _NewVisitScreenState();
}

class _NewVisitScreenState extends State<NewVisitScreen> {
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
              image: AssetImage("assets/icons/background-new-visit.png"),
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

                SizedBox(height: 30.h),

                // Title
                Text(
                  "Whoaouuuu !",
                  style: TextStyle(
                    fontSize: 45.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10.h),

                // Subtitle
                Text(
                  "Une nouvelle visite\nprogrammée !",
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40.h),

                // Trophy icon with +1 badge
                Image.asset(
                  "assets/icons/trophy.png",
                  height: 200.h,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: 40.h),

                // Message
                Text(
                  "Croisons les doigts.",
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w900,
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
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withAlpha(50),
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
                        AppHostRoute(),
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
                        fontSize: 20.sp,
                        fontFamily: "ArialRounded",
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF6C243B),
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
