import "dart:io";

import "package:dartz/dartz.dart";
import "package:depotcamp/chat/data/datasources/file_picker_data_source.dart";
import "package:depotcamp/chat/data/datasources/storage_data_source.dart";
import "package:depotcamp/chat/domain/repository/chat_repository.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:path/path.dart" as path_helper;

class ChatRepositoryImpl implements ChatRepository {
  final StorageDataSource _storageDataSource;
  final FilePickerDataSource _filePickerDataSource;

  ChatRepositoryImpl({
    required StorageDataSource storageDataSource,
    required FilePickerDataSource filePickerDataSource,
  })  : _storageDataSource = storageDataSource,
        _filePickerDataSource = filePickerDataSource;

  @override
  Future<Either<Failure, String>> uploadAttachment({
    required String localPath,
    required String clientUid,
    required String messageId,
    required void Function(double progress) onProgress,
    String? fileName,
  }) async {
    try {
      final File file = File(localPath);
      if (!await file.exists()) {
        return const Left(
          UnknownFailure(message: "Le fichier n'existe pas"),
        );
      }

      // Use custom fileName if provided, otherwise extract from path
      final String finalFileName = fileName ?? path_helper.basename(localPath);
      final String remotePath = "chats/$clientUid/$messageId/$finalFileName";

      final String downloadUrl = await _storageDataSource.uploadFile(
        localPath: localPath,
        remotePath: remotePath,
        onProgress: onProgress,
      );

      return Right(downloadUrl);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, void>> cancelUpload(String remotePath) async {
    try {
      await _storageDataSource.cancelUpload(remotePath);
      return const Right(null);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, List<String>>> pickImages() async {
    try {
      final List<String> images = await _filePickerDataSource.pickImages(
        
      );
      return Right(images);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String?>> pickVideo() async {
    try {
      final String? videoPath = await _filePickerDataSource.pickVideo();
      return Right(videoPath);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String?>> pickFile() async {
    try {
      final String? filePath = await _filePickerDataSource.pickFile();
      return Right(filePath);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }
}
