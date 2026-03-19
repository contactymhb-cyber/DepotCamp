class AppVersion {
  final String version;
  final String buildNumber;

  const AppVersion({
    required this.version,
    required this.buildNumber,
  });

  String get displayVersion => "$version+$buildNumber";
}
