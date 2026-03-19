import "dart:io";
import "package:flutter/foundation.dart";
import "package:path_provider/path_provider.dart";
import "package:video_thumbnail/video_thumbnail.dart";

/// Utility class for generating video thumbnails
class VideoThumbnailGenerator {
  /// Generate a thumbnail from a video file
  /// Returns the path to the generated thumbnail image
  static Future<String?> generateThumbnail(String videoPath) async {
    try {
      final String? thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 400, // Max width of thumbnail
        quality: 75, // Quality of thumbnail (0-100)
      );

      return thumbnailPath;
    } catch (e) {
      debugPrint("Error generating thumbnail: $e");
      return null;
    }
  }

  /// Delete a temporary thumbnail file
  static Future<void> deleteThumbnail(String thumbnailPath) async {
    try {
      final File file = File(thumbnailPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint("Error deleting thumbnail: $e");
    }
  }
}
