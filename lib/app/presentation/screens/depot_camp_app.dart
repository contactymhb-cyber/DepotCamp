import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_cubit.dart";
import "package:depotcamp/app/domain/usecases/get_app_config.dart";
import "package:depotcamp/app/presentation/router/app_router.dart";
import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/state/app_config_cubit.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:depotcamp/offers/presentation/state/cubit/offer_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:in_app_notification/in_app_notification.dart";
import "package:nested/nested.dart";

final AppRouter appRouter = AppRouter();

class DepotCampApp extends StatefulWidget {
  const DepotCampApp({super.key});

  @override
  State<DepotCampApp> createState() => _DepotCampAppState();
}

class _DepotCampAppState extends State<DepotCampApp> {
  @override
  void initState() {
    super.initState();

    // Listen to in-app notification stream
    // NotificationService.inAppNotificationStream.listen((RemoteMessage message) {
    //   debugPrint("📱 In-app notification stream received message");
    //   _showInAppNotification(message);
    // });
  }

  // void _showInAppNotification(RemoteMessage message) {
  //   final RemoteNotification? notification = message.notification;
  //   if (notification == null) {
  //     debugPrint("❌ No notification in message");
  //     return;
  //   }
  //
  //   debugPrint("📱 Showing in-app notification: ${notification.title}");
  //
  //   // Use a post-frame callback to ensure context is available
  //   if (!mounted) {
  //     debugPrint("❌ Notification context not available");
  //     return;
  //   }
  //
  //   debugPrint("✅ Showing in-app notification with package");
  //   try {
  //     InAppNotification.show(
  //       child: _buildNotificationBody(
  //         notification.title ?? "DepotCamp",
  //         notification.body ?? "",
  //       ),
  //       context: context,
  //       onTap: () {
  //         debugPrint("📱 Notification tapped");
  //         // Navigate to notifications screen
  //         appRouter.push(
  //           const AppHostRoute(
  //             children: <PageRouteInfo<Object?>>[NotificationsRoute()],
  //           ),
  //         );
  //       },
  //       duration: const Duration(seconds: 4),
  //     );
  //   } catch (e) {
  //     debugPrint("❌ Error showing notification: $e");
  //   }
  // }

  // Widget _buildNotificationBody(String title, String body) => Container(
  //   margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
  //   decoration: BoxDecoration(
  //     color: Colors.white,
  //     borderRadius: BorderRadius.circular(12.r),
  //     boxShadow: <BoxShadow>[
  //       BoxShadow(
  //         color: Colors.black.withValues(alpha: 0.25),
  //         blurRadius: 15,
  //         offset: const Offset(0, 5),
  //       ),
  //     ],
  //   ),
  //   child: Padding(
  //     padding: EdgeInsets.all(14.w),
  //     child: Row(
  //       children: <Widget>[
  //         // App icon
  //         Container(
  //           width: 44.w,
  //           height: 44.w,
  //           decoration: BoxDecoration(
  //             color: ColorsManager.mainBlueColor.withValues(alpha: 0.1),
  //             borderRadius: BorderRadius.circular(8.r),
  //           ),
  //           child: Icon(
  //             Icons.notifications,
  //             color: ColorsManager.mainBlueColor,
  //             size: 24.sp,
  //           ),
  //         ),
  //         SizedBox(width: 12.w),
  //         // Title and body
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             mainAxisSize: MainAxisSize.min,
  //             children: <Widget>[
  //               Text(
  //                 title,
  //                 style: TextStyle(
  //                   fontSize: 15.sp,
  //                   fontWeight: FontWeight.bold,
  //                   color: Colors.black87,
  //                 ),
  //                 maxLines: 1,
  //                 overflow: TextOverflow.ellipsis,
  //               ),
  //               SizedBox(height: 4.h),
  //               Text(
  //                 body,
  //                 style: TextStyle(fontSize: 13.sp, color: Colors.black54),
  //                 maxLines: 2,
  //                 overflow: TextOverflow.ellipsis,
  //               ),
  //             ],
  //           ),
  //         ),
  //         SizedBox(width: 8.w),
  //         // Chevron
  //         Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20.sp),
  //       ],
  //     ),
  //   ),
  // );

  @override
  Widget build(BuildContext context) => InAppNotification(
    child: MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<AuthCubit>(
          create: (BuildContext context) => getIt<AuthCubit>(),
        ),
        BlocProvider<HomeCubit>(
          create: (BuildContext context) => getIt<HomeCubit>(),
        ),
        BlocProvider<AnomalyCubit>(
          create: (BuildContext context) => getIt<AnomalyCubit>(),
        ),
        BlocProvider<OfferCubit>(
          create: (BuildContext context) => getIt<OfferCubit>(),
        ),
        BlocProvider<AppConfigCubit>(
          create: (BuildContext context) => AppConfigCubit(
            useCaseGetAppConfig: getIt<UseCaseGetAppConfig>(),
          ),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(430, 932),
        minTextAdapt: true,
        splitScreenMode: true,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: MaterialApp.router(
            title: "CampingCar",
            theme: ThemeData(
              primaryColor: ColorsManager.mainBlueColor,
              appBarTheme: const AppBarTheme(
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                ),
              ),
            ),
            debugShowCheckedModeBanner: false,
            routerConfig: appRouter.config(
              navigatorObservers: () => <NavigatorObserver>[
                getIt<AnalyticsService>().observer,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
