abstract class StorageDataSource {
  /// Upload a file to Firebase Storage
  /// 
  /// [localPath] - local file path
  /// [remotePath] - remote path in Firebase Storage
  /// [onProgress] - callback for upload progress (0.0 to 1.0)
  /// 
  /// Returns the download URL of the uploaded file
  Future<String> uploadFile({
    required String localPath,
    required String remotePath,
    required void Function(double progress) onProgress,
  });

  /// Cancel an ongoing upload
  /// 
  /// [taskId] - unique identifier for the upload task
  Future<void> cancelUpload(String taskId);

  /// Download a file from Firebase Storage
  /// 
  /// [url] - download URL from Firebase Storage
  /// [localPath] - where to save the file locally
  /// [onProgress] - callback for download progress (0.0 to 1.0)
  Future<void> downloadFile({
    required String url,
    required String localPath,
    required void Function(double progress) onProgress,
  });
}
