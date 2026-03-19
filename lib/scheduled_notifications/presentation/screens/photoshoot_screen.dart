import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class PhotoshootScreen extends StatefulWidget {
  final String? notificationId;
  final String? clientUid;

  const PhotoshootScreen({
    super.key,
    this.notificationId,
    this.clientUid,
  });

  @override
  State<PhotoshootScreen> createState() => _PhotoshootScreenState();
}

class _PhotoshootScreenState extends State<PhotoshootScreen> {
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
              image: AssetImage("assets/icons/background-photoshoot.png"),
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
                  "Shooting !",
                  style: TextStyle(
                    fontSize: 45.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10.h),

                // Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    "Votre véhicule vient de passer à la photo & vidéo ! Les annonces seront bientôt en ligne...",
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight:FontWeight.w700,
                      color: const Color(0xFF7FA85A),
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),

                const Spacer(),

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
                      backgroundColor: const Color(0xFF7FA85A),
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
