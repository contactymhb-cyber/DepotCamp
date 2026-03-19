import "package:equatable/equatable.dart";

enum AttachmentType { image, video, file }

class AttachmentItem extends Equatable {
  final String id;
  final String localPath;
  final AttachmentType type;
  final String fileName;
  final int fileSize;
  final bool isUploading;
  final double uploadProgress;
  final String? uploadedUrl;
  final String? errorMessage;
  final String? caption;

  const AttachmentItem({
    required this.id,
    required this.localPath,
    required this.type,
    required this.fileName,
    required this.fileSize,
    this.isUploading = false,
    this.uploadProgress = 0.0,
    this.uploadedUrl,
    this.errorMessage,
    this.caption,
  });

  AttachmentItem copyWith({
    String? id,
    String? localPath,
    AttachmentType? type,
    String? fileName,
    int? fileSize,
    bool? isUploading,
    double? uploadProgress,
    String? uploadedUrl,
    String? errorMessage,
    String? caption,
  }) =>
      AttachmentItem(
        id: id ?? this.id,
        localPath: localPath ?? this.localPath,
        type: type ?? this.type,
        fileName: fileName ?? this.fileName,
        fileSize: fileSize ?? this.fileSize,
        isUploading: isUploading ?? this.isUploading,
        uploadProgress: uploadProgress ?? this.uploadProgress,
        uploadedUrl: uploadedUrl ?? this.uploadedUrl,
        errorMessage: errorMessage ?? this.errorMessage,
        caption: caption ?? this.caption,
      );

  String get typeString {
    switch (type) {
      case AttachmentType.image:
        return "image";
      case AttachmentType.video:
        return "video";
      case AttachmentType.file:
        return "file";
    }
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        localPath,
        type,
        fileName,
        fileSize,
        isUploading,
        uploadProgress,
        uploadedUrl,
        errorMessage,
        caption,
      ];

  @override
  bool? get stringify => true;
}
