import "dart:io";

import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:mime/mime.dart";
import "package:path/path.dart" as path_helper;

class AttachmentValidator {
  // Size limits in bytes
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxVideoSize = 50 * 1024 * 1024; // 50MB
  static const int maxFileSize = 50 * 1024 * 1024; // 50MB
  static const int maxImageCount = 10;

  // Supported MIME types
  static const List<String> supportedImageTypes = <String>[
    "image/jpeg",
    "image/jpg",
    "image/png",
    "image/gif",
    "image/webp",
  ];

  static const List<String> supportedVideoTypes = <String>[
    "video/mp4",
    "video/mpeg",
    "video/quicktime",
    "video/x-msvideo",
    "video/x-matroska",
  ];

  /// Validate a single attachment
  /// 
  /// Returns error message if invalid, null if valid
  static Future<String?> validateAttachment(
    String filePath,
    AttachmentType type,
  ) async {
    try {
      final File file = File(filePath);

      // Check if file exists
      if (!await file.exists()) {
        return "Le fichier n'existe pas";
      }

      // Get file size
      final int fileSize = await file.length();

      // Validate size based on type
      switch (type) {
        case AttachmentType.image:
          if (fileSize > maxImageSize) {
            return "L'image est trop grande (max 5MB)";
          }
          break;
        case AttachmentType.video:
          if (fileSize > maxVideoSize) {
            return "La vidéo est trop grande (max 50MB)";
          }
          break;
        case AttachmentType.file:
          if (fileSize > maxFileSize) {
            return "Le fichier est trop grand (max 50MB)";
          }
          break;
      }

      // Validate MIME type
      final String? mimeType = lookupMimeType(filePath);
      if (mimeType == null) {
        return "Type de fichier non supporté";
      }

      if (type == AttachmentType.image &&
          !supportedImageTypes.contains(mimeType)) {
        return "Format d'image non supporté";
      }

      if (type == AttachmentType.video &&
          !supportedVideoTypes.contains(mimeType)) {
        return "Format de vidéo non supporté";
      }

      return null; // Valid
    } catch (e) {
      return "Erreur lors de la validation: $e";
    }
  }

  /// Validate multiple images
  /// 
  /// Returns error message if invalid, null if valid
  static Future<String?> validateImages(List<String> imagePaths) async {
    if (imagePaths.isEmpty) {
      return "Aucune image sélectionnée";
    }

    if (imagePaths.length > maxImageCount) {
      return "Maximum $maxImageCount images à la fois";
    }

    for (final String imagePath in imagePaths) {
      final String? error = await validateAttachment(
        imagePath,
        AttachmentType.image,
      );
      if (error != null) {
        final String fileName = path_helper.basename(imagePath);
        return "$fileName: $error";
      }
    }

    return null; // All valid
  }

  /// Get file size in human-readable format
  static String getFileSizeString(int bytes) {
    if (bytes < 1024) {
      return "$bytes B";
    } else if (bytes < 1024 * 1024) {
      return "${(bytes / 1024).toStringAsFixed(1)} KB";
    } else {
      return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
    }
  }

  /// Detect attachment type from file path
  static AttachmentType detectAttachmentType(String filePath) {
    final String? mimeType = lookupMimeType(filePath);

    if (mimeType == null) {
      return AttachmentType.file;
    }

    if (supportedImageTypes.contains(mimeType)) {
      return AttachmentType.image;
    }

    if (supportedVideoTypes.contains(mimeType)) {
      return AttachmentType.video;
    }

    return AttachmentType.file;
  }
}
