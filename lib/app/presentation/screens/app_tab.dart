import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:flutter/material.dart";

enum AppTab {
  home,
  chat,
  referral,
  location,
  mode,
  notifications,
  anomalyDetector,
}

extension MainTabExtensions on AppTab {
  IconData get iconActive => switch (this) {
    AppTab.home => Icons.euro,
    AppTab.chat => Icons.chat_rounded,
    AppTab.referral => Icons.people,
    AppTab.location => Icons.location_on,
    AppTab.mode => Icons.privacy_tip,
    AppTab.notifications => Icons.notifications,
    AppTab.anomalyDetector => Icons.search,
  };

  String get label => switch (this) {
    AppTab.home => "Gérer mon offre",
    AppTab.chat => "Live Chat",
    AppTab.referral => "Parrainage",
    AppTab.location => "Localiser mon véhicule",
    AppTab.mode => "Gérer ma cellule",
    AppTab.notifications => "Notifications",
    AppTab.anomalyDetector => "Détecteur d'anomalie",
  };

  IconData get iconInactive => switch (this) {
    AppTab.home => Icons.euro,
    AppTab.chat => Icons.chat_outlined,
    AppTab.referral => Icons.people_alt_outlined,
    AppTab.location => Icons.location_on_outlined,
    AppTab.mode => Icons.privacy_tip_outlined,
    AppTab.notifications => Icons.notifications_none,
    AppTab.anomalyDetector => Icons.search_outlined,
  };

  PageRouteInfo get router => switch (this) {
    AppTab.home => const HomeRoute(),
    AppTab.chat => const ChatRoute(),
    AppTab.referral => const ReferralRoute(),
    AppTab.location => const LocationRoute(),
    AppTab.mode => const ModeRoute(),
    AppTab.notifications => const NotificationsRoute(),
    AppTab.anomalyDetector => const AnomalyDetectorRoute(),
  };

  int get tabIndex => switch (this) {
    AppTab.home => 0,
    AppTab.location => 1,
    AppTab.referral => 2,
    AppTab.mode => 3,
    AppTab.chat => 4,
    AppTab.notifications => 5,
    AppTab.anomalyDetector => 6,
  };

  AppTab fromIndex(int index) => switch (index) {
    0 => AppTab.chat,
    1 => AppTab.home,
    2 => AppTab.mode,
    3 => AppTab.notifications,
    4 => AppTab.referral,
    5 => AppTab.location,
    6 => AppTab.anomalyDetector,
    _ => AppTab.home,
  };
}

extension AppTabFromIndexExtensions on int {
  AppTab get toAppTab => switch (this) {
    0 => AppTab.home,
    1 => AppTab.location,
    2 => AppTab.referral,
    3 => AppTab.mode,
    4 => AppTab.chat,
    5 => AppTab.notifications,
    6 => AppTab.anomalyDetector,
    _ => AppTab.home,
  };
}
