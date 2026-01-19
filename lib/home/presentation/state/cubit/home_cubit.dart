import "dart:async";
import "dart:io";

import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:depotcamp/chat/domain/usecases/cancel_upload.dart";
import "package:depotcamp/chat/domain/usecases/pick_file.dart";
import "package:depotcamp/chat/domain/usecases/pick_images.dart";
import "package:depotcamp/chat/domain/usecases/pick_video.dart";
import "package:depotcamp/chat/domain/usecases/upload_attachment.dart";
import "package:depotcamp/chat/domain/utils/video_thumbnail_generator.dart";
import "package:depotcamp/chat/domain/validators/attachment_validator.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";
import "package:depotcamp/home/domain/entities/params.dart";
import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/usecases/accept_immediate_sell.dart";
import "package:depotcamp/home/domain/usecases/boost_sell_price.dart";
import "package:depotcamp/home/domain/usecases/get_chat_metadata.dart";
import "package:depotcamp/home/domain/usecases/get_client_notifications.dart";
import "package:depotcamp/home/domain/usecases/mark_chat_as_read.dart";
import "package:depotcamp/home/domain/usecases/mark_notification_read_by_client.dart";
import "package:depotcamp/home/domain/usecases/send_message.dart";
import "package:depotcamp/home/domain/usecases/set_mode.dart";
import "package:depotcamp/home/domain/usecases/update_referrals.dart";
import "package:depotcamp/home/domain/usecases/update_sell_price.dart";
import "package:depotcamp/home/domain/usecases/watch_client.dart";
import "package:depotcamp/home/domain/usecases/watch_messages.dart";
import "package:depotcamp/home/domain/usecases/watch_notifications.dart";
import "package:depotcamp/home/domain/usecases/watch_price_gauge.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:depotcamp/login/domain/entities/user_entity.dart";
import "package:depotcamp/login/domain/usecases/get_current_user.dart";
import "package:flutter/cupertino.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:path/path.dart" as path_helper;
import "package:uuid/uuid.dart";

class HomeCubit extends Cubit<HomeState> {
  final UseCaseWatchClient _useCaseWatchClient;
  final UseCaseWatchMessages _useCaseWatchMessages;
  final UseCaseGetChatMetadata _useCaseGetChatMetadata;
  final UseCaseMarkChatAsRead _useCaseMarkChatAsRead;
  final UseCaseSendMessage _useCaseSendMessage;
  final UseCaseSetMode _useCaseSetMode;
  final UseCaseUpdateReferrals _useCaseUpdateReferrals;
  final UseCaseUpdateSellPrice _useCaseUpdateSellPrice;
  final UseCaseAcceptImmediateSell _useCaseAcceptImmediateSell;
  final UseCaseGetClientNotifications _useCaseGetClientNotifications;
  final UseCaseMarkNotificationReadByClient _useCaseMarkNotificationReadByClient;
  final UseCaseWatchNotifications _useCaseWatchNotifications;
  final UseCaseGetCurrentUser _useCaseGetCurrentUser;
  final UseCasePickImages _useCasePickImages;
  final UseCasePickVideo _useCasePickVideo;
  final UseCasePickFile _useCasePickFile;
  final UseCaseUploadAttachment _useCaseUploadAttachment;
  final UseCaseCancelUpload _useCaseCancelUpload;
  final UseCaseWatchPriceGauge _useCaseWatchPriceGauge;
  final UseCaseBoostSellPrice _useCaseBoostSellPrice;

  StreamSubscription<Client?>? _clientSubscription;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;
  StreamSubscription<ChatMetadata?>? _metadataSubscription;
  StreamSubscription<List<NotificationEntity>>? _notificationsSubscription;
  StreamSubscription<PriceGauge?>? _priceGaugeSubscription;

  // Track remote paths for each attachment upload (for cancellation)
  final Map<String, String> _attachmentRemotePaths = <String, String>{};

  HomeCubit({
    required UseCaseWatchClient useCaseWatchClient,
    required UseCaseWatchMessages useCaseWatchMessages,
    required UseCaseGetChatMetadata useCaseGetChatMetadata,
    required UseCaseMarkChatAsRead useCaseMarkChatAsRead,
    required UseCaseSendMessage useCaseSendMessage,
    required UseCaseSetMode useCaseSetMode,
    required UseCaseUpdateReferrals useCaseUpdateReferrals,
    required UseCaseUpdateSellPrice useCaseUpdateSellPrice,
    required UseCaseAcceptImmediateSell useCaseAcceptImmediateSell,
    required UseCaseGetClientNotifications useCaseGetClientNotifications,
    required UseCaseMarkNotificationReadByClient useCaseMarkNotificationReadByClient,
    required UseCaseWatchNotifications useCaseWatchNotifications,
    required UseCaseGetCurrentUser useCaseGetCurrentUser,
    required UseCasePickImages useCasePickImages,
    required UseCasePickVideo useCasePickVideo,
    required UseCasePickFile useCasePickFile,
    required UseCaseUploadAttachment useCaseUploadAttachment,
    required UseCaseCancelUpload useCaseCancelUpload,
    required UseCaseWatchPriceGauge useCaseWatchPriceGauge,
    required UseCaseBoostSellPrice useCaseBoostSellPrice,
  }) : _useCaseWatchClient = useCaseWatchClient,
       _useCaseWatchMessages = useCaseWatchMessages,
       _useCaseGetChatMetadata = useCaseGetChatMetadata,
       _useCaseMarkChatAsRead = useCaseMarkChatAsRead,
       _useCaseSendMessage = useCaseSendMessage,
       _useCaseSetMode = useCaseSetMode,
       _useCaseUpdateReferrals = useCaseUpdateReferrals,
       _useCaseUpdateSellPrice = useCaseUpdateSellPrice,
       _useCaseAcceptImmediateSell = useCaseAcceptImmediateSell,
       _useCaseGetClientNotifications = useCaseGetClientNotifications,
       _useCaseMarkNotificationReadByClient = useCaseMarkNotificationReadByClient,
       _useCaseWatchNotifications = useCaseWatchNotifications,
       _useCaseGetCurrentUser = useCaseGetCurrentUser,
       _useCasePickImages = useCasePickImages,
       _useCasePickVideo = useCasePickVideo,
       _useCasePickFile = useCasePickFile,
       _useCaseUploadAttachment = useCaseUploadAttachment,
       _useCaseCancelUpload = useCaseCancelUpload,
       _useCaseWatchPriceGauge = useCaseWatchPriceGauge,
       _useCaseBoostSellPrice = useCaseBoostSellPrice,
       super(HomeState());

  @override
  Future<void> close() {
    _clientSubscription?.cancel();
    _messagesSubscription?.cancel();
    _metadataSubscription?.cancel();
    _notificationsSubscription?.cancel();
    _priceGaugeSubscription?.cancel();
    return super.close();
  }

  void watchClient() {
    // Only set loading if we don't already have client data
    // This prevents showing loading indicator when re-initializing subscriptions
    if (state.client == null) {
      emit(state.copyWith(loading: true));
    }

    final String? uid = getCurrentUserId();
    if (uid == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }

    // Cancel any existing subscription
    _clientSubscription?.cancel();

    // Listen to the client stream
    _clientSubscription = _useCaseWatchClient(uid).listen(
      (Client? client) {
        debugPrint("client=$client");
        if (client != null) {
          emit(state.copyWith(client: client, loading: false));
          // Start watching notifications once client data is available
          watchNotifications();
          // Start watching price gauge configuration
          _watchPriceGauge();
        } else {
          emit(
            state.copyWith(alertFailure: "Client introuvable", loading: false),
          );
        }
      },
      onError: (error) {
        // Suppress permission-denied errors (expected for non-critical operations)
        final String errorMessage = error.toString().toLowerCase();
        if (!errorMessage.contains('permission') && 
            !errorMessage.contains('denied') &&
            !errorMessage.contains('permission-denied')) {
          // Only show non-permission errors
          emit(state.copyWith(alertFailure: error.toString(), loading: false));
        } else {
          // Just log permission errors, don't show to user
          debugPrint("⚠️ Firestore permission error (suppressed): $error");
          emit(state.copyWith(loading: false));
        }
      },
    );
  }

  void watchChat() {
    try {
      final String? uid = getCurrentUserId();
      if (uid == null) {
        emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
        return;
      }
      // Subscribe to messages
      _messagesSubscription?.cancel();
      _messagesSubscription = _useCaseWatchMessages(uid).listen(
        (List<ChatMessage> messages) {
          debugPrint("chatMessages: $messages");
          emit(state.copyWith(chatMessages: messages));
        },
        onError: (error) {
          debugPrint("chatMessages stream error: $error");
        },
      );

      // Subscribe to metadata
      _metadataSubscription?.cancel();
      _metadataSubscription = _useCaseGetChatMetadata(uid).listen(
        (ChatMetadata? metadata) {
          debugPrint("chatMetadata: $metadata");
          emit(state.copyWith(chatMetadata: metadata));
        },
        onError: (error) {
          debugPrint("chatMetadata stream error: $error");
        },
      );
    } catch (error) {
      debugPrint("loadChat error: $error");
    }
  }

  void watchNotifications() {
    try {
      final String? uid = getCurrentUserId();
      if (uid == null) {
        emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
        return;
      }

      // Get client data first to get email and vehicleStatus
      if (state.client == null) {
        debugPrint("watchNotifications: Client data not loaded yet");
        return;
      }

      final String clientEmail = state.client!.email;
      final String? vehicleStatus = state.client?.vehicleStatus.value;

      // Subscribe to notifications
      _notificationsSubscription?.cancel();
      _notificationsSubscription = _useCaseWatchNotifications(
        ParamsWatchNotifications(
          clientUid: uid,
          clientEmail: clientEmail,
          vehicleStatus: vehicleStatus,
        ),
      ).listen(
        (List<NotificationEntity> notifications) {
          debugPrint("notifications: ${notifications.length} items");
          emit(state.copyWith(
            notifications: notifications,
            loadingNotifications: false,
          ));
        },
        onError: (error) {
          // Suppress permission-denied errors (expected for non-critical operations)
          final String errorMessage = error.toString().toLowerCase();
          debugPrint("notifications stream error: $error");
          if (!errorMessage.contains('permission') && 
              !errorMessage.contains('denied') &&
              !errorMessage.contains('permission-denied')) {
            // Only show non-permission errors
            emit(state.copyWith(
              alertFailure: "Erreur de chargement des notifications",
              loadingNotifications: false,
            ));
          } else {
            // Just set loading to false for permission errors, don't show alert
            emit(state.copyWith(loadingNotifications: false));
          }
        },
      );
    } catch (error) {
      debugPrint("watchNotifications error: $error");
    }
  }

  Future<void> markChatAsRead() async {
    try {
      final String? uid = getCurrentUserId();
      if (uid == null) {
        emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
        return;
      }

      // Only mark as read if there are unread messages
      final ChatMetadata? metadata = state.chatMetadata;
      if (metadata == null || metadata.unreadCountForClient == 0) {
        debugPrint("markChatAsRead: No unread messages, skipping API call");
        return;
      }

      final Either<String, String> result = await _useCaseMarkChatAsRead(uid);
      result.fold(
        (String failure) => debugPrint("markChatAsRead: $failure"),
        (String success) => debugPrint("markChatAsRead: $success"),
      );
    } catch (error) {
      debugPrint("Error marking as read: $error");
    }
  }

  Future<void> sendMessage(String message) async {
    final UserEntity? user = getCurrentUser();
    if (user == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }
    emit(state.copyWith(sendingMessage: true));
    final Either<String, void> result = await _useCaseSendMessage(
      ParamsSendMessage(
        message: message,
        isSenderClient: true,
        clientUid: user.uid,
        senderUid: user.uid,
      ),
    );
    result.fold(
      (String failure) {
        debugPrint("sendMessage failure: $failure, message: $message");
        emit(state.copyWith(sendingMessage: false));
      },
      (void success) {
        debugPrint("sendMessage success: $message");
        emit(state.copyWith(sendingMessage: false));
      },
    );
  }

  String? getCurrentUserId() {
    final Either<String, UserEntity?> result = _useCaseGetCurrentUser();
    return result.fold(
      (String failure) => null,
      (UserEntity? user) => user?.uid,
    );
  }

  UserEntity? getCurrentUser() {
    final Either<String, UserEntity?> result = _useCaseGetCurrentUser();
    return result.fold((String failure) => null, (UserEntity? user) => user);
  }

  /// -----------------------
  /// 🔄 NEW METHODS
  /// -----------------------

  Future<void> updateSellPrice(double newPrice) async {
    final String? uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingSellPrice: true));

    final Either<String, String> result = await _useCaseUpdateSellPrice(
      ParamsUpdateSellPrice(uid: uid, newPrice: newPrice),
    );
    result.fold(
      (String failure) =>
          emit(state.copyWith(alertFailure: failure, updatingSellPrice: false)),
      (String success) =>
          emit(state.copyWith(alertSuccess: success, updatingSellPrice: false)),
    );
  }

  Future<void> acceptImmediateSell() async {
    final String? uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(acceptingImmediateSell: true));

    final Either<String, String> result = await _useCaseAcceptImmediateSell(
      uid,
    );
    result.fold(
      (String failure) => emit(
        state.copyWith(alertFailure: failure, acceptingImmediateSell: false),
      ),
      (String success) => emit(
        state.copyWith(alertSuccess: success, acceptingImmediateSell: false),
      ),
    );
  }

  Future<void> setMode({
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
  }) async {
    final String? uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingMode: true));

    final Either<String, String> result = await _useCaseSetMode(
      ParamsSetMode(
        uid: uid,
        isModeHivernage: isModeHivernage,
        isModeChargeComplete: isModeChargeComplete,
        isModeTestEtancheite: isModeTestEtancheite,
        lockNonScheduledVisitors: lockNonScheduledVisitors,
      ),
    );
    result.fold(
      (String failure) =>
          emit(state.copyWith(alertFailure: failure, updatingMode: false)),
      (String success) =>
          emit(state.copyWith(alertSuccess: success, updatingMode: false)),
    );
  }

  void clearAlerts() =>
      emit(state.copyWith(alertFailure: null, alertSuccess: null));

  Future<void> updateReferralPlates(List<String> referrals) async {
    final String? uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingReferrals: true));
    final Either<String, String> result = await _useCaseUpdateReferrals(
      ParamsUpdateReferrals(uid: uid, referrals: referrals),
    );
    result.fold(
      (String failure) =>
          emit(state.copyWith(alertFailure: failure, updatingReferrals: false)),
      (String success) =>
          emit(state.copyWith(alertSuccess: success, updatingReferrals: false)),
    );
  }

  Future<void> getClientNotifications() async {
    final String? uid = getCurrentUserId();
    if (uid == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }

    emit(state.copyWith(loadingNotifications: true));

    final Either<String, List<NotificationEntity>> result =
        await _useCaseGetClientNotifications(uid);

    result.fold(
      (String failure) {
        debugPrint("getClientNotifications failure: $failure");
        emit(
          state.copyWith(alertFailure: failure, loadingNotifications: false),
        );
      },
      (List<NotificationEntity> notifications) {
        debugPrint(
          "getClientNotifications success: ${notifications.length} notifications",
        );
        emit(
          state.copyWith(
            notifications: notifications,
            loadingNotifications: false,
          ),
        );
      },
    );
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    final String? uid = getCurrentUserId();
    if (uid == null) {
      debugPrint("markNotificationAsRead: User not connected");
      return;
    }

    final Either<String, String> result =
        await _useCaseMarkNotificationReadByClient(
      notificationId: notificationId,
      clientUid: uid,
    );

    result.fold(
      (String failure) {
        debugPrint("markNotificationAsRead failure: $failure");
        // Don't show error to user, just log it
      },
      (String success) {
        debugPrint("markNotificationAsRead success: $success");
        // Update the notification in the list to mark it as read locally
        final List<NotificationEntity> updatedNotifications =
            state.notifications.map((NotificationEntity notification) {
          if (notification.id == notificationId) {
            return notification.copyWith(readByClient: true);
          }
          return notification;
        }).toList();
        emit(state.copyWith(notifications: updatedNotifications));
      },
    );
  }

  /// -----------------------
  /// 📎 ATTACHMENT METHODS
  /// -----------------------

  /// Pick multiple images from gallery
  Future<List<AttachmentItem>?> pickImages() async {
    emit(state.copyWith(pickingAttachment: true));

    final Either<String, List<String>> result = await _useCasePickImages();

    emit(state.copyWith(pickingAttachment: false));

    return result.fold(
      (String error) {
        emit(state.copyWith(alertFailure: error));
        return null;
      },
      (List<String> imagePaths) async {
        if (imagePaths.isEmpty) {
          return null;
        }

        // Validate images
        final String? validationError =
            await AttachmentValidator.validateImages(imagePaths);
        if (validationError != null) {
          emit(state.copyWith(alertFailure: validationError));
          return null;
        }

        // Create AttachmentItem for each image
        final List<AttachmentItem> attachments = <AttachmentItem>[];
        for (final String imagePath in imagePaths) {
          final File file = File(imagePath);
          final int fileSize = await file.length();
          final String fileName = path_helper.basename(imagePath);

          attachments.add(
            AttachmentItem(
              id: const Uuid().v4(),
              localPath: imagePath,
              type: AttachmentType.image,
              fileName: fileName,
              fileSize: fileSize,
            ),
          );
        }

        return attachments;
      },
    );
  }

  /// Pick a single video from gallery
  Future<AttachmentItem?> pickVideo() async {
    emit(state.copyWith(pickingAttachment: true));

    final Either<String, String?> result = await _useCasePickVideo();

    emit(state.copyWith(pickingAttachment: false));

    return result.fold(
      (String error) {
        emit(state.copyWith(alertFailure: error));
        return null;
      },
      (String? videoPath) async {
        if (videoPath == null) {
          return null;
        }

        // Validate video
        final String? validationError = await AttachmentValidator.validateAttachment(
          videoPath,
          AttachmentType.video,
        );
        if (validationError != null) {
          emit(state.copyWith(alertFailure: validationError));
          return null;
        }

        final File file = File(videoPath);
        final int fileSize = await file.length();
        final String fileName = path_helper.basename(videoPath);

        return AttachmentItem(
          id: const Uuid().v4(),
          localPath: videoPath,
          type: AttachmentType.video,
          fileName: fileName,
          fileSize: fileSize,
        );
      },
    );
  }

  /// Pick any file from device
  Future<AttachmentItem?> pickFile() async {
    emit(state.copyWith(pickingAttachment: true));

    final Either<String, String?> result = await _useCasePickFile();

    emit(state.copyWith(pickingAttachment: false));

    return result.fold(
      (String error) {
        emit(state.copyWith(alertFailure: error));
        return null;
      },
      (String? filePath) async {
        if (filePath == null) {
          return null;
        }

        // Detect file type
        final AttachmentType type =
            AttachmentValidator.detectAttachmentType(filePath);

        // Validate file
        final String? validationError = await AttachmentValidator.validateAttachment(
          filePath,
          type,
        );
        if (validationError != null) {
          emit(state.copyWith(alertFailure: validationError));
          return null;
        }

        final File file = File(filePath);
        final int fileSize = await file.length();
        final String fileName = path_helper.basename(filePath);

        return AttachmentItem(
          id: const Uuid().v4(),
          localPath: filePath,
          type: type,
          fileName: fileName,
          fileSize: fileSize,
        );
      },
    );
  }

  /// Upload and send an attachment
  Future<void> sendAttachment(AttachmentItem attachment) async {
    final String? uid = getCurrentUserId();
    if (uid == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }

    // Generate unique message ID
    final String messageId = const Uuid().v4();

    // Store remote path for potential cancellation
    final String fileName = path_helper.basename(attachment.localPath);
    final String remotePath = "chats/$uid/$messageId/$fileName";
    _attachmentRemotePaths[attachment.id] = remotePath;

    // Add to uploading list
    final List<AttachmentItem> updatedList = <AttachmentItem>[
      ...state.attachmentsBeingUploaded,
      attachment.copyWith(isUploading: true, uploadProgress: 0.0),
    ];
    emit(state.copyWith(attachmentsBeingUploaded: updatedList));

    // Upload file
    final Either<String, String> uploadResult = await _useCaseUploadAttachment(
      ParamsUploadAttachment(
        localPath: attachment.localPath,
        clientUid: uid,
        messageId: messageId,
        onProgress: (double progress) {
          _updateUploadProgress(attachment.id, progress);
        },
      ),
    );

    uploadResult.fold(
      (String error) {
        // Clean up remote path mapping
        _attachmentRemotePaths.remove(attachment.id);
        
        // Check if this was a cancellation (not an actual error)
        final bool wasCancelled = error.contains("annulé") || error.contains("canceled");
        
        if (wasCancelled) {
          // Cancellation is intentional - just remove from list, no error alert
          final List<AttachmentItem> updatedList = state.attachmentsBeingUploaded
              .where((AttachmentItem item) => item.id != attachment.id)
              .toList();
          emit(state.copyWith(attachmentsBeingUploaded: updatedList));
          debugPrint("Upload cancelled by user: ${attachment.id}");
        } else {
          // Actual error - update attachment with error and show error message
          final List<AttachmentItem> errorList =
              state.attachmentsBeingUploaded.map((AttachmentItem item) {
            if (item.id == attachment.id) {
              return item.copyWith(
                isUploading: false,
                errorMessage: error,
              );
            }
            return item;
          }).toList();
          emit(state.copyWith(
            attachmentsBeingUploaded: errorList,
            alertFailure: error,
          ));
        }
      },
      (String downloadUrl) async {
        // Check if upload was cancelled while in progress
        if (!state.attachmentsBeingUploaded.any((AttachmentItem item) => item.id == attachment.id)) {
          debugPrint("Upload was cancelled for attachment: ${attachment.id}");
          _attachmentRemotePaths.remove(attachment.id);
          return;
        }
        
        // File uploaded successfully
        debugPrint("═══════════════════════════════════════");
        debugPrint("✅ VIDEO FILE UPLOADED: $downloadUrl");
        debugPrint("═══════════════════════════════════════");
        
        String? thumbnailUrl;

        // Generate and upload thumbnail for videos
        if (attachment.type == AttachmentType.video) {
          debugPrint("═══════════════════════════════════════");
          debugPrint("🎬 VIDEO DETECTED - STARTING THUMBNAIL GENERATION");
          debugPrint("Video path: ${attachment.localPath}");
          debugPrint("Video type: ${attachment.type}");
          debugPrint("═══════════════════════════════════════");
          
          thumbnailUrl = await _generateAndUploadThumbnail(
            attachment.localPath,
            uid,
            messageId,
          );
          
          debugPrint("═══════════════════════════════════════");
          if (thumbnailUrl != null) {
            debugPrint("✅ ✅ ✅ THUMBNAIL SUCCESS: $thumbnailUrl");
          } else {
            debugPrint("❌ ❌ ❌ THUMBNAIL FAILED - NULL RETURNED");
          }
          debugPrint("═══════════════════════════════════════");
        } else {
          debugPrint("ℹ️ Not a video attachment, type: ${attachment.type}");
        }

        // Now send message via API
        debugPrint("═══════════════════════════════════════");
        debugPrint("📨 SENDING TO API");
        debugPrint("thumbnailUrl value: ${thumbnailUrl ?? 'NULL'}");
        debugPrint("═══════════════════════════════════════");
        final Either<String, void> sendResult = await _useCaseSendMessage(
          ParamsSendMessage(
            message: attachment.caption ?? "",
            isSenderClient: true,
            clientUid: uid,
            senderUid: uid,
            type: attachment.typeString,
            attachmentUrl: downloadUrl,
            attachmentFileName: attachment.fileName,
            attachmentFileSize: attachment.fileSize,
            thumbnailUrl: thumbnailUrl,
          ),
        );

        sendResult.fold(
          (String error) {
            // Clean up remote path mapping
            _attachmentRemotePaths.remove(attachment.id);
            
            // API call failed - update attachment with error and show error message
            final List<AttachmentItem> errorList =
                state.attachmentsBeingUploaded.map((AttachmentItem item) {
              if (item.id == attachment.id) {
                return item.copyWith(
                  isUploading: false,
                  errorMessage: "Échec de l'envoi: $error",
                );
              }
              return item;
            }).toList();
            emit(state.copyWith(
              attachmentsBeingUploaded: errorList,
              alertFailure: error,
            ));
          },
          (_) {
            // Clean up remote path mapping
            _attachmentRemotePaths.remove(attachment.id);
            
            // Success - remove from uploading list (NO success message)
            final List<AttachmentItem> completedList =
                state.attachmentsBeingUploaded
                    .where((AttachmentItem item) => item.id != attachment.id)
                    .toList();
            emit(state.copyWith(attachmentsBeingUploaded: completedList));
          },
        );
      },
    );
  }

  /// Update upload progress for an attachment
  void _updateUploadProgress(String attachmentId, double progress) {
    final List<AttachmentItem> updatedList =
        state.attachmentsBeingUploaded.map((AttachmentItem item) {
      if (item.id == attachmentId) {
        return item.copyWith(uploadProgress: progress);
      }
      return item;
    }).toList();
    emit(state.copyWith(attachmentsBeingUploaded: updatedList));
  }

  /// Cancel an attachment upload
  Future<void> cancelAttachmentUpload(String attachmentId) async {
    // Get the remote path for this attachment
    final String? remotePath = _attachmentRemotePaths[attachmentId];
    
    if (remotePath != null) {
      // Cancel the actual Firebase upload
      try {
        await _useCaseCancelUpload(remotePath);
        debugPrint("✅ Upload cancelled successfully for: $attachmentId");
      } catch (e) {
        debugPrint("❌ Error cancelling upload: $e");
      }
      
      // Clean up remote path mapping
      _attachmentRemotePaths.remove(attachmentId);
    }
    
    // Remove from uploading list
    final List<AttachmentItem> updatedList = state.attachmentsBeingUploaded
        .where((AttachmentItem item) => item.id != attachmentId)
        .toList();
    emit(state.copyWith(attachmentsBeingUploaded: updatedList));
  }

  /// Generate thumbnail for video and upload it
  Future<String?> _generateAndUploadThumbnail(
    String videoPath,
    String clientUid,
    String messageId,
  ) async {
    try {
      debugPrint("📸 Starting thumbnail generation for video: $videoPath");
      
      // Generate thumbnail from video
      final String? thumbnailPath =
          await VideoThumbnailGenerator.generateThumbnail(videoPath);

      if (thumbnailPath == null) {
        debugPrint("❌ Failed to generate thumbnail - thumbnailPath is null");
        return null;
      }

      debugPrint("✅ Thumbnail generated at: $thumbnailPath");
      
      // Verify thumbnail file exists
      final File thumbnailFile = File(thumbnailPath);
      if (!await thumbnailFile.exists()) {
        debugPrint("❌ Thumbnail file does not exist at path: $thumbnailPath");
        return null;
      }
      
      final int fileSize = await thumbnailFile.length();
      debugPrint("✅ Thumbnail file exists, size: ${fileSize} bytes");

      // Upload thumbnail to Storage
      final String thumbnailFileName = "thumbnail_$messageId.jpg";
      debugPrint("📤 Uploading thumbnail as: $thumbnailFileName");
      
      final Either<String, String> uploadResult = await _useCaseUploadAttachment(
        ParamsUploadAttachment(
          localPath: thumbnailPath,
          clientUid: clientUid,
          messageId: messageId,
          fileName: thumbnailFileName,
          onProgress: (double progress) {
            debugPrint("📊 Thumbnail upload progress: ${(progress * 100).toInt()}%");
          },
        ),
      );

      // Delete temporary thumbnail file
      debugPrint("🗑️ Deleting temporary thumbnail file");
      await VideoThumbnailGenerator.deleteThumbnail(thumbnailPath);

      return uploadResult.fold(
        (String error) {
          debugPrint("❌ Failed to upload thumbnail: $error");
          return null;
        },
        (String url) {
          debugPrint("✅ Thumbnail uploaded successfully: $url");
          return url;
        },
      );
    } catch (e, stackTrace) {
      debugPrint("❌ Error in thumbnail generation/upload: $e");
      debugPrint("Stack trace: $stackTrace");
      return null;
    }
  }

  /// Watch price gauge configuration
  void _watchPriceGauge() {
    debugPrint("🔄 Starting to watch price gauge...");
    _priceGaugeSubscription?.cancel();

    _priceGaugeSubscription = _useCaseWatchPriceGauge().listen(
      (PriceGauge? gauge) {
        if (gauge == null) {
          debugPrint("⚠️ Price gauge is NULL - Firestore document might not exist");
          debugPrint("⚠️ Create /config/priceGauge in Firestore to see the gauge UI");
        } else {
          debugPrint("✅ Price gauge loaded successfully!");
          debugPrint("📊 Boost percentage: ${gauge.boostPercentage}%");
          debugPrint("📊 Number of levels: ${gauge.levels.length}");
        }
        emit(state.copyWith(priceGauge: gauge));
      },
      onError: (error) {
        debugPrint("❌ Error watching price gauge: $error");
      },
    );
  }

  /// Boost sell price by configured percentage
  Future<void> boostSellPrice() async {
    final String? uid = getCurrentUserId();
    if (uid == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }

    emit(state.copyWith(boostingSellPrice: true));

    final Either<Failure, String> result = await _useCaseBoostSellPrice(uid);

    result.fold(
      (Failure failure) {
        emit(
          state.copyWith(
            boostingSellPrice: false,
            alertFailure: failure.message ?? "Erreur lors du boost du prix",
          ),
        );
      },
      (String success) {
        emit(
          state.copyWith(
            boostingSellPrice: false,
            alertSuccess: success,
          ),
        );
      },
    );
  }
}
