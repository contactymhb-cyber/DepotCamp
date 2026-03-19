import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";

@AutoRouterConfig(replaceInRouteName: "Screen,Route")
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => <AutoRoute>[
    AutoRoute(initial: true, page: SplashRoute.page, path: "/splash"),
    AutoRoute(page: LoginRoute.page, path: "/login"),
    AutoRoute(page: OfferRoute.page, path: "/offer"),
    AutoRoute(page: LavageRoute.page, path: "/lavage"),
    AutoRoute(page: PhotoshootRoute.page, path: "/photoshoot"),
    AutoRoute(page: VehicleOnlineRoute.page, path: "/vehicle-online"),
    AutoRoute(page: NewVisitRoute.page, path: "/new-visit"),
    AutoRoute(
      page: AppHostRoute.page,
      path: "/main-host",
      children: <AutoRoute>[
        MaterialRoute(
          initial: true,
          page: HomeRoute.page,
          maintainState: false,
          path: "home",
        ),
        MaterialRoute(
          page: LocationRoute.page,
          maintainState: false,
          path: "location",
        ),
        MaterialRoute(
          page: ReferralRoute.page,
          maintainState: false,
          path: "referral",
        ),
        MaterialRoute(page: ModeRoute.page, maintainState: false, path: "mode"),
        MaterialRoute(page: ChatRoute.page, maintainState: false, path: "chat"),
        MaterialRoute(
          page: NotificationsRoute.page,
          maintainState: false,
          path: "notifications",
        ),
        MaterialRoute(
          page: AnomalyLandingRoute.page,
          maintainState: false,
          path: "anomaly",
        ),
      ],
    ),
  ];
}
