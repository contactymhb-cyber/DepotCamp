import 'dart:typed_data';
import 'package:equatable/equatable.dart';

enum AttachmentType { image, video, file }

class AttachmentItem extends Equatable {
  final String id;
  final String localPath; // For desktop
  final Uint8List? bytes; // For web
  final AttachmentType type;
  final String fileName;
  final int fileSize;
  final bool isUploading;
  final double uploadProgress; // 0.0 to 1.0
  final String? uploadedUrl;
  final String? thumbnailUrl; // For videos
  final String? errorMessage;
  final String? caption;

  const AttachmentItem({
    required this.id,
    required this.localPath,
    this.bytes,
    required this.type,
    required this.fileName,
    required this.fileSize,
    this.isUploading = false,
    this.uploadProgress = 0.0,
    this.uploadedUrl,
    this.thumbnailUrl,
    this.errorMessage,
    this.caption,
  });

  AttachmentItem copyWith({
    String? id,
    String? localPath,
    Uint8List? bytes,
    AttachmentType? type,
    String? fileName,
    int? fileSize,
    bool? isUploading,
    double? uploadProgress,
    String? uploadedUrl,
    String? thumbnailUrl,
    String? errorMessage,
    String? caption,
  }) {
    return AttachmentItem(
      id: id ?? this.id,
      localPath: localPath ?? this.localPath,
      bytes: bytes ?? this.bytes,
      type: type ?? this.type,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadedUrl: uploadedUrl ?? this.uploadedUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      errorMessage: errorMessage ?? this.errorMessage,
      caption: caption ?? this.caption,
    );
  }

  String get formattedSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  List<Object?> get props => [
        id,
        localPath,
        bytes,
        type,
        fileName,
        fileSize,
        isUploading,
        uploadProgress,
        uploadedUrl,
        thumbnailUrl,
        errorMessage,
        caption,
      ];
}

