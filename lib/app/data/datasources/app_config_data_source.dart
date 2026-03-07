import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/domain/entities/app_config.dart";
import "package:flutter/foundation.dart";
import "package:shared_preferences/shared_preferences.dart";

/// Abstract contract for the app config data source.
abstract class AppConfigDataSource {
  /// Fetches the app config from Firestore.
  /// Caches the drawer image URL in shared preferences for offline use.
  Future<AppConfig> getAppConfig();
}

/// Implementation that reads from Firestore and caches in SharedPreferences.
class AppConfigDataSourceImpl implements AppConfigDataSource {
  AppConfigDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  static const String _keyDrawerImageUrl = "cached_drawer_image_url";

  @override
  Future<AppConfig> getAppConfig() async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await _firestore.collection("app_config").doc("general").get();

      if (!snapshot.exists || snapshot.data() == null) {
        // Return cached value if Firestore doc doesn't exist yet
        return _getCachedConfig();
      }

      final Map<String, dynamic> data = snapshot.data()!;
      final String? drawerImageUrl = data["drawerImageUrl"] as String?;

      // Cache the URL for offline use
      if (drawerImageUrl != null && drawerImageUrl.isNotEmpty) {
        await _cacheDrawerImageUrl(drawerImageUrl);
      }

      return AppConfig(drawerImageUrl: drawerImageUrl);
    } catch (e) {
      debugPrint("AppConfigDataSource: Error fetching config: $e");
      // Fall back to cached value on any error
      return _getCachedConfig();
    }
  }

  Future<AppConfig> _getCachedConfig() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? cachedUrl = prefs.getString(_keyDrawerImageUrl);
      return AppConfig(drawerImageUrl: cachedUrl);
    } catch (e) {
      debugPrint("AppConfigDataSource: Error reading cache: $e");
      return const AppConfig();
    }
  }

  Future<void> _cacheDrawerImageUrl(String url) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyDrawerImageUrl, url);
    } catch (e) {
      debugPrint("AppConfigDataSource: Error caching URL: $e");
    }
  }
}
