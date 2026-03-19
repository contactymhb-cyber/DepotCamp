import "package:depotcamp/app/data/datasources/app_version_data_source.dart";
import "package:depotcamp/app/domain/entities/app_version.dart";
import "package:depotcamp/core/data/models/exceptions.dart";
import "package:package_info_plus/package_info_plus.dart";

class AppVersionDataSourceImpl implements AppVersionDataSource {
  @override
  Future<AppVersion> getAppVersion() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return AppVersion(
        version: packageInfo.version,
        buildNumber: packageInfo.buildNumber,
      );
    } catch (e, st) {
      throw UnknownException(
        message: "Failed to retrieve app version: $e",
        stacktrace: st,
      );
    }
  }
}
