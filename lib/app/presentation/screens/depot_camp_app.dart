import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/router/app_router.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:nested/nested.dart";

final AppRouter appRouter = AppRouter();

class DepotCampApp extends StatefulWidget {
  const DepotCampApp({super.key});

  @override
  State<DepotCampApp> createState() => _DepotCampAppState();
}

class _DepotCampAppState extends State<DepotCampApp> {
  late final NotificationService _notificationService =
      getIt<NotificationService>();

  @override
  void initState() {
    super.initState();

    // Listen to notification messages if needed
    _notificationService.messageStream.listen((RemoteMessage message) {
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
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <SingleChildWidget>[
      BlocProvider<AuthCubit>(
        create: (BuildContext context) => getIt<AuthCubit>(),
      ),
      BlocProvider<HomeCubit>(
        create: (BuildContext context) => getIt<HomeCubit>(),
      ),
    ],
    child: ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp.router(
        title: "CampingCar",
        theme: ThemeData(),
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter.config(),
      ),
    ),
  );
}
