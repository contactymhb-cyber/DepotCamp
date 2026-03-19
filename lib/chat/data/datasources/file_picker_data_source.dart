abstract class FilePickerDataSource {
  /// Pick multiple images from gallery
  /// 
  /// [maxSelection] - maximum number of images to select (default 10)
  /// 
  /// Returns list of local file paths
  Future<List<String>> pickImages({int maxSelection = 10});

  /// Pick a single video from gallery
  /// 
  /// Returns local file path or null if cancelled
  Future<String?> pickVideo();

  /// Pick any file from device
  /// 
  /// Returns local file path or null if cancelled
  Future<String?> pickFile();
}
