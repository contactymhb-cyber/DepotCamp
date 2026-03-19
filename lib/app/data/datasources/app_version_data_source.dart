import "package:depotcamp/app/domain/entities/app_version.dart";

abstract class AppVersionDataSource {
  Future<AppVersion> getAppVersion();
}
