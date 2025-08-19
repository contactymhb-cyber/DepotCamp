import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/ui/screens/app_tab.dart";
import "package:depotcamp/app/ui/theme/colors_manager.dart";
import "package:depotcamp/app/ui/theme/custom_text_styles.dart";
import "package:depotcamp/app/ui/theme/font_weight_helper.dart";
import "package:flutter/material.dart";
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
  Widget build(BuildContext context) => AutoTabsScaffold(
    key: _key,
    scaffoldKey: _scaffoldKey,
    routes: <PageRouteInfo>[
      AppTab.home.router,
      AppTab.chat.router,
      AppTab.location.router,
      AppTab.referral.router,
      AppTab.mode.router,
    ],
    resizeToAvoidBottomInset: true,
    appBarBuilder: (context, tabsRouter) => AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.menu, color: ColorsManager.mainBlueColor, size: 28.sp),
        onPressed: () {
          if (_drawerDisplayed) {
            _scaffoldKey.currentState?.closeDrawer();
            setState(() => _drawerDisplayed = false);
          } else {
            _scaffoldKey.currentState?.openDrawer();
            setState(() => _drawerDisplayed = true);
          }
        },
      ),
    ),
    drawer: Builder(
      builder: (context) {
        return Container(
          width: MediaQuery.of(context).size.width * .8,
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
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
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
                      // Logo icon with background
                      Container(
                        width: 70.w,
                        height: 70.h,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2.w,
                          ),
                        ),
                        child: Icon(
                          Icons.local_shipping, // or use your app's logo icon
                          size: 36.w,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Main title with emphasis
                      Text(
                        'DEPOTCAMP',
                        style: CustomTextStyles.font24WhiteBold.copyWith(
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

                      // Subtitle with better styling
                      Text(
                        'Votre partenaire logistique',
                        style: CustomTextStyles.font18WhiteRegular.copyWith(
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

              // Navigation items
              Expanded(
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
                    ],
                  ),
                ),
              ),

              // Footer with app info - Centered
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Center(
                  child: Column(
                    children: [
                      Divider(
                        color: ColorsManager.lightBlueColor.withOpacity(0.3),
                        indent: 20.w,
                        endIndent: 20.w,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'DepotCamp',
                        style: CustomTextStyles.font18GreyMedium.copyWith(
                          fontWeight: FontWeightHelper.semiBold,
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
            ? CustomTextStyles.font15MainBlueBold
            : CustomTextStyles.font16DarkGreyRegular.copyWith(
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
