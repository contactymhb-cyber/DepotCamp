import "package:depotcamp/chat/data/datasources/file_picker_data_source.dart";
import "package:depotcamp/chat/data/datasources/file_picker_data_source_impl.dart";
import "package:depotcamp/chat/data/datasources/media_cache_manager.dart";
import "package:depotcamp/chat/data/datasources/storage_data_source.dart";
import "package:depotcamp/chat/data/datasources/storage_data_source_impl.dart";
import "package:depotcamp/chat/data/repository/chat_repository_impl.dart";
import "package:depotcamp/chat/domain/repository/chat_repository.dart";
import "package:depotcamp/chat/domain/usecases/cancel_upload.dart";
import "package:depotcamp/chat/domain/usecases/pick_file.dart";
import "package:depotcamp/chat/domain/usecases/pick_images.dart";
import "package:depotcamp/chat/domain/usecases/pick_video.dart";
import "package:depotcamp/chat/domain/usecases/upload_attachment.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:get_it/get_it.dart";

void injectChatDependencies(GetIt getIt) {
  // Data sources
  getIt.registerLazySingleton<StorageDataSource>(
    () => StorageDataSourceImpl(
      storage: getIt<FirebaseStorage>(),
    ),
  );

  getIt.registerLazySingleton<FilePickerDataSource>(
    FilePickerDataSourceImpl.new,
  );

  getIt.registerLazySingleton<MediaCacheManager>(
    MediaCacheManager.new,
  );

  // Repository
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      storageDataSource: getIt<StorageDataSource>(),
      filePickerDataSource: getIt<FilePickerDataSource>(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<UseCaseUploadAttachment>(
    () => UseCaseUploadAttachment(
      repository: getIt<ChatRepository>(),
    ),
  );

  getIt.registerLazySingleton<UseCaseCancelUpload>(
    () => UseCaseCancelUpload(
      repository: getIt<ChatRepository>(),
    ),
  );

  getIt.registerLazySingleton<UseCasePickImages>(
    () => UseCasePickImages(
      repository: getIt<ChatRepository>(),
    ),
  );

  getIt.registerLazySingleton<UseCasePickVideo>(
    () => UseCasePickVideo(
      repository: getIt<ChatRepository>(),
    ),
  );

  getIt.registerLazySingleton<UseCasePickFile>(
    () => UseCasePickFile(
      repository: getIt<ChatRepository>(),
    ),
  );
}
