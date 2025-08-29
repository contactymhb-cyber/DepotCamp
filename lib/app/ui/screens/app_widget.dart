import 'package:depotcamp/app/ui/notification_service.dart';
import 'package:depotcamp/app/ui/widgets/notification_widget.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../router/app_router.dart';

final AppRouter appRouter = AppRouter();

class AppWidget extends StatefulWidget {
  const AppWidget({super.key});

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  late final NotificationService _notificationService = context
      .read<NotificationService>();

  @override
  void initState() {
    super.initState();

    // Listen to notification messages if needed
    _notificationService.messageStream.listen((message) {
      // Handle incoming messages in UI
      // _showInAppNotification(message);
    });
  }

  // void _showInAppNotification(RemoteMessage message) {
  //   if (message.notification != null) {
  //     showDialog(
  //       context: context,
  //       builder: (context) => NotificationWidget(
  //         title: message.notification!.title ?? 'Notification',
  //         message: message.notification!.body ?? '',
  //         onTap: () {
  //           // Handle notification tap
  //           Navigator.pop(context);
  //         },
  //         onDismiss: () {
  //           Navigator.pop(context);
  //         },
  //       ),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(430, 932),
    minTextAdapt: true,
    splitScreenMode: true,
    child: MaterialApp.router(
      title: "CampingCar",
      theme: ThemeData(),
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter.config(),
    ),
  );
}
