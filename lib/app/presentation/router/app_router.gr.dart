// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i18;
import 'package:collection/collection.dart' as _i21;
import 'package:depotcamp/anomaly/domain/entities/anomaly.dart' as _i19;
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
    as _i8;
import 'package:depotcamp/login/presentation/screens/login_screen.dart' as _i9;
import 'package:depotcamp/mode/presentation/screens/mode_screen.dart' as _i10;
import 'package:depotcamp/notifications/presentation/screens/notifications_screen.dart'
    as _i12;
import 'package:depotcamp/offers/presentation/screens/offer_screen.dart'
    as _i13;
import 'package:depotcamp/referral/presentation/screens/referral_screen.dart'
    as _i15;
import 'package:depotcamp/scheduled_notifications/presentation/screens/lavage_screen.dart'
    as _i7;
import 'package:depotcamp/scheduled_notifications/presentation/screens/new_visit_screen.dart'
    as _i11;
import 'package:depotcamp/scheduled_notifications/presentation/screens/photoshoot_screen.dart'
    as _i14;
import 'package:depotcamp/scheduled_notifications/presentation/screens/vehicle_online_screen.dart'
    as _i17;
import 'package:depotcamp/splash/presentation/screens/splash_screen.dart'
    as _i16;
import 'package:flutter/material.dart' as _i20;

/// generated route for
/// [_i1.AnomaliesReportScreen]
class AnomaliesReportRoute
    extends _i18.PageRouteInfo<AnomaliesReportRouteArgs> {
  AnomaliesReportRoute({
    required List<_i19.Anomaly> anomalies,
    _i20.Key? key,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         AnomaliesReportRoute.name,
         args: AnomaliesReportRouteArgs(anomalies: anomalies, key: key),
         initialChildren: children,
       );

  static const String name = 'AnomaliesReportRoute';

  static _i18.PageInfo page = _i18.PageInfo(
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

  final List<_i19.Anomaly> anomalies;

  final _i20.Key? key;

  @override
  String toString() {
    return 'AnomaliesReportRouteArgs{anomalies: $anomalies, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AnomaliesReportRouteArgs) return false;
    return const _i21.ListEquality().equals(anomalies, other.anomalies) &&
        key == other.key;
  }

  @override
  int get hashCode => const _i21.ListEquality().hash(anomalies) ^ key.hashCode;
}

/// generated route for
/// [_i2.AnomalyHostScreen]
class AnomalyHostRoute extends _i18.PageRouteInfo<void> {
  const AnomalyHostRoute({List<_i18.PageRouteInfo>? children})
    : super(AnomalyHostRoute.name, initialChildren: children);

  static const String name = 'AnomalyHostRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i2.AnomalyHostScreen();
    },
  );
}

/// generated route for
/// [_i3.AnomalyLandingScreen]
class AnomalyLandingRoute extends _i18.PageRouteInfo<void> {
  const AnomalyLandingRoute({List<_i18.PageRouteInfo>? children})
    : super(AnomalyLandingRoute.name, initialChildren: children);

  static const String name = 'AnomalyLandingRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i3.AnomalyLandingScreen();
    },
  );
}

/// generated route for
/// [_i4.AppHostScreen]
class AppHostRoute extends _i18.PageRouteInfo<void> {
  const AppHostRoute({List<_i18.PageRouteInfo>? children})
    : super(AppHostRoute.name, initialChildren: children);

  static const String name = 'AppHostRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i4.AppHostScreen();
    },
  );
}

/// generated route for
/// [_i5.ChatScreen]
class ChatRoute extends _i18.PageRouteInfo<void> {
  const ChatRoute({List<_i18.PageRouteInfo>? children})
    : super(ChatRoute.name, initialChildren: children);

  static const String name = 'ChatRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i5.ChatScreen();
    },
  );
}

/// generated route for
/// [_i6.HomeScreen]
class HomeRoute extends _i18.PageRouteInfo<void> {
  const HomeRoute({List<_i18.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i6.HomeScreen();
    },
  );
}

/// generated route for
/// [_i7.LavageScreen]
class LavageRoute extends _i18.PageRouteInfo<LavageRouteArgs> {
  LavageRoute({
    _i20.Key? key,
    String? notificationId,
    String? clientUid,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         LavageRoute.name,
         args: LavageRouteArgs(
           key: key,
           notificationId: notificationId,
           clientUid: clientUid,
         ),
         initialChildren: children,
       );

  static const String name = 'LavageRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<LavageRouteArgs>(
        orElse: () => const LavageRouteArgs(),
      );
      return _i7.LavageScreen(
        key: args.key,
        notificationId: args.notificationId,
        clientUid: args.clientUid,
      );
    },
  );
}

class LavageRouteArgs {
  const LavageRouteArgs({this.key, this.notificationId, this.clientUid});

  final _i20.Key? key;

  final String? notificationId;

  final String? clientUid;

  @override
  String toString() {
    return 'LavageRouteArgs{key: $key, notificationId: $notificationId, clientUid: $clientUid}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LavageRouteArgs) return false;
    return key == other.key &&
        notificationId == other.notificationId &&
        clientUid == other.clientUid;
  }

  @override
  int get hashCode =>
      key.hashCode ^ notificationId.hashCode ^ clientUid.hashCode;
}

/// generated route for
/// [_i8.LocationScreen]
class LocationRoute extends _i18.PageRouteInfo<void> {
  const LocationRoute({List<_i18.PageRouteInfo>? children})
    : super(LocationRoute.name, initialChildren: children);

  static const String name = 'LocationRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i8.LocationScreen();
    },
  );
}

/// generated route for
/// [_i9.LoginScreen]
class LoginRoute extends _i18.PageRouteInfo<void> {
  const LoginRoute({List<_i18.PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i9.LoginScreen();
    },
  );
}

/// generated route for
/// [_i10.ModeScreen]
class ModeRoute extends _i18.PageRouteInfo<void> {
  const ModeRoute({List<_i18.PageRouteInfo>? children})
    : super(ModeRoute.name, initialChildren: children);

  static const String name = 'ModeRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i10.ModeScreen();
    },
  );
}

/// generated route for
/// [_i11.NewVisitScreen]
class NewVisitRoute extends _i18.PageRouteInfo<NewVisitRouteArgs> {
  NewVisitRoute({
    _i20.Key? key,
    String? notificationId,
    String? clientUid,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         NewVisitRoute.name,
         args: NewVisitRouteArgs(
           key: key,
           notificationId: notificationId,
           clientUid: clientUid,
         ),
         initialChildren: children,
       );

  static const String name = 'NewVisitRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewVisitRouteArgs>(
        orElse: () => const NewVisitRouteArgs(),
      );
      return _i11.NewVisitScreen(
        key: args.key,
        notificationId: args.notificationId,
        clientUid: args.clientUid,
      );
    },
  );
}

class NewVisitRouteArgs {
  const NewVisitRouteArgs({this.key, this.notificationId, this.clientUid});

  final _i20.Key? key;

  final String? notificationId;

  final String? clientUid;

  @override
  String toString() {
    return 'NewVisitRouteArgs{key: $key, notificationId: $notificationId, clientUid: $clientUid}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewVisitRouteArgs) return false;
    return key == other.key &&
        notificationId == other.notificationId &&
        clientUid == other.clientUid;
  }

  @override
  int get hashCode =>
      key.hashCode ^ notificationId.hashCode ^ clientUid.hashCode;
}

/// generated route for
/// [_i12.NotificationsScreen]
class NotificationsRoute extends _i18.PageRouteInfo<void> {
  const NotificationsRoute({List<_i18.PageRouteInfo>? children})
    : super(NotificationsRoute.name, initialChildren: children);

  static const String name = 'NotificationsRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i12.NotificationsScreen();
    },
  );
}

/// generated route for
/// [_i13.OfferScreen]
class OfferRoute extends _i18.PageRouteInfo<OfferRouteArgs> {
  OfferRoute({
    _i20.Key? key,
    String? notificationId,
    String? clientUid,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         OfferRoute.name,
         args: OfferRouteArgs(
           key: key,
           notificationId: notificationId,
           clientUid: clientUid,
         ),
         initialChildren: children,
       );

  static const String name = 'OfferRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OfferRouteArgs>(
        orElse: () => const OfferRouteArgs(),
      );
      return _i13.OfferScreen(
        key: args.key,
        notificationId: args.notificationId,
        clientUid: args.clientUid,
      );
    },
  );
}

class OfferRouteArgs {
  const OfferRouteArgs({this.key, this.notificationId, this.clientUid});

  final _i20.Key? key;

  final String? notificationId;

  final String? clientUid;

  @override
  String toString() {
    return 'OfferRouteArgs{key: $key, notificationId: $notificationId, clientUid: $clientUid}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OfferRouteArgs) return false;
    return key == other.key &&
        notificationId == other.notificationId &&
        clientUid == other.clientUid;
  }

  @override
  int get hashCode =>
      key.hashCode ^ notificationId.hashCode ^ clientUid.hashCode;
}

/// generated route for
/// [_i14.PhotoshootScreen]
class PhotoshootRoute extends _i18.PageRouteInfo<PhotoshootRouteArgs> {
  PhotoshootRoute({
    _i20.Key? key,
    String? notificationId,
    String? clientUid,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         PhotoshootRoute.name,
         args: PhotoshootRouteArgs(
           key: key,
           notificationId: notificationId,
           clientUid: clientUid,
         ),
         initialChildren: children,
       );

  static const String name = 'PhotoshootRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PhotoshootRouteArgs>(
        orElse: () => const PhotoshootRouteArgs(),
      );
      return _i14.PhotoshootScreen(
        key: args.key,
        notificationId: args.notificationId,
        clientUid: args.clientUid,
      );
    },
  );
}

class PhotoshootRouteArgs {
  const PhotoshootRouteArgs({this.key, this.notificationId, this.clientUid});

  final _i20.Key? key;

  final String? notificationId;

  final String? clientUid;

  @override
  String toString() {
    return 'PhotoshootRouteArgs{key: $key, notificationId: $notificationId, clientUid: $clientUid}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PhotoshootRouteArgs) return false;
    return key == other.key &&
        notificationId == other.notificationId &&
        clientUid == other.clientUid;
  }

  @override
  int get hashCode =>
      key.hashCode ^ notificationId.hashCode ^ clientUid.hashCode;
}

/// generated route for
/// [_i15.ReferralScreen]
class ReferralRoute extends _i18.PageRouteInfo<void> {
  const ReferralRoute({List<_i18.PageRouteInfo>? children})
    : super(ReferralRoute.name, initialChildren: children);

  static const String name = 'ReferralRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i15.ReferralScreen();
    },
  );
}

/// generated route for
/// [_i16.SplashScreen]
class SplashRoute extends _i18.PageRouteInfo<void> {
  const SplashRoute({List<_i18.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i16.SplashScreen();
    },
  );
}

/// generated route for
/// [_i17.VehicleOnlineScreen]
class VehicleOnlineRoute extends _i18.PageRouteInfo<VehicleOnlineRouteArgs> {
  VehicleOnlineRoute({
    _i20.Key? key,
    String? notificationId,
    String? clientUid,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         VehicleOnlineRoute.name,
         args: VehicleOnlineRouteArgs(
           key: key,
           notificationId: notificationId,
           clientUid: clientUid,
         ),
         initialChildren: children,
       );

  static const String name = 'VehicleOnlineRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<VehicleOnlineRouteArgs>(
        orElse: () => const VehicleOnlineRouteArgs(),
      );
      return _i17.VehicleOnlineScreen(
        key: args.key,
        notificationId: args.notificationId,
        clientUid: args.clientUid,
      );
    },
  );
}

class VehicleOnlineRouteArgs {
  const VehicleOnlineRouteArgs({this.key, this.notificationId, this.clientUid});

  final _i20.Key? key;

  final String? notificationId;

  final String? clientUid;

  @override
  String toString() {
    return 'VehicleOnlineRouteArgs{key: $key, notificationId: $notificationId, clientUid: $clientUid}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! VehicleOnlineRouteArgs) return false;
    return key == other.key &&
        notificationId == other.notificationId &&
        clientUid == other.clientUid;
  }

  @override
  int get hashCode =>
      key.hashCode ^ notificationId.hashCode ^ clientUid.hashCode;
}
