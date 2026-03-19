import "package:auto_route/auto_route.dart";
import "package:dartz/dartz.dart" as dartz;
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_cubit.dart";
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_state.dart";
import "package:depotcamp/app/domain/entities/app_version.dart";
import "package:depotcamp/app/domain/usecases/get_app_version.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/screens/app_tab.dart";
import "package:depotcamp/app/presentation/state/app_config_cubit.dart";
import "package:depotcamp/app/presentation/state/app_config_state.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/app/presentation/theme/font_weight_helper.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class AppHostScreen extends StatefulWidget {
  const AppHostScreen({super.key});

  @override
  State<AppHostScreen> createState() => _AppHostScreenState();
}

class _AppHostScreenState extends State<AppHostScreen> {
  final GlobalKey<AutoTabsRouterState> _key = GlobalKey();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  String _appVersion = "1.1";

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().watchClient();
    context.read<HomeCubit>().watchChat();
    _loadAppVersion();

    // Request notification permissions as soon as app starts
    _requestNotificationPermissions();
  }

  Future<void> _requestNotificationPermissions() async {
    // Add a small delay to let the UI settle first
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final NotificationService notificationService =
          getIt<NotificationService>();
      final bool granted = await notificationService
          .requestNotificationPermissions();

      if (granted) {
        debugPrint("✅ Notification permissions granted in AppHost");
      } else {
        debugPrint("⚠️ Notification permissions denied in AppHost");
      }
    } catch (e) {
      debugPrint("❌ Error requesting notification permissions in AppHost: $e");
    }
  }

  Future<void> _loadAppVersion() async {
    final UseCaseGetAppVersion useCase = getIt<UseCaseGetAppVersion>();
    final dartz.Either<String, AppVersion> result = await useCase();
    result.fold(
      (String error) {
        debugPrint("Failed to load app version: $error");
        // Keep default version on error
      },
      (AppVersion version) {
        if (mounted) {
          setState(() {
            _appVersion = version.version;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    // Do NOT close HomeCubit here as it's a singleton and should live for the entire app lifecycle
    // Closing it causes issues when navigating back to this screen
    super.dispose();
  }

  Widget _buildDrawerHeader(BuildContext context) => Container(
    height: 220.h,
    width: double.infinity,
    child: Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Background image: remote from Firestore if available, else local asset
        BlocBuilder<AppConfigCubit, AppConfigState>(
          builder: (BuildContext context, AppConfigState state) {
            final String? remoteUrl = state.config.drawerImageUrl;

            if (remoteUrl != null && remoteUrl.isNotEmpty) {
              // Show remote image from backoffice
              return Image.network(
                remoteUrl,
                fit: BoxFit.cover,
                loadingBuilder:
                    (
                      BuildContext context,
                      Widget child,
                      ImageChunkEvent? loadingProgress,
                    ) {
                      if (loadingProgress == null) return child;
                      // Show local asset while the remote image is loading
                      return Image.asset(
                        "assets/icons/drawer_image.png",
                        fit: BoxFit.cover,
                        errorBuilder:
                            (
                              BuildContext context,
                              Object error,
                              StackTrace? stackTrace,
                            ) => _buildDrawerGradientFallback(),
                      );
                    },
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) =>
                        // Fallback to local asset on remote load error
                        Image.asset(
                          "assets/icons/drawer_image.png",
                          fit: BoxFit.cover,
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) => _buildDrawerGradientFallback(),
                        ),
              );
            }

            // No remote URL yet — use local asset
            return Image.asset(
              "assets/icons/drawer_image.png",
              fit: BoxFit.cover,
              errorBuilder:
                  (
                    BuildContext context,
                    Object error,
                    StackTrace? stackTrace,
                  ) => _buildDrawerGradientFallback(),
            );
          },
        ),
        // Overlay gradient for better text readability
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.transparent,
                Colors.black.withValues(alpha: 0.3),
              ],
            ),
          ),
        ),
        // Logo and text content
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // Logo: Dépôt and Camp - centered horizontally
              Padding(
                padding: EdgeInsets.only(top: 20.h),
                child: Column(
                  children: <Widget>[
                    // Logo: Dépôt and Camp
                    Image(
                      image: const AssetImage("assets/icons/logo-nobg.png"),
                      height: 140.h,
                      width: 140.w,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Promotional text at bottom - centered
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Text(
            "Nouveau ! Gérez tout en 1 clic !",
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              shadows: <Shadow>[
                Shadow(
                  color: Colors.black.withValues(alpha: 0.7),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );

  /// Gradient used as the last-resort background when both the remote image
  /// and the local asset fail to load.
  Widget _buildDrawerGradientFallback() => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Colors.orange.shade300,
          Colors.orange.shade500,
          Colors.brown.shade400,
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AutoTabsScaffold(
    key: _key,
    scaffoldKey: _scaffoldKey,
    routes: <PageRouteInfo>[
      AppTab.home.router,
      AppTab.location.router,
      AppTab.referral.router,
      AppTab.mode.router,
      AppTab.chat.router,
      AppTab.notifications.router,
      AppTab.anomaly.router,
      // This will be AnomalyHostRoute with nested routes
    ],
    resizeToAvoidBottomInset: true,
    extendBodyBehindAppBar: true,
    appBarBuilder: (BuildContext context, TabsRouter tabsRouter) {
      final AppTab currentTab = tabsRouter.activeIndex.toAppTab;
      final bool isNotifications = currentTab == AppTab.notifications;

      return AppBar(
        backgroundColor: isNotifications ? Colors.white : Colors.transparent,
        elevation: isNotifications ? 0.5 : 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.black, size: 36.sp),
          onPressed: () {
            final ScaffoldState? state = _scaffoldKey.currentState;
            final bool isOpen = state?.isDrawerOpen ?? false;
            if (isOpen) {
              state?.closeDrawer();
            } else {
              state?.openDrawer();
            }
          },
        ),
        title: isNotifications
            ? Text(
                "Notifications",
                style: CustomTextStyles.font18MainBlueBold.copyWith(
                  color: ColorsManager.mainBlueColor,
                  fontWeight: FontWeight.w700,
                ),
              )
            : null,
        centerTitle: false,
      );
    },
    drawer: Builder(
      builder: (BuildContext context) => SizedBox(
        width: MediaQuery.of(context).size.width * .8,
        child: Drawer(
          shape: const RoundedRectangleBorder(),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: ColorsManager.mainBlueColor.withValues(alpha: 0.2),
                  blurRadius: 20.r,
                  spreadRadius: 2,
                  offset: const Offset(5, 0),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Header with background image, logo, and promotional text
                _buildDrawerHeader(context),
                // Navigation items
                Expanded(
                  child: BlocBuilder<HomeCubit, HomeState>(
                    builder: (BuildContext context, HomeState state) =>
                        SingleChildScrollView(
                          child: Column(
                            children: <Widget>[
                              _DrawerItem(
                                tab: AppTab.chat,
                                active:
                                    AutoTabsRouter.of(context).activeIndex ==
                                    AppTab.chat.tabIndex,
                                badgeCount:
                                    // Hide badge when actively viewing chat
                                    AutoTabsRouter.of(context).activeIndex ==
                                        AppTab.chat.tabIndex
                                    ? 0
                                    : (state
                                              .chatMetadata
                                              ?.unreadCountForClient ??
                                          0),
                                onClick: (AppTab selected) {
                                  _scaffoldKey.currentState?.closeDrawer();
                                  AutoTabsRouter.of(
                                    context,
                                  ).setActiveIndex(selected.tabIndex);
                                },
                              ),
                              _DrawerItem(
                                tab: AppTab.home,
                                active:
                                    AutoTabsRouter.of(context).activeIndex ==
                                    AppTab.home.tabIndex,
                                onClick: (AppTab selected) {
                                  _scaffoldKey.currentState?.closeDrawer();
                                  AutoTabsRouter.of(
                                    context,
                                  ).setActiveIndex(selected.tabIndex);
                                },
                              ),
                              _DrawerItem(
                                tab: AppTab.mode,
                                active:
                                    AutoTabsRouter.of(context).activeIndex ==
                                    AppTab.mode.tabIndex,
                                onClick: (AppTab selected) {
                                  _scaffoldKey.currentState?.closeDrawer();
                                  AutoTabsRouter.of(
                                    context,
                                  ).setActiveIndex(selected.tabIndex);
                                },
                              ),
                              _DrawerItem(
                                tab: AppTab.notifications,
                                active:
                                    AutoTabsRouter.of(context).activeIndex ==
                                    AppTab.notifications.tabIndex,
                                badgeCount: state.notifications
                                    .where(
                                      (notification) =>
                                          !notification.chat &&
                                          !notification.readByClient,
                                    )
                                    .length,
                                onClick: (AppTab selected) {
                                  _scaffoldKey.currentState?.closeDrawer();
                                  AutoTabsRouter.of(
                                    context,
                                  ).setActiveIndex(selected.tabIndex);
                                },
                              ),
                              _DrawerItem(
                                tab: AppTab.referral,
                                active:
                                    AutoTabsRouter.of(context).activeIndex ==
                                    AppTab.referral.tabIndex,
                                onClick: (AppTab selected) {
                                  _scaffoldKey.currentState?.closeDrawer();
                                  AutoTabsRouter.of(
                                    context,
                                  ).setActiveIndex(selected.tabIndex);
                                },
                              ),
                              BlocBuilder<AnomalyCubit, AnomalyState>(
                                builder:
                                    (
                                      BuildContext context,
                                      AnomalyState anomalyState,
                                    ) {
                                      return _DrawerItem(
                                        tab: AppTab.anomaly,
                                        active:
                                            AutoTabsRouter.of(
                                              context,
                                            ).activeIndex ==
                                            AppTab.anomaly.tabIndex,
                                        badgeCount: 0,
                                        // Badge hidden for now
                                        onClick: (AppTab selected) {
                                          _scaffoldKey.currentState
                                              ?.closeDrawer();
                                          AutoTabsRouter.of(
                                            context,
                                          ).setActiveIndex(selected.tabIndex);
                                        },
                                      );
                                    },
                              ),
                              _DrawerItem(
                                tab: AppTab.location,
                                active:
                                    AutoTabsRouter.of(context).activeIndex ==
                                    AppTab.location.tabIndex,
                                onClick: (AppTab selected) {
                                  _scaffoldKey.currentState?.closeDrawer();
                                  AutoTabsRouter.of(
                                    context,
                                  ).setActiveIndex(selected.tabIndex);
                                },
                              ),
                              SizedBox(height: 8.h),
                              const _ListTileLogout(),
                              // Footer with version
                              Padding(
                                padding: EdgeInsets.only(
                                  top: 8.h,
                                  bottom: 16.h,
                                  left: 12.w,
                                  right: 12.w,
                                ),
                                child: Center(
                                  child: Text(
                                    "version $_appVersion",
                                    style: CustomTextStyles.font14GreyRegular
                                        .copyWith(
                                          fontSize: 13.sp,
                                          color: ColorsManager.darkGreyColor
                                              .withValues(alpha: 0.7),
                                          fontWeight: FontWeightHelper.medium,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.tab,
    required this.active,
    required this.onClick,
    this.badgeCount = 0,
  });

  final AppTab tab;
  final bool active;
  final ValueChanged<AppTab> onClick;
  final int badgeCount;

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(bottom: 2.h),
    decoration: BoxDecoration(
      color: active
          ? ColorsManager.greyColor.withValues(alpha: 0.15)
          : Colors.transparent,
    ),
    child: ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      leading: Padding(
        padding: EdgeInsets.only(left: 16.w),
        child: Image.asset(
          tab.iconAsset,
          width: 24.sp,
          height: 24.sp,
          fit: BoxFit.contain,
        ),
      ),
      title: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              tab.label,
              style: CustomTextStyles.font14DarkGreyRegular.copyWith(
                fontWeight: active
                    ? FontWeightHelper.semiBold
                    : FontWeightHelper.medium,
                fontSize: 15.sp,
                color: ColorsManager.darkGreyColor,
              ),
            ),
          ),
          if (badgeCount > 0)
            Container(
              constraints: BoxConstraints(minWidth: 20.w, minHeight: 20.h),
              padding: EdgeInsets.symmetric(
                horizontal: badgeCount > 9 ? 6.w : 4.w,
                vertical: 3.h,
              ),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: Text(
                  badgeCount > 99 ? "99+" : badgeCount.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      onTap: () => onClick(tab),
    ),
  );
}

class _ListTileLogout extends StatelessWidget {
  const _ListTileLogout();

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(bottom: 8.h),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12.r),
      color: Colors.transparent,
    ),
    child: Column(
      children: <Widget>[
        Divider(
          color: ColorsManager.greyColor.withValues(alpha: 0.3),
          height: 1,
        ),
        ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          leading: Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: ColorsManager.redColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.logout,
                size: 20.sp,
                color: ColorsManager.redColor,
              ),
            ),
          ),
          title: Text(
            "Se déconnecter",
            style: CustomTextStyles.font14DarkGreyRegular.copyWith(
              fontWeight: FontWeightHelper.semiBold,
              fontSize: 15.sp,
              color: ColorsManager.redColor,
            ),
          ),
          onTap: () async {
            final bool? shouldLogout = await showDialog<bool>(
              context: context,
              builder: (BuildContext context) => Dialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Icon
                      Container(
                        width: 60.w,
                        height: 60.h,
                        decoration: BoxDecoration(
                          color: ColorsManager.redColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.logout,
                          size: 30.w,
                          color: ColorsManager.redColor,
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Title
                      Text(
                        "Déconnexion",
                        style: CustomTextStyles.font14RedBold.copyWith(
                          fontSize: 20.sp,
                          color: ColorsManager.redColor,
                        ),
                      ),

                      SizedBox(height: 12.h),

                      // Message
                      Text(
                        "Voulez-vous vraiment vous déconnecter ?",
                        textAlign: TextAlign.center,
                        style: CustomTextStyles.font16GreyMedium,
                      ),

                      SizedBox(height: 24.h),

                      // Buttons
                      Row(
                        children: <Widget>[
                          // Cancel Button
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                side: const BorderSide(
                                  color: ColorsManager.mainBlueColor,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                "Annuler",
                                style: CustomTextStyles.font14MainBlueBold,
                              ),
                            ),
                          ),

                          SizedBox(width: 16.w),

                          // Logout Button
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                backgroundColor: ColorsManager.redColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                "Se déconnecter",
                                style: CustomTextStyles.font14RedBold.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );

            if (shouldLogout ?? false) {
              if (!context.mounted) return;
              await context.read<AuthCubit>().logout();

              if (!context.mounted) return;
              context.router.pushAndPopUntil(
                const LoginRoute(),
                predicate: (_) => false,
              );
            }
          },
        ),
      ],
    ),
  );
}
