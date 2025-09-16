import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/ui/router/app_router.gr.dart";
import "package:depotcamp/app/ui/screens/app_tab.dart";
import "package:depotcamp/app/ui/theme/colors_manager.dart";
import "package:depotcamp/app/ui/theme/custom_text_styles.dart";
import "package:depotcamp/app/ui/theme/font_weight_helper.dart";
import "package:depotcamp/home/ui/state/cubit/home_cubit.dart";
import "package:depotcamp/login/ui/state/cubit/auth_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class AppHostScreen extends StatefulWidget {
  const AppHostScreen({super.key});

  @override
  State<AppHostScreen> createState() => _AppHostScreenState();
}

class _AppHostScreenState extends State<AppHostScreen> {
  final GlobalKey<AutoTabsRouterState> _key = GlobalKey();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  bool _drawerDisplayed = false;

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().watchClient();
    context.read<HomeCubit>().watchChat();
  }

  @override
  void dispose() {
    context.read<HomeCubit>().close();
    super.dispose();
  }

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
    ],
    resizeToAvoidBottomInset: true,
    appBarBuilder: (context, tabsRouter) => AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: GestureDetector(
        onTap: () {
          if (_drawerDisplayed) {
            _scaffoldKey.currentState?.closeDrawer();
            setState(() => _drawerDisplayed = false);
          } else {
            _scaffoldKey.currentState?.openDrawer();
            setState(() => _drawerDisplayed = true);
          }
        },
        child: Container(
          padding: EdgeInsets.all(10.w),
          child: Icon(
            Icons.menu,
            color: ColorsManager.mainBlueColor,
            size: 36.sp,
          ),
        ),
      ),
    ),
    drawer: Builder(
      builder: (context) {
        return SizedBox(
          width: MediaQuery.of(context).size.width * .8,
          child: Drawer(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: ColorsManager.mainBlueColor.withOpacity(0.2),
                    blurRadius: 20.r,
                    spreadRadius: 2,
                    offset: const Offset(5, 0),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Header with app name
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 40.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.mainBlueColor,
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(30.r),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          ColorsManager.mainBlueColor,
                          ColorsManager.mainBlueColor.withOpacity(0.9),
                          ColorsManager.lightBlueColor,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ColorsManager.mainBlueColor.withOpacity(0.4),
                          blurRadius: 15,
                          spreadRadius: 2,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Logo image from assets with better handling
                          Container(
                            width: 120.w,
                            height: 120.h,
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 2.w,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/icons/logo-nobg.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  // Fallback if image fails to load
                                  return Icon(
                                    Icons.local_shipping,
                                    size: 40.w,
                                    color: Colors.white,
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Main title with emphasis - DEPOTCAMP without space
                          Text(
                            'DEPOTCAMP',
                            style: CustomTextStyles.font22WhiteBold.copyWith(
                              letterSpacing: 1.5,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 6.h),

                          // Subtitle changed to "Votre partenaire de confiance"
                          Text(
                            'Votre partenaire de confiance',
                            style: CustomTextStyles.font16WhiteRegular.copyWith(
                              fontWeight: FontWeightHelper.medium,
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          // Decorative element
                          SizedBox(height: 12.h),
                          Container(
                            width: 40.w,
                            height: 3.h,
                            decoration: BoxDecoration(
                              color: ColorsManager.chatGreenColor,
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 30.h),

                  // Navigation items - Use Expanded to take available space
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          children: <Widget>[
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
                              tab: AppTab.chat,
                              active:
                                  AutoTabsRouter.of(context).activeIndex ==
                                  AppTab.chat.tabIndex,
                              onClick: (AppTab selected) {
                                _scaffoldKey.currentState?.closeDrawer();
                                AutoTabsRouter.of(
                                  context,
                                ).setActiveIndex(selected.tabIndex);
                              },
                            ),
                            _ListTileLogout(),

                            // Footer with app info - Centered
                            Padding(
                              padding: EdgeInsets.all(20.w),
                              child: Center(
                                child: Column(
                                  children: [
                                    Divider(
                                      color: ColorsManager.lightBlueColor
                                          .withOpacity(0.3),
                                      indent: 20.w,
                                      endIndent: 20.w,
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'DepotCamp',
                                      style: CustomTextStyles.font14GreyMedium
                                          .copyWith(
                                            fontWeight:
                                                FontWeightHelper.semiBold,
                                            color: ColorsManager.mainBlueColor,
                                          ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      'Version 1.0.0',
                                      style: CustomTextStyles.font12GreyRegular,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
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
        );
      },
    ),
  );
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.tab,
    required this.active,
    required this.onClick,
  });

  final AppTab tab;
  final bool active;
  final ValueChanged<AppTab> onClick;

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(bottom: 8.h),
    decoration: BoxDecoration(
      color: active
          ? ColorsManager.mainBlueColor.withOpacity(0.1)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12.r),
    ),
    child: ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      leading: Container(
        width: 40.w,
        height: 40.h,
        decoration: BoxDecoration(
          color: active
              ? ColorsManager.mainBlueColor
              : ColorsManager.lightBlueColor.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(
          active ? tab.iconActive : tab.iconInactive,
          size: 20.w,
          color: active ? Colors.white : ColorsManager.mainBlueColor,
        ),
      ),
      title: Text(
        tab.label,
        style: active
            ? CustomTextStyles.font14MainBlueBold
            : CustomTextStyles.font14DarkGreyRegular.copyWith(
                fontWeight: FontWeightHelper.medium,
              ),
      ),
      trailing: active
          ? Icon(
              Icons.arrow_forward_ios,
              size: 16.w,
              color: ColorsManager.mainBlueColor,
            )
          : null,
      onTap: () => onClick(tab),
    ),
  );
}

class _ListTileLogout extends StatelessWidget {
  const _ListTileLogout();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: Colors.transparent,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        leading: Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(
            color: ColorsManager.redColor.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.logout, size: 20.w, color: ColorsManager.redColor),
        ),
        title: Text("Se déconnecter", style: CustomTextStyles.font14RedBold),
        onTap: () async {
          final shouldLogout = await showDialog<bool>(
            context: context,
            builder: (context) => Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Container(
                      width: 60.w,
                      height: 60.h,
                      decoration: BoxDecoration(
                        color: ColorsManager.redColor.withOpacity(0.1),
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
                      children: [
                        // Cancel Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              side: BorderSide(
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
              LoginRoute(),
              predicate: (_) => false,
            );
          }
        },
      ),
    );
  }
}
