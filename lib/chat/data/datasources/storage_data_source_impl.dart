import "dart:io";

import "package:depotcamp/chat/data/datasources/storage_data_source.dart";
import "package:firebase_storage/firebase_storage.dart";

class StorageDataSourceImpl implements StorageDataSource {
  final FirebaseStorage _storage;
  final Map<String, UploadTask> _uploadTasks = <String, UploadTask>{};

  StorageDataSourceImpl({required FirebaseStorage storage})
      : _storage = storage;

  @override
  Future<String> uploadFile({
    required String localPath,
    required String remotePath,
    required void Function(double progress) onProgress,
  }) async {
    try {
      final File file = File(localPath);
      
      if (!await file.exists()) {
        throw Exception("Le fichier n'existe pas: $localPath");
      }

      final Reference ref = _storage.ref().child(remotePath);
      final UploadTask uploadTask = ref.putFile(file);

      // Store the task for potential cancellation
      _uploadTasks[remotePath] = uploadTask;

      // Listen to upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final double progress =
            snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      // Wait for upload to complete
      final TaskSnapshot snapshot = await uploadTask;

      // Remove task from map
      _uploadTasks.remove(remotePath);

      // Get download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      _uploadTasks.remove(remotePath);
      if (e.code == "canceled") {
        throw Exception("Téléchargement annulé");
      }
      throw Exception(
        "Erreur lors du téléchargement: ${e.message ?? e.code}",
      );
    } catch (e) {
      _uploadTasks.remove(remotePath);
      throw Exception("Erreur lors du téléchargement: $e");
    }
  }

  @override
  Future<void> cancelUpload(String taskId) async {
    final UploadTask? task = _uploadTasks[taskId];
    if (task != null) {
      try {
        await task.cancel();
        _uploadTasks.remove(taskId);
      } catch (e) {
        throw Exception("Erreur lors de l'annulation: $e");
      }
    }
  }

  @override
  Future<void> downloadFile({
    required String url,
    required String localPath,
    required void Function(double progress) onProgress,
  }) async {
    try {
      final Reference ref = _storage.refFromURL(url);
      final File file = File(localPath);

      // Create parent directory if it doesn't exist
      await file.parent.create(recursive: true);

      final DownloadTask downloadTask = ref.writeToFile(file);

      // Listen to download progress
      downloadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final double progress =
            snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      await downloadTask;
    } on FirebaseException catch (e) {
      if (e.code == "canceled") {
        throw Exception("Téléchargement annulé");
      }
      throw Exception(
        "Erreur lors du téléchargement: ${e.message ?? e.code}",
      );
    } catch (e) {
      throw Exception("Erreur lors du téléchargement: $e");
    }
  }
}
