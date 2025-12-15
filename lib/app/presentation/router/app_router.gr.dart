// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i14;
import 'package:collection/collection.dart' as _i17;
import 'package:depotcamp/anomaly/domain/entities/anomaly.dart' as _i15;
import 'package:depotcamp/anomaly/presentation/screens/anomalies_report_screen.dart'
    as _i1;
import 'package:depotcamp/anomaly/presentation/screens/anomaly_host_screen.dart'
    as _i2;
import 'package:depotcamp/anomaly/presentation/screens/anomaly_landing_screen.dart'
    as _i3;
import 'package:depotcamp/app/presentation/screens/app_host_screen.dart' as _i4;
import 'package:depotcamp/chat/presentation/screens/chat_screen.dart' as _i5;
import 'package:depotcamp/home/presentation/screens/home_screen.dart' as _i6;
import 'package:depotcamp/location/presentation/screens/location_screen.dart'
    as _i7;
import 'package:depotcamp/login/presentation/screens/login_screen.dart' as _i8;
import 'package:depotcamp/mode/presentation/screens/mode_screen.dart' as _i9;
import 'package:depotcamp/notifications/presentation/screens/notifications_screen.dart'
    as _i10;
import 'package:depotcamp/offers/presentation/screens/offer_screen.dart'
    as _i11;
import 'package:depotcamp/referral/presentation/screens/referral_screen.dart'
    as _i12;
import 'package:depotcamp/splash/presentation/screens/splash_screen.dart'
    as _i13;
import 'package:flutter/material.dart' as _i16;

/// generated route for
/// [_i1.AnomaliesReportScreen]
class AnomaliesReportRoute
    extends _i14.PageRouteInfo<AnomaliesReportRouteArgs> {
  AnomaliesReportRoute({
    required List<_i15.Anomaly> anomalies,
    _i16.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
         AnomaliesReportRoute.name,
         args: AnomaliesReportRouteArgs(anomalies: anomalies, key: key),
         initialChildren: children,
       );

  static const String name = 'AnomaliesReportRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AnomaliesReportRouteArgs>();
      return _i1.AnomaliesReportScreen(
        anomalies: args.anomalies,
        key: args.key,
      );
    },
  );
}

class AnomaliesReportRouteArgs {
  const AnomaliesReportRouteArgs({required this.anomalies, this.key});

  final List<_i15.Anomaly> anomalies;

  final _i16.Key? key;

  @override
  String toString() {
    return 'AnomaliesReportRouteArgs{anomalies: $anomalies, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AnomaliesReportRouteArgs) return false;
    return const _i17.ListEquality().equals(anomalies, other.anomalies) &&
        key == other.key;
  }

  @override
  int get hashCode => const _i17.ListEquality().hash(anomalies) ^ key.hashCode;
}

/// generated route for
/// [_i2.AnomalyHostScreen]
class AnomalyHostRoute extends _i14.PageRouteInfo<void> {
  const AnomalyHostRoute({List<_i14.PageRouteInfo>? children})
    : super(AnomalyHostRoute.name, initialChildren: children);

  static const String name = 'AnomalyHostRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i2.AnomalyHostScreen();
    },
  );
}

/// generated route for
/// [_i3.AnomalyLandingScreen]
class AnomalyLandingRoute extends _i14.PageRouteInfo<void> {
  const AnomalyLandingRoute({List<_i14.PageRouteInfo>? children})
    : super(AnomalyLandingRoute.name, initialChildren: children);

  static const String name = 'AnomalyLandingRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i3.AnomalyLandingScreen();
    },
  );
}

/// generated route for
/// [_i4.AppHostScreen]
class AppHostRoute extends _i14.PageRouteInfo<void> {
  const AppHostRoute({List<_i14.PageRouteInfo>? children})
    : super(AppHostRoute.name, initialChildren: children);

  static const String name = 'AppHostRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i4.AppHostScreen();
    },
  );
}

/// generated route for
/// [_i5.ChatScreen]
class ChatRoute extends _i14.PageRouteInfo<void> {
  const ChatRoute({List<_i14.PageRouteInfo>? children})
    : super(ChatRoute.name, initialChildren: children);

  static const String name = 'ChatRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i5.ChatScreen();
    },
  );
}

/// generated route for
/// [_i6.HomeScreen]
class HomeRoute extends _i14.PageRouteInfo<void> {
  const HomeRoute({List<_i14.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i6.HomeScreen();
    },
  );
}

/// generated route for
/// [_i7.LocationScreen]
class LocationRoute extends _i14.PageRouteInfo<void> {
  const LocationRoute({List<_i14.PageRouteInfo>? children})
    : super(LocationRoute.name, initialChildren: children);

  static const String name = 'LocationRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i7.LocationScreen();
    },
  );
}

/// generated route for
/// [_i8.LoginScreen]
class LoginRoute extends _i14.PageRouteInfo<void> {
  const LoginRoute({List<_i14.PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i8.LoginScreen();
    },
  );
}

/// generated route for
/// [_i9.ModeScreen]
class ModeRoute extends _i14.PageRouteInfo<void> {
  const ModeRoute({List<_i14.PageRouteInfo>? children})
    : super(ModeRoute.name, initialChildren: children);

  static const String name = 'ModeRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i9.ModeScreen();
    },
  );
}

/// generated route for
/// [_i10.NotificationsScreen]
class NotificationsRoute extends _i14.PageRouteInfo<void> {
  const NotificationsRoute({List<_i14.PageRouteInfo>? children})
    : super(NotificationsRoute.name, initialChildren: children);

  static const String name = 'NotificationsRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i10.NotificationsScreen();
    },
  );
}

/// generated route for
/// [_i11.OfferScreen]
class OfferRoute extends _i14.PageRouteInfo<void> {
  const OfferRoute({List<_i14.PageRouteInfo>? children})
    : super(OfferRoute.name, initialChildren: children);

  static const String name = 'OfferRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i11.OfferScreen();
    },
  );
}

/// generated route for
/// [_i12.ReferralScreen]
class ReferralRoute extends _i14.PageRouteInfo<void> {
  const ReferralRoute({List<_i14.PageRouteInfo>? children})
    : super(ReferralRoute.name, initialChildren: children);

  static const String name = 'ReferralRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i12.ReferralScreen();
    },
  );
}

/// generated route for
/// [_i13.SplashScreen]
class SplashRoute extends _i14.PageRouteInfo<void> {
  const SplashRoute({List<_i14.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i13.SplashScreen();
    },
  );
}
