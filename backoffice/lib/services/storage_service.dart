import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Map<String, UploadTask> _activeUploads = {};

  /// Upload a file to Firebase Storage with progress tracking
  /// Returns the download URL
  Future<String> uploadFile({
    required String localPath,
    required String remotePath,
    required void Function(double progress) onProgress,
    String? taskId,
  }) async {
    try {
      final ref = _storage.ref().child(remotePath);
      final file = File(localPath);

      // Check if file exists
      if (!await file.exists()) {
        throw Exception('File does not exist: $localPath');
      }

      // Start upload
      final uploadTask = ref.putFile(file);
      
      // Store task for cancellation if needed
      if (taskId != null) {
        _activeUploads[taskId] = uploadTask;
      }

      // Listen to progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
        debugPrint(
          'Upload progress: ${(progress * 100).toStringAsFixed(1)}%',
        );
      });

      // Wait for completion
      final snapshot = await uploadTask;
      
      // Remove from active uploads
      if (taskId != null) {
        _activeUploads.remove(taskId);
      }

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      debugPrint('File uploaded successfully: $downloadUrl');
      
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading file: $e');
      rethrow;
    }
  }

  /// Upload bytes (for web) to Firebase Storage with progress tracking
  /// Returns the download URL
  Future<String> uploadBytes({
    required Uint8List bytes,
    required String remotePath,
    required String fileName,
    required void Function(double progress) onProgress,
    String? taskId,
  }) async {
    try {
      final ref = _storage.ref().child(remotePath);

      // Set metadata
      final metadata = SettableMetadata(
        contentType: _getContentType(fileName),
      );

      // Start upload
      final uploadTask = ref.putData(bytes, metadata);
      
      // Store task for cancellation if needed
      if (taskId != null) {
        _activeUploads[taskId] = uploadTask;
      }

      // Listen to progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
        debugPrint(
          'Upload progress: ${(progress * 100).toStringAsFixed(1)}%',
        );
      });

      // Wait for completion
      final snapshot = await uploadTask;
      
      // Remove from active uploads
      if (taskId != null) {
        _activeUploads.remove(taskId);
      }

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      debugPrint('File uploaded successfully: $downloadUrl');
      
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading bytes: $e');
      rethrow;
    }
  }

  /// Cancel an active upload
  Future<void> cancelUpload(String taskId) async {
    final task = _activeUploads[taskId];
    if (task != null) {
      try {
        await task.cancel();
        _activeUploads.remove(taskId);
        debugPrint('Upload cancelled: $taskId');
      } catch (e) {
        debugPrint('Error cancelling upload: $e');
      }
    }
  }

  String _getContentType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'avi':
        return 'video/x-msvideo';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      default:
        return 'application/octet-stream';
    }
  }
}

