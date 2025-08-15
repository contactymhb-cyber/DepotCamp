import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";

import "../router/app_router.gr.dart";

enum AppTab { home, chat, referral, location, mode }

extension MainTabExtensions on AppTab {

  IconData get iconActive => switch (this) {
        AppTab.home => Icons.home_filled,
        AppTab.chat => Icons.chat_rounded,
        AppTab.referral => Icons.people,
        AppTab.location => Icons.location_on,
        AppTab.mode => Icons.privacy_tip,
      };

  String get label => switch (this) {
        AppTab.home => "Accueil",
        AppTab.chat => "Chat",
        AppTab.referral => "Parrainage",
        AppTab.location => "Localiser mon véhicule",
        AppTab.mode => "Mode",
      };

  IconData get iconInactive => switch (this) {
    AppTab.home => Icons.home_outlined,
    AppTab.chat => Icons.chat_outlined,
    AppTab.referral => Icons.people_alt_outlined,
    AppTab.location => Icons.location_on_outlined,
    AppTab.mode => Icons.privacy_tip_outlined,
      };

  PageRouteInfo get router => switch (this) {
        AppTab.home => const HomeRoute(),
        AppTab.chat => const ChatRoute(),
        AppTab.referral => const ReferralRoute(),
        AppTab.location => const LocationRoute(),
        AppTab.mode => const ModeRoute(),
      };

  int get tabIndex => switch (this) {
        AppTab.home => 0,
        AppTab.chat => 1,
        AppTab.referral => 2,
        AppTab.location => 3,
        AppTab.mode => 4,
      };

  AppTab fromIndex(int index) => switch (index) {
        0 => AppTab.home,
        1 => AppTab.chat,
        2 => AppTab.referral,
        3 => AppTab.location,
        4 => AppTab.mode,
        _ => AppTab.home,
      };
}

extension AppTabFromIndexExtensions on int {
  AppTab get toAppTab => switch (this) {
        0 => AppTab.home,
        1 => AppTab.chat,
        2 => AppTab.referral,
        3 => AppTab.location,
        4 => AppTab.mode,
        _ => AppTab.home,
      };
}
