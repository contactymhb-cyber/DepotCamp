import "dart:io";

import "package:path/path.dart" as path_helper;
import "package:path_provider/path_provider.dart";

class MediaCacheManager {
  static const int _maxCacheSizeBytes = 100 * 1024 * 1024; // 100MB
  static const String _cacheSubDir = "chat_media";

  /// Get the cache directory for chat media
  Future<Directory> _getCacheDir() async {
    final Directory tempDir = await getTemporaryDirectory();
    final Directory cacheDir = Directory(
      path_helper.join(tempDir.path, _cacheSubDir),
    );

    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }

    return cacheDir;
  }

  /// Get cached file path for a message
  String getCachedFilePath(String messageId, String fileName) {
    // This will be resolved later with actual cache dir
    return path_helper.join(_cacheSubDir, messageId, fileName);
  }

  /// Get full path for cached file
  Future<String> getFullCachedFilePath(
    String messageId,
    String fileName,
  ) async {
    final Directory cacheDir = await _getCacheDir();
    final Directory messageDir = Directory(
      path_helper.join(cacheDir.path, messageId),
    );

    if (!await messageDir.exists()) {
      await messageDir.create(recursive: true);
    }

    return path_helper.join(messageDir.path, fileName);
  }

  /// Check if file exists in cache
  Future<bool> isCached(String messageId, String fileName) async {
    final String filePath = await getFullCachedFilePath(messageId, fileName);
    return File(filePath).exists();
  }

  /// Get cached file if it exists
  Future<File?> getCachedFile(String messageId, String fileName) async {
    if (await isCached(messageId, fileName)) {
      final String filePath = await getFullCachedFilePath(messageId, fileName);
      return File(filePath);
    }
    return null;
  }

  /// Save file to cache
  Future<String> saveToCache({
    required String messageId,
    required String fileName,
    required File sourceFile,
  }) async {
    final String cachePath = await getFullCachedFilePath(messageId, fileName);
    final File cachedFile = await sourceFile.copy(cachePath);
    
    // Clean cache if it exceeds size limit
    await _cleanCacheIfNeeded();
    
    return cachedFile.path;
  }

  /// Get cache size in bytes
  Future<int> getCacheSize() async {
    final Directory cacheDir = await _getCacheDir();
    int totalSize = 0;

    if (await cacheDir.exists()) {
      await for (final FileSystemEntity entity
          in cacheDir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }
    }

    return totalSize;
  }

  /// Clean cache if it exceeds max size using LRU strategy
  Future<void> _cleanCacheIfNeeded() async {
    final int currentSize = await getCacheSize();

    if (currentSize <= _maxCacheSizeBytes) {
      return;
    }

    final Directory cacheDir = await _getCacheDir();
    final List<FileSystemEntity> files = <FileSystemEntity>[];

    // Get all files with their last modified time
    await for (final FileSystemEntity entity
        in cacheDir.list(recursive: true)) {
      if (entity is File) {
        files.add(entity);
      }
    }

    // Sort by last modified time (oldest first)
    files.sort((FileSystemEntity a, FileSystemEntity b) {
      final FileStat statA = a.statSync();
      final FileStat statB = b.statSync();
      return statA.modified.compareTo(statB.modified);
    });

    // Delete oldest files until we're under the limit
    int deletedSize = 0;
    for (final FileSystemEntity file in files) {
      if (currentSize - deletedSize <= _maxCacheSizeBytes * 0.8) {
        // Keep 80% of max size to avoid frequent cleanups
        break;
      }

      if (file is File) {
        deletedSize += await file.length();
        await file.delete();

        // Clean up empty parent directories
        final Directory parent = file.parent;
        if (await parent.exists()) {
          final List<FileSystemEntity> contents =
              await parent.list().toList();
          if (contents.isEmpty) {
            await parent.delete();
          }
        }
      }
    }
  }

  /// Clear all cache
  Future<void> clearCache() async {
    final Directory cacheDir = await _getCacheDir();
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
    }
  }

  /// Delete specific cached file
  Future<void> deleteCachedFile(String messageId, String fileName) async {
    if (await isCached(messageId, fileName)) {
      final String filePath = await getFullCachedFilePath(messageId, fileName);
      final File file = File(filePath);
      if (await file.exists()) {
        await file.delete();

        // Clean up empty parent directory
        final Directory parent = file.parent;
        if (await parent.exists()) {
          final List<FileSystemEntity> contents =
              await parent.list().toList();
          if (contents.isEmpty) {
            await parent.delete();
          }
        }
      }
    }
  }
}
