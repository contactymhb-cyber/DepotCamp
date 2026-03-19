import "package:dartz/dartz.dart";
import "package:depotcamp/core/domain/entities/failures.dart";

abstract class ChatRepository {
  /// Upload attachment to Firebase Storage
  /// 
  /// [localPath] - local file path
  /// [clientUid] - client user ID
  /// [messageId] - unique message ID
  /// [onProgress] - callback for upload progress
  /// [fileName] - optional custom filename (for thumbnails)
  /// 
  /// Returns download URL
  Future<Either<Failure, String>> uploadAttachment({
    required String localPath,
    required String clientUid,
    required String messageId,
    required void Function(double progress) onProgress,
    String? fileName,
  });

  /// Cancel an ongoing upload
  /// 
  /// [remotePath] - the remote path used for the upload task
  Future<Either<Failure, void>> cancelUpload(String remotePath);

  /// Pick multiple images from gallery
  /// 
  /// Returns list of local file paths
  Future<Either<Failure, List<String>>> pickImages();

  /// Pick a single video from gallery
  /// 
  /// Returns local file path or null if cancelled
  Future<Either<Failure, String?>> pickVideo();

  /// Pick any file from device
  /// 
  /// Returns local file path or null if cancelled
  Future<Either<Failure, String?>> pickFile();
}
