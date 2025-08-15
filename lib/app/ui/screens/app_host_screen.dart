import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/ui/screens/app_tab.dart";
import "package:flutter/material.dart";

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
        icon: const Icon(Icons.menu, color: Colors.black, size: 28),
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
          padding: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withAlpha(50),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 62),
              Image.asset("assets/icons/logo.png", height: 100),
              const Divider(),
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
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      active ? tab.iconActive : tab.iconInactive,
      size: 32,
      color: active ? Colors.black : null,
    ),
    title: Text(
      tab.label,
      style: Theme.of(context).listTileTheme.titleTextStyle?.copyWith(
        fontWeight: active ? FontWeight.w800 : null,
        color: active ? Colors.black : null,
      ),
    ),
    onTap: () => onClick(tab),
  );
}
