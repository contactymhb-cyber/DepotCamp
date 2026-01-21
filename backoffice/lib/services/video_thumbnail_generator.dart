import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class VideoThumbnailGenerator {
  /// Generates a thumbnail from a video file (Desktop)
  /// Or from video bytes (Web)
  /// Returns the path to the generated thumbnail image (Desktop)
  /// Or null (Web - bytes are returned via generateThumbnailFromBytes)
  static Future<String?> generateThumbnail(String videoPath) async {
    try {
      if (kIsWeb) {
        debugPrint('Use generateThumbnailFromBytes for web');
        return null;
      }

      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      final thumbnailPath = path.join(
        tempDir.path,
        'thumbnail_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      // Generate thumbnail from first frame
      final thumbnail = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: thumbnailPath,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 300,
        quality: 75,
      );

      if (thumbnail != null) {
        debugPrint('Video thumbnail generated: $thumbnail');
        return thumbnail;
      }

      return null;
    } catch (e) {
      debugPrint('Error generating video thumbnail: $e');
      return null;
    }
  }

  /// Generates a thumbnail from video bytes (Web only)
  /// Returns thumbnail image bytes
  static Future<Uint8List?> generateThumbnailFromBytes(Uint8List videoBytes) async {
    if (!kIsWeb) {
      throw UnsupportedError('generateThumbnailFromBytes is only supported on web');
    }

    try {
      debugPrint('=== Generating web video thumbnail ===');
      
      // Create a blob URL from video bytes
      final blob = html.Blob([videoBytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      
      debugPrint('Created blob URL: $url');
      
      // Create video element
      final video = html.VideoElement()
        ..src = url
        ..preload = 'metadata'
        ..muted = true
        ..style.position = 'absolute'
        ..style.left = '-9999px'  // Hide offscreen
        ..style.top = '-9999px';
      
      html.document.body!.append(video);
      
      // Wait for video to load metadata
      await video.onLoadedMetadata.first;
      debugPrint('Video metadata loaded. Duration: ${video.duration}s');
      
      // Seek to 0.1 seconds (first frame might be black)
      video.currentTime = 0.1;
      
      // Wait for seek to complete
      await video.onSeeked.first;
      debugPrint('Video seeked to 0.1s');
      
      // Create canvas to capture frame
      final canvas = html.CanvasElement(
        width: video.videoWidth,
        height: video.videoHeight,
      );
      
      debugPrint('Canvas created: ${canvas.width}x${canvas.height}');
      
      // Draw video frame to canvas
      final ctx = canvas.context2D;
      ctx.drawImage(video, 0, 0);
      
      // Convert canvas to blob
      final completer = Completer<html.Blob?>();
      canvas.toBlob('image/jpeg').then((blob) {
        completer.complete(blob);
      }).catchError((error) {
        completer.completeError(error);
      });
      
      final imageBlob = await completer.future;
      
      if (imageBlob == null) {
        debugPrint('Failed to create image blob');
        // Cleanup
        video.remove();
        html.Url.revokeObjectUrl(url);
        return null;
      }
      
      debugPrint('Image blob created: ${imageBlob.size} bytes');
      
      // Convert blob to Uint8List
      final reader = html.FileReader();
      final loadCompleter = Completer<Uint8List>();
      
      reader.onLoadEnd.listen((e) {
        final result = reader.result as Uint8List;
        loadCompleter.complete(result);
      });
      
      reader.onError.listen((e) {
        loadCompleter.completeError('Failed to read blob');
      });
      
      reader.readAsArrayBuffer(imageBlob);
      final thumbnailBytes = await loadCompleter.future;
      
      debugPrint('Thumbnail generated: ${thumbnailBytes.length} bytes');
      
      // Cleanup
      video.remove();
      html.Url.revokeObjectUrl(url);
      
      return thumbnailBytes;
    } catch (e, stackTrace) {
      debugPrint('Error generating web video thumbnail: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Deletes a temporary thumbnail file (Desktop only)
  static Future<void> deleteThumbnail(String thumbnailPath) async {
    if (kIsWeb) return;
    
    try {
      final file = File(thumbnailPath);
      if (await file.exists()) {
        await file.delete();
        debugPrint('Thumbnail deleted: $thumbnailPath');
      }
    } catch (e) {
      debugPrint('Error deleting thumbnail: $e');
    }
  }
}

