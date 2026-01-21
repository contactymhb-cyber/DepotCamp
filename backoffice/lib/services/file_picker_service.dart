import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:depotcamp_backoffice/repository/attachment_item.dart';
import 'package:mime/mime.dart';
import 'package:uuid/uuid.dart';

class FilePickerService {
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxVideoSize = 50 * 1024 * 1024; // 50MB
  static const int maxFileSize = 50 * 1024 * 1024; // 50MB
  static const int maxFileCount = 10;

  /// Unified file picker that allows selecting any file type
  /// Returns list of AttachmentItem with auto-detected types
  Future<List<AttachmentItem>?> pickFiles({bool allowMultiple = false}) async {
    debugPrint('=== FilePickerService.pickFiles called ===');
    debugPrint('allowMultiple: $allowMultiple, isWeb: $kIsWeb');
    
    try {
      debugPrint('Calling FilePicker.platform.pickFiles...');
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: allowMultiple,
        type: FileType.any,
        withData: true, // Always get bytes data for web compatibility
        withReadStream: false, // Don't use streams
      );

      debugPrint('FilePicker result: ${result != null ? "${result.files.length} files" : "null"}');

      if (result == null || result.files.isEmpty) {
        debugPrint('User cancelled or no files selected');
        return null;
      }

      // Limit to maxFileCount
      final files = result.files.take(maxFileCount).toList();
      final attachments = <AttachmentItem>[];
      debugPrint('Processing ${files.length} files...');

      for (var i = 0; i < files.length; i++) {
        final file = files[i];
        debugPrint('Processing file ${i + 1}: ${file.name}');
        
        // IMPORTANT: On web, accessing file.path throws an exception!
        // We must check kIsWeb BEFORE accessing path
        String? path;
        Uint8List? bytes;
        
        if (kIsWeb) {
          // On web: only access bytes, never path
          bytes = file.bytes;
          debugPrint('  - Platform: WEB');
          debugPrint('  - Bytes: ${bytes != null ? "${bytes.length} bytes" : "null"}');
          
          if (bytes == null) {
            debugPrint('  - SKIPPED: no bytes available (required for web)');
            continue;
          }
        } else {
          // On desktop: only access path
          path = file.path;
          debugPrint('  - Platform: DESKTOP');
          debugPrint('  - Path: ${path ?? "null"}');
          
          if (path == null) {
            debugPrint('  - SKIPPED: no path available (required for desktop)');
            continue;
          }
        }
        
        debugPrint('  - Size: ${file.size} bytes');
        debugPrint('  - Extension: ${file.extension}');

        // Detect file type (pass null for path on web)
        final type = _detectFileType(file.name, path);
        debugPrint('  - Detected type: $type');
        
        // Validate file size
        final size = file.size;
        final validation = _validateFileSize(type, size);
        if (validation != null) {
          debugPrint('  - SKIPPED: validation failed - $validation');
          continue;
        }

        // Create attachment item
        final attachment = AttachmentItem(
          id: const Uuid().v4(),
          localPath: path ?? '', // For desktop
          bytes: bytes, // For web
          type: type,
          fileName: file.name,
          fileSize: size,
        );

        attachments.add(attachment);
        debugPrint('  - ✅ ADDED to attachments list (id: ${attachment.id})');
      }

      debugPrint('=== FINAL RESULT ===');
      debugPrint('Total attachments created: ${attachments.length}');
      
      if (attachments.isEmpty) {
        debugPrint('WARNING: No valid attachments created from ${files.length} selected files!');
        // Print summary of why files were rejected (avoid accessing path on web)
        for (var i = 0; i < files.length; i++) {
          final file = files[i];
          if (kIsWeb) {
            debugPrint('File ${i + 1} (${file.name}): bytes=${file.bytes != null}, size=${file.size}');
          } else {
            debugPrint('File ${i + 1} (${file.name}): path=${file.path != null}, size=${file.size}');
          }
        }
      }
      
      return attachments.isEmpty ? null : attachments;
    } catch (e, stackTrace) {
      debugPrint('ERROR in pickFiles: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  AttachmentType _detectFileType(String fileName, String? filePath) {
    // Try to detect from MIME type first
    String? mimeType;
    
    if (filePath != null) {
      mimeType = lookupMimeType(filePath);
    } else {
      mimeType = lookupMimeType(fileName);
    }

    if (mimeType != null) {
      if (mimeType.startsWith('image/')) {
        return AttachmentType.image;
      } else if (mimeType.startsWith('video/')) {
        return AttachmentType.video;
      }
    }

    // Fallback to extension-based detection
    final extension = fileName.toLowerCase().split('.').last;
    
    // Image extensions
    if (['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'].contains(extension)) {
      return AttachmentType.image;
    }
    
    // Video extensions
    if (['mp4', 'mov', 'avi', 'mkv', 'webm', 'flv'].contains(extension)) {
      return AttachmentType.video;
    }

    // Everything else is treated as a file
    return AttachmentType.file;
  }

  String? _validateFileSize(AttachmentType type, int size) {
    switch (type) {
      case AttachmentType.image:
        if (size > maxImageSize) {
          return 'Image size exceeds maximum allowed (5 MB)';
        }
        break;
      case AttachmentType.video:
        if (size > maxVideoSize) {
          return 'Video size exceeds maximum allowed (50 MB)';
        }
        break;
      case AttachmentType.file:
        if (size > maxFileSize) {
          return 'File size exceeds maximum allowed (50 MB)';
        }
        break;
    }
    return null;
  }
}

