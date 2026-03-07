/// Model for app-level configuration fetched from Firestore.
class AppConfig {
  final String? drawerImageUrl;

  const AppConfig({this.drawerImageUrl});

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
        drawerImageUrl: json['drawerImageUrl'] as String?,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'drawerImageUrl': drawerImageUrl,
      };
}
