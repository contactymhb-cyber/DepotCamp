import 'dart:async';
import 'dart:developer' as developer;

import 'package:dartz/dartz.dart';
import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/admin_repository.dart';
import 'package:depotcamp_backoffice/repository/anomaly.dart' as repo;
import 'package:depotcamp_backoffice/repository/attachment_item.dart';
import 'package:depotcamp_backoffice/repository/auth_repository.dart';
import 'package:depotcamp_backoffice/repository/chat_conversation.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/repository/notification.dart' as repo;
import 'package:depotcamp_backoffice/repository/offer.dart' as repo;
import 'package:depotcamp_backoffice/repository/scheduled_notification.dart' as repo;
import 'package:depotcamp_backoffice/repository/price_gauge.dart';
import 'package:depotcamp_backoffice/repository/price_level.dart';
import 'package:depotcamp_backoffice/services/file_picker_service.dart';
import 'package:depotcamp_backoffice/services/storage_service.dart';
import 'package:depotcamp_backoffice/services/video_thumbnail_generator.dart';
import 'package:depotcamp_backoffice/ui/dialogs/dialog_select_vehicle_location.dart';
import 'package:depotcamp_backoffice/ui/widgets/attachment_preview_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'client_state.dart';

class ClientCubit extends Cubit<ClientState> {
  ClientCubit({
    required ClientRepository clientRepository,
    required AuthRepository authRepository,
  }) : _clientRepository = clientRepository,
       _authRepository = authRepository,
       super(const ClientState());

  StreamSubscription<List<Client>>? _subscriptionClients;
  StreamSubscription<List<repo.Notification>>? _subscriptionNotifications;
  StreamSubscription<List<ChatConversation>>? _chatsSubscription;
  StreamSubscription? _priceGaugeSubscription;

  @override
  Future<void> close() async {
    await _subscriptionClients?.cancel();
    await _subscriptionNotifications?.cancel();
    await _chatsSubscription?.cancel();
    await _priceGaugeSubscription?.cancel();
    await super.close();
  }

  final ClientRepository _clientRepository;
  final AuthRepository _authRepository;

  void watchClients() {
    _subscriptionClients =
        _clientRepository.watchClients().listen((List<Client> clients) {
          // Don't auto-select the first client - keep current selection or null
          final Client? selectedClient = clients.isEmpty
              ? null
              : state.selectedClient == null
              ? null // Changed: Don't auto-select first client
              : clients
                    .where((item) => item.id == state.selectedClient!.id)
                    .firstOrNull; // Changed: Don't fallback to first client if current selection is removed
          emit(
            state.copyWith(clients: clients, selectedClient: selectedClient),
          );
        })..onError((error) {
          developer.log('Error watching clients: $error');
          emit(state.copyWith(clients: [], selectedClient: null));
        });
  }

  void watchNotifications() {
    _subscriptionNotifications =
        _clientRepository.watchNotifications().listen((
          List<repo.Notification> notifications,
        ) {
          // developer.log('Notifications received: $notifications');
          emit(state.copyWith(notifications: notifications));
        })..onError((error) {
          developer.log('Error watching notifications: error');
          emit(state.copyWith(notifications: []));
        });
  }

  void watchChats() {
    try {
      _chatsSubscription?.cancel();
      _chatsSubscription = _clientRepository.watchClientsChats().listen(
        (conversations) {
          // debugPrint("conversations: $conversations");
          ChatConversation? selectedChat;
          if (state.selectedClient != null) {
            selectedChat = getClientConversationFromList(
              state.selectedClient!,
              conversations,
            );
          }
          emit(
            state.copyWith(
              conversations: conversations,
              selectedChat: selectedChat,
            ),
          );
        },
        onError: (error) {
          debugPrint("conversations stream error: $error");
        },
      );
    } catch (error) {
      debugPrint("loadChat error: $error");
    }
  }

  void selectClient(Client client) async {
    final ChatConversation? selectedChat = getClientConversation(client);
    emit(
      state.copyWith(
        selectedClient: client,
        selectedChat: selectedChat,
        selectedTabIndex: 0,
      ),
    );
    
    // Immediately mark chat as read when selecting a client with unread messages
    if (selectedChat != null && 
        selectedChat.metadata.unreadCountForSupport > 0) {
      // Small delay to ensure UI has updated
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Get environment from the context where this is called
      // This will be called from the UI, so environment should be available
      try {
        // The mark as read will be called from the UI layer with proper environment
        debugPrint('Client selected with ${selectedChat.metadata.unreadCountForSupport} unread messages');
      } catch (e) {
        debugPrint('Error in selectClient: $e');
      }
    }
  }

  Future<void> updateClient({
    required Environment environment,
    String? firstName,
    String? lastName,
    String? phone,
    String? password,
    String? vehicleStatus,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehiclePlate,
    String? sellPrice,
    String? offerPrice,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
    String? referralPlate1,
    String? referralPlate2,
    String? referralPlate3,
  }) async {
    if (state.selectedClient == null) {
      emit(state.copyWith(alertFailure: 'Aucun client sélectionné'));
      return;
    }

    // Optimistically update the UI
    final updatedClient = state.selectedClient!.copyWith(
      firstName: firstName ?? state.selectedClient!.firstName,
      lastName: lastName ?? state.selectedClient!.lastName,
      phone: phone ?? state.selectedClient!.phone,
      password: password ?? state.selectedClient!.password,
      vehicleStatus: vehicleStatus != null
          ? VehicleStatus.values.firstWhere(
              (e) => e.name == vehicleStatus,
              orElse: () => state.selectedClient!.vehicleStatus,
            )
          : state.selectedClient!.vehicleStatus,
      vehicleBrand: vehicleBrand ?? state.selectedClient!.vehicleBrand,
      vehicleModel: vehicleModel ?? state.selectedClient!.vehicleModel,
      vehiclePlate: vehiclePlate ?? state.selectedClient!.vehiclePlate,
      sellPrice: sellPrice != null
          ? double.tryParse(sellPrice) ?? state.selectedClient!.sellPrice
          : state.selectedClient!.sellPrice,
      immediateSellPrice: offerPrice != null
          ? double.tryParse(offerPrice) ??
                state.selectedClient!.immediateSellPrice
          : state.selectedClient!.immediateSellPrice,
      isModeHivernage: isModeHivernage ?? state.selectedClient!.isModeHivernage,
      isModeChargeComplete:
          isModeChargeComplete ?? state.selectedClient!.isModeChargeComplete,
      isModeTestEtancheite:
          isModeTestEtancheite ?? state.selectedClient!.isModeTestEtancheite,
      lockNonScheduledVisitors:
          lockNonScheduledVisitors ?? state.selectedClient!.lockNonScheduledVisitors,
      referralPlate1: referralPlate1 ?? state.selectedClient!.referralPlate1,
      referralPlate2: referralPlate2 ?? state.selectedClient!.referralPlate2,
      referralPlate3: referralPlate3 ?? state.selectedClient!.referralPlate3,
    );

    final updatedClients = state.clients
        .map((c) => c.id == updatedClient.id ? updatedClient : c)
        .toList();

    emit(
      state.copyWith(selectedClient: updatedClient, clients: updatedClients),
    );

    final Either<String, String> result = await _clientRepository.updateClient(
      environment: environment,
      email: state.selectedClient!.email,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      password: password,
      vehicleStatus: vehicleStatus,
      vehicleBrand: vehicleBrand,
      vehicleModel: vehicleModel,
      vehiclePlate: vehiclePlate,
      sellPrice: sellPrice,
      offerPrice: offerPrice,
      isModeHivernage: isModeHivernage,
      isModeChargeComplete: isModeChargeComplete,
      isModeTestEtancheite: isModeTestEtancheite,
      lockNonScheduledVisitors: lockNonScheduledVisitors,
      referralPlate1: referralPlate1,
      referralPlate2: referralPlate2,
      referralPlate3: referralPlate3,
    );

    result.fold((String failure) {
      // Revert changes on failure
      final revertedClients = state.clients
          .map(
            (c) => c.id == state.selectedClient!.id ? state.selectedClient! : c,
          )
          .toList();
      emit(
        state.copyWith(
          alertFailure: failure,
          selectedClient: state.selectedClient,
          clients: revertedClients,
        ),
      );
    }, (String success) => emit(state.copyWith(alertSuccess: success)));
  }

  void updateSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<void> deleteClient(Environment environment, String email) async {
    final updatedClients = state.clients
        .where((c) => c.email != email)
        .toList();
    emit(
      state.copyWith(
        clients: updatedClients,
        selectedClient: null, // Changed: Don't auto-select after deletion
      ),
    );
    final Either<String, String> result = await _clientRepository.deleteClient(
      environment: environment,
      email: email,
    );
    result.fold(
      (String failure) => emit(state.copyWith(alertFailure: failure)),
      (String success) => emit(state.copyWith(alertSuccess: success)),
    );
  }

  void selectTab(int index) {
    emit(state.copyWith(selectedTabIndex: index));
  }

  void setGroupNotificationTarget(repo.NotificationTarget target) {
    emit(state.copyWith(groupNotificationTarget: target));
  }

  void updateNotificationSearchQuery(String query) {
    emit(state.copyWith(notificationSearchQuery: query));
  }

  Future<void> updateImmediateSellOffer(
    Environment environment,
    Client client,
    double newPrice,
  ) async {
    final updatedClient = client.copyWith(immediateSellPrice: newPrice);
    final newUpdatedList = state.clients
        .map((c) => c.id == updatedClient.id ? updatedClient : c)
        .toList();
    emit(
      state.copyWith(selectedClient: updatedClient, clients: newUpdatedList),
    );
    final Either<String, String> result = await _clientRepository
        .updateImmediateSellPrice(
          environment: environment,
          email: client.email,
          newPrice: newPrice,
        );
    result.fold(
      (String failure) => emit(state.copyWith(alertFailure: failure)),
      (String success) => emit(state.copyWith(alertSuccess: success)),
    );
  }

  void clearAlerts() =>
      emit(state.copyWith(alertFailure: null, alertSuccess: null));

  void clearSuccessStatuses() => emit(
    state.copyWith(
      groupNotificationSentSuccessfully: false,
      clientNotificationSentSuccessfully: false,
    ),
  );

  void emitAddClientFailure(String failure) =>
      emit(state.copyWith(alertFailure: failure));

  void emitAddClientSuccess(String success) =>
      emit(state.copyWith(alertSuccess: success));

  Future<void> sendClientNotification({
    required Environment environment,
    required String title,
    required String message,
  }) async {
    emit(state.copyWith(sendingClientNotification: true));
    final Either<String, String> result = await _clientRepository.notifyClient(
      environment: environment,
      email: state.selectedClient!.email,
      title: title,
      message: message,
    );
    result.fold(
      (String failure) => emit(
        state.copyWith(
          alertFailure: failure,
          sendingClientNotification: false,
          clientNotificationSentSuccessfully: false,
        ),
      ),
      (String success) => emit(
        state.copyWith(
          alertSuccess: success,
          sendingClientNotification: false,
          clientNotificationSentSuccessfully: true,
        ),
      ),
    );
  }

  Future<void> sendGroupNotification({
    required Environment environment,
    required String title,
    required String message,
  }) async {
    emit(state.copyWith(sendingGroupNotification: true));
    final Either<String, String> result = await _clientRepository.notifyGroup(
      environment: environment,
      title: title,
      message: message,
      group: state.groupNotificationTarget,
    );
    result.fold(
      (String failure) => emit(
        state.copyWith(
          alertFailure: failure,
          sendingGroupNotification: false,
          groupNotificationSentSuccessfully: false,
        ),
      ),
      (String success) => emit(
        state.copyWith(
          alertSuccess: success,
          sendingGroupNotification: false,
          groupNotificationSentSuccessfully: true,
        ),
      ),
    );
  }

  Future<void> changePassword({
    required Environment environment,
    required String oldPassword,
    required String newPassword,
  }) async {
    final Either<String, String> result = await _authRepository.changePassword(
      environment: environment,
      oldPassword: oldPassword,
      newPassword: newPassword,
    );

    result.fold(
      (String failure) => emit(state.copyWith(alertFailure: failure)),
      (String message) => emit(state.copyWith(alertSuccess: message)),
    );
  }

  Future<void> updateClientVehicleLocation({
    required Environment environment,
    required Location location,
  }) async {
    if (state.selectedClient == null) return;
    final updatedClient = state.selectedClient!.copyWith(
      vehicleLocationLat: location.lat.toString(),
      vehicleLocationLng: location.lng.toString(),
    );
    emit(state.copyWith(selectedClient: updatedClient));
    final Either<String, String> result = await _clientRepository
        .updateClientVehicleLocation(
          environment: environment,
          email: state.selectedClient!.email,
          lat: location.lat,
          lng: location.lng,
        );
    result.fold(
      (String failure) => emit(state.copyWith(alertFailure: failure)),
      (String success) => emit(state.copyWith(alertSuccess: success)),
    );
  }

  Future<void> markChatAsReadBySupport(Environment environment) async {
    // Guard clauses
    if (state.selectedChat == null || state.selectedClient == null) {
      debugPrint('markChatAsReadBySupport: No chat or client selected');
      return;
    }

    final clientUid = state.selectedChat!.metadata.uid;
    final unreadCount = state.selectedChat!.metadata.unreadCountForSupport;

    // Skip if already read (no unread messages)
    if (unreadCount == 0) {
      debugPrint('markChatAsReadBySupport: Chat already read (0 unread messages)');
      return;
    }

    debugPrint('markChatAsReadBySupport: Marking chat $clientUid as read ($unreadCount unread messages)');

    try {
      final Either<String, String> result = await _clientRepository
          .markChatAsReadBySupport(
            environment: environment,
            clientUid: clientUid,
          );

      result.fold(
        (String failure) {
          debugPrint("markChatAsReadBySupport: FAILED - $failure");
          // Optionally show error to user
          // emit(state.copyWith(alertFailure: failure));
        },
        (String success) {
          debugPrint("markChatAsReadBySupport: SUCCESS - $success");
          // The Firestore stream will automatically update the UI
          // No need to manually update state here
        },
      );
    } catch (e) {
      debugPrint("markChatAsReadBySupport: EXCEPTION - $e");
      // Handle unexpected errors gracefully
    }
  }

  Future<void> sendChatMessage({
    required String message,
    required Environment environment,
  }) async {
    // Prevent concurrent sends or sending without a selected client
    if (state.selectedClient == null || message.isEmpty || state.sendingChatMessage) {
      return;
    }
    emit(state.copyWith(sendingChatMessage: true));
    try {
      final result = await _clientRepository.sendMessage(
        environment: environment,
        isSenderClient: false,
        clientUid: state.selectedClient!.id, // Use selectedClient.id instead of selectedChat
        message: message,
      );
      result.fold(
        (String failure) => emit(state.copyWith(sendingChatMessage: false)),
        (_) => emit(state.copyWith(sendingChatMessage: false)),
      );
    } catch (e) {
      debugPrint('Error sending chat message: $e');
      emit(state.copyWith(sendingChatMessage: false));
    }
  }

  ChatConversation? getClientConversation(Client client) {
    if (state.conversations.isEmpty) return null;
    ChatConversation? chat;
    for (final item in state.conversations) {
      if (item.metadata.uid == client.id) {
        chat = item;
        break;
      }
    }
    return chat;
  }

  ChatConversation? getClientConversationFromList(
    Client client,
    List<ChatConversation> list,
  ) {
    if (list.isEmpty) return null;
    ChatConversation? chat;
    for (final item in list) {
      if (item.metadata.uid == client.id) {
        chat = item;
        break;
      }
    }
    return chat;
  }

  // ========== Attachment Methods ==========

  final FilePickerService _filePickerService = FilePickerService();
  final StorageService _storageService = StorageService();

  /// Pick files and show preview dialog
  Future<void> pickAndShowAttachmentPreview(BuildContext context) async {
    debugPrint('=== pickAndShowAttachmentPreview called ===');
    
    if (state.selectedClient == null || state.selectedChat == null) {
      debugPrint('No client or chat selected');
      emit(state.copyWith(
        alertFailure: 'Veuillez sélectionner un client pour envoyer des fichiers',
      ));
      return;
    }

    try {
      debugPrint('Setting pickingAttachment to true');
      emit(state.copyWith(pickingAttachment: true));

      // Allow multiple file selection
      debugPrint('Calling file picker...');
      final attachments = await _filePickerService.pickFiles(
        allowMultiple: true,
      );

      debugPrint('File picker returned: ${attachments?.length ?? 0} files');
      emit(state.copyWith(pickingAttachment: false));

      if (attachments == null) {
        debugPrint('File picker returned null - user cancelled or error');
        // Don't show error if user just cancelled
        return;
      }

      if (attachments.isEmpty) {
        debugPrint('No valid attachments created - all files were filtered out');
        emit(state.copyWith(
          alertFailure: 'Aucun fichier valide. Vérifiez la console pour plus de détails.',
        ));
        
        // Show debug dialog
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Debug Info'),
              content: const Text(
                'Les fichiers ont été filtrés. Vérifiez:\n\n'
                '1. Ouvrez la console Chrome (F12)\n'
                '2. Regardez les logs détaillés\n'
                '3. Vérifiez si "bytes" est null\n'
                '4. Copiez tous les logs et envoyez-les',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        return;
      }

      debugPrint('Files selected: ${attachments.map((a) => a.fileName).join(", ")}');
      debugPrint('Context mounted: ${context.mounted}');

      // Show preview dialog
      if (context.mounted) {
        debugPrint('Showing preview dialog...');
        await AttachmentPreviewDialog.show(
          context,
          attachments: attachments,
          onSend: (attachments, caption) {
            debugPrint('onSend called with ${attachments.length} attachments');
            sendAttachments(
              attachments,
              caption: caption,
              environment: context.read<Environment>(),
            );
          },
        );
        debugPrint('Preview dialog closed');
      } else {
        debugPrint('Context not mounted, cannot show dialog');
        emit(state.copyWith(
          alertFailure: 'Erreur: contexte non disponible',
        ));
      }
    } catch (e, stackTrace) {
      emit(state.copyWith(
        pickingAttachment: false,
        alertFailure: 'Erreur lors de la sélection des fichiers: $e',
      ));
      debugPrint('Error picking attachment: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  /// Send attachments (upload and create messages)
  Future<void> sendAttachments(
    List<AttachmentItem> attachments, {
    String? caption,
    required Environment environment,
  }) async {
    // Prevent sending without a selected client or if already sending a message
    if (state.selectedClient == null || state.sendingChatMessage) {
      return;
    }

    for (int i = 0; i < attachments.length; i++) {
      final attachment = attachments[i];
      
      try {
        // For single attachment, use the caption. For multiple, no caption
        final messageCaption = attachments.length == 1 ? caption : null;
        
        // Add to uploading list with caption
        emit(state.copyWith(
          attachmentsBeingUploaded: [
            ...state.attachmentsBeingUploaded,
            attachment.copyWith(
              isUploading: true,
              caption: messageCaption,
            ),
          ],
        ));

        // Upload file to Firebase Storage
        final result = await _uploadAttachment(
          attachment,
          state.selectedClient!.id,
        );

        if (result == null) {
          // Upload failed
          _updateAttachmentProgress(
            attachment.id,
            errorMessage: 'Échec de l\'envoi',
          );
          continue;
        }

        final (downloadUrl, thumbnailUrl) = result;

        // Send message via API
        await _sendAttachmentMessage(
          environment: environment,
          type: _getMessageType(attachment.type),
          attachmentUrl: downloadUrl,
          attachmentFileName: attachment.fileName,
          attachmentFileSize: attachment.fileSize,
          thumbnailUrl: thumbnailUrl,
          caption: messageCaption,
        );

        // Remove from uploading list
        emit(state.copyWith(
          attachmentsBeingUploaded: state.attachmentsBeingUploaded
              .where((a) => a.id != attachment.id)
              .toList(),
        ));
      } catch (e) {
        debugPrint('Error sending attachment: $e');
        _updateAttachmentProgress(
          attachment.id,
          errorMessage: 'Erreur: ${e.toString()}',
        );
      }
    }
  }

  /// Upload attachment to Firebase Storage
  Future<(String downloadUrl, String? thumbnailUrl)?> _uploadAttachment(
    AttachmentItem attachment,
    String clientUid,
  ) async {
    try {
      final messageId = const Uuid().v4();
      final remotePath = 'chats/$clientUid/$messageId/${attachment.fileName}';

      // Upload file (handle both web and desktop)
      final String downloadUrl;
      if (kIsWeb && attachment.bytes != null) {
        // Web: Upload bytes
        downloadUrl = await _storageService.uploadBytes(
          bytes: attachment.bytes!,
          remotePath: remotePath,
          fileName: attachment.fileName,
          taskId: attachment.id,
          onProgress: (progress) {
            _updateAttachmentProgress(attachment.id, progress: progress);
          },
        );
      } else if (attachment.localPath.isNotEmpty) {
        // Desktop: Upload file
        downloadUrl = await _storageService.uploadFile(
          localPath: attachment.localPath,
          remotePath: remotePath,
          taskId: attachment.id,
          onProgress: (progress) {
            _updateAttachmentProgress(attachment.id, progress: progress);
          },
        );
      } else {
        throw Exception('No file path or bytes available for upload');
      }

      // Generate and upload thumbnail for videos
      String? thumbnailUrl;
      if (attachment.type == AttachmentType.video) {
        if (kIsWeb && attachment.bytes != null) {
          // Web: Generate thumbnail from bytes
          thumbnailUrl = await _generateAndUploadThumbnailWeb(
            attachment.bytes!,
            clientUid,
            messageId,
          );
        } else if (!kIsWeb && attachment.localPath.isNotEmpty) {
          // Desktop: Generate thumbnail from file path
          thumbnailUrl = await _generateAndUploadThumbnail(
            attachment.localPath,
            clientUid,
            messageId,
          );
        }
      }

      return (downloadUrl, thumbnailUrl);
    } catch (e) {
      debugPrint('Error uploading attachment: $e');
      return null;
    }
  }

  /// Generate and upload video thumbnail (Desktop)
  Future<String?> _generateAndUploadThumbnail(
    String videoPath,
    String clientUid,
    String messageId,
  ) async {
    try {
      // Generate thumbnail
      final thumbnailPath = await VideoThumbnailGenerator.generateThumbnail(
        videoPath,
      );

      if (thumbnailPath == null) {
        return null;
      }

      // Upload thumbnail
      final remotePath =
          'chats/$clientUid/$messageId/thumbnail_$messageId.jpg';
      final thumbnailUrl = await _storageService.uploadFile(
        localPath: thumbnailPath,
        remotePath: remotePath,
        onProgress: (_) {},
      );

      // Delete temporary thumbnail
      await VideoThumbnailGenerator.deleteThumbnail(thumbnailPath);

      return thumbnailUrl;
    } catch (e) {
      debugPrint('Error generating/uploading thumbnail: $e');
      return null;
    }
  }

  /// Generate and upload video thumbnail (Web)
  Future<String?> _generateAndUploadThumbnailWeb(
    Uint8List videoBytes,
    String clientUid,
    String messageId,
  ) async {
    try {
      debugPrint('Generating thumbnail from web video...');
      
      // Generate thumbnail from video bytes
      final thumbnailBytes = await VideoThumbnailGenerator.generateThumbnailFromBytes(
        videoBytes,
      );

      if (thumbnailBytes == null) {
        debugPrint('Failed to generate thumbnail');
        return null;
      }

      debugPrint('Thumbnail generated: ${thumbnailBytes.length} bytes');

      // Upload thumbnail
      final remotePath =
          'chats/$clientUid/$messageId/thumbnail_$messageId.jpg';
      final thumbnailUrl = await _storageService.uploadBytes(
        bytes: thumbnailBytes,
        remotePath: remotePath,
        fileName: 'thumbnail_$messageId.jpg',
        taskId: 'thumbnail_$messageId', // Separate task ID for thumbnail
        onProgress: (_) {}, // Don't track thumbnail upload progress
      );

      debugPrint('Thumbnail uploaded: $thumbnailUrl');
      return thumbnailUrl;
    } catch (e, stackTrace) {
      debugPrint('Error generating/uploading web thumbnail: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Send attachment message via API
  Future<void> _sendAttachmentMessage({
    required Environment environment,
    required String type,
    required String attachmentUrl,
    required String attachmentFileName,
    required int attachmentFileSize,
    String? thumbnailUrl,
    String? caption,
  }) async {
    final result = await _clientRepository.sendMessage(
      environment: environment,
      isSenderClient: false,
      clientUid: state.selectedClient!.id, // Use selectedClient.id instead of selectedChat
      message: caption ?? '',
      type: type,
      attachmentUrl: attachmentUrl,
      attachmentFileName: attachmentFileName,
      attachmentFileSize: attachmentFileSize,
      thumbnailUrl: thumbnailUrl,
    );

    result.fold(
      (failure) => debugPrint('Error sending attachment message: $failure'),
      (_) => debugPrint('Attachment message sent successfully'),
    );
  }

  void _updateAttachmentProgress(
    String attachmentId, {
    double? progress,
    String? errorMessage,
  }) {
    final updatedList = state.attachmentsBeingUploaded.map((a) {
      if (a.id == attachmentId) {
        return a.copyWith(
          uploadProgress: progress ?? a.uploadProgress,
          errorMessage: errorMessage,
        );
      }
      return a;
    }).toList();

    emit(state.copyWith(attachmentsBeingUploaded: updatedList));
  }

  String _getMessageType(AttachmentType type) {
    switch (type) {
      case AttachmentType.image:
        return 'image';
      case AttachmentType.video:
        return 'video';
      case AttachmentType.file:
        return 'file';
    }
  }

  /// Cancel attachment upload
  void cancelAttachmentUpload(String attachmentId) {
    _storageService.cancelUpload(attachmentId);
    
    emit(state.copyWith(
      attachmentsBeingUploaded: state.attachmentsBeingUploaded
          .where((a) => a.id != attachmentId)
          .toList(),
    ));
  }

  // ============================================================================
  // PRICE GAUGE METHODS
  // ============================================================================

  /// Watch price gauge configuration from Firestore
  void watchPriceGauge() {
    _priceGaugeSubscription?.cancel();
    _priceGaugeSubscription = _clientRepository.watchPriceGauge().listen(
      (PriceGauge? gauge) {
        debugPrint('Price gauge updated: $gauge');
        emit(state.copyWith(priceGauge: gauge));
      },
      onError: (error) {
        debugPrint('Error watching price gauge: $error');
      },
    );
  }

  /// Update boost percentage
  void updateBoostPercentage(int percentage) {
    if (state.priceGauge == null) return;
    
    final updatedGauge = state.priceGauge!.copyWith(
      boostPercentage: percentage,
    );
    emit(state.copyWith(priceGauge: updatedGauge));
  }

  /// Update gauge minimum price
  void updateGaugeMinPrice(int minPrice) {
    if (state.priceGauge == null) return;
    
    final updatedGauge = state.priceGauge!.copyWith(
      minPrice: minPrice,
    );
    emit(state.copyWith(priceGauge: updatedGauge));
  }

  /// Update gauge maximum price
  void updateGaugeMaxPrice(int maxPrice) {
    if (state.priceGauge == null) return;
    
    final updatedGauge = state.priceGauge!.copyWith(
      maxPrice: maxPrice,
    );
    emit(state.copyWith(priceGauge: updatedGauge));
  }

  /// Update a specific price level
  void updatePriceLevel(int index, PriceLevel level) {
    if (state.priceGauge == null || index < 0 || index >= state.priceGauge!.levels.length) {
      return;
    }

    final updatedLevels = List<PriceLevel>.from(state.priceGauge!.levels);
    updatedLevels[index] = level;

    final updatedGauge = state.priceGauge!.copyWith(levels: updatedLevels);
    emit(state.copyWith(priceGauge: updatedGauge));
  }

  /// Save price gauge configuration to Firestore via API
  Future<void> savePriceGauge(Environment environment) async {
    if (state.priceGauge == null) {
      emit(state.copyWith(
        priceGaugeError: 'Aucune configuration de jauge de prix disponible',
      ));
      return;
    }

    // Get admin UID
    final adminUid = _authRepository.currentUser?.uid;
    if (adminUid == null) {
      emit(state.copyWith(
        priceGaugeError: 'Utilisateur non authentifié',
      ));
      return;
    }

    // Validate that all orders are unique and in range 1-6
    final orders = state.priceGauge!.levels.map((l) => l.order).toList();
    final uniqueOrders = orders.toSet();
    
    if (uniqueOrders.length != 6) {
      emit(state.copyWith(
        priceGaugeError: 'Chaque niveau doit avoir un ordre unique entre 1 et 6',
      ));
      return;
    }
    
    for (final order in orders) {
      if (order < 1 || order > 6) {
        emit(state.copyWith(
          priceGaugeError: 'L\'ordre doit être entre 1 et 6',
        ));
        return;
      }
    }

    emit(state.copyWith(
      savingPriceGauge: true,
      priceGaugeError: null,
      priceGaugeSavedSuccessfully: false,
    ));

    try {
      // Sort levels by order before sending to API (API expects sequential order)
      final sortedLevels = List<PriceLevel>.from(state.priceGauge!.levels)
        ..sort((a, b) => a.order.compareTo(b.order));

      debugPrint('Saving levels sorted by order: ${sortedLevels.map((l) => 'Order ${l.order}: ${l.name}(${l.minPrice}-${l.maxPrice})').join(', ')}');

      final Either<String, String> result = await _clientRepository.updatePriceGauge(
        environment: environment,
        adminUid: adminUid,
        boostPercentage: state.priceGauge!.boostPercentage,
        levels: sortedLevels,
        minPrice: state.priceGauge!.minPrice,
        maxPrice: state.priceGauge!.maxPrice,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to save price gauge: $failure');
          emit(state.copyWith(
            savingPriceGauge: false,
            priceGaugeError: failure,
            priceGaugeSavedSuccessfully: false,
          ));
        },
        (String success) {
          debugPrint('Price gauge saved successfully: $success');
          emit(state.copyWith(
            savingPriceGauge: false,
            priceGaugeError: null,
            priceGaugeSavedSuccessfully: true,
          ));
        },
      );
    } catch (e) {
      debugPrint('Exception saving price gauge: $e');
      emit(state.copyWith(
        savingPriceGauge: false,
        priceGaugeError: 'Erreur inattendue: ${e.toString()}',
        priceGaugeSavedSuccessfully: false,
      ));
    }
  }

  /// Reset price gauge saved flag
  void resetPriceGaugeSavedFlag() {
    emit(state.copyWith(priceGaugeSavedSuccessfully: false));
  }

  /// Clear price gauge alerts
  void clearPriceGaugeAlerts() {
    emit(state.copyWith(
      priceGaugeError: null,
      priceGaugeSavedSuccessfully: false,
    ));
  }

  // ==================== ANOMALY METHODS ====================

  /// Fetch anomalies for the selected client
  Future<void> fetchAnomalies(Environment environment) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot fetch anomalies: No client selected');
      return;
    }

    emit(state.copyWith(
      loadingAnomalies: true,
      anomalyError: null,
    ));

    try {
      final result = await _clientRepository.getClientAnomalies(
        environment: environment,
        clientUid: selectedClient.id,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to fetch anomalies: $failure');
          emit(state.copyWith(
            loadingAnomalies: false,
            anomalyError: failure,
            anomalies: [],
          ));
        },
        (List<repo.Anomaly> anomalies) {
          debugPrint('Fetched ${anomalies.length} anomalies');
          emit(state.copyWith(
            loadingAnomalies: false,
            anomalyError: null,
            anomalies: anomalies,
          ));
        },
      );
    } catch (e) {
      debugPrint('Exception fetching anomalies: $e');
      emit(state.copyWith(
        loadingAnomalies: false,
        anomalyError: 'Erreur inattendue: ${e.toString()}',
        anomalies: [],
      ));
    }
  }

  /// Add a new anomaly
  Future<void> addAnomaly({
    required Environment environment,
    required String title,
    required String imageUrl,
    required String severityLevel,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot add anomaly: No client selected');
      emit(state.copyWith(
        anomalyError: 'Aucun client sélectionné',
      ));
      return;
    }

    // Check if client has reached max anomalies
    if (state.anomalies.length >= 20) {
      emit(state.copyWith(
        anomalyError: 'Le client a atteint la limite maximale de 20 anomalies',
      ));
      return;
    }

    emit(state.copyWith(
      addingAnomaly: true,
      anomalyError: null,
      anomalyOperationSuccess: false,
    ));

    try {
      // Get current admin email
      final adminEmail = _authRepository.currentUser?.email;

      final result = await _clientRepository.addAnomaly(
        environment: environment,
        clientUid: selectedClient.id,
        clientEmail: selectedClient.email,
        title: title,
        imageUrl: imageUrl,
        severityLevel: severityLevel,
        createdBy: adminEmail,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to add anomaly: $failure');
          emit(state.copyWith(
            addingAnomaly: false,
            anomalyError: failure,
            anomalyOperationSuccess: false,
          ));
        },
        (String success) {
          debugPrint('Anomaly added successfully: $success');
          emit(state.copyWith(
            addingAnomaly: false,
            anomalyError: null,
            anomalyOperationSuccess: true,
          ));
          // Refresh anomalies list
          fetchAnomalies(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception adding anomaly: $e');
      emit(state.copyWith(
        addingAnomaly: false,
        anomalyError: 'Erreur inattendue: ${e.toString()}',
        anomalyOperationSuccess: false,
      ));
    }
  }

  /// Update an existing anomaly
  Future<void> updateAnomaly({
    required Environment environment,
    required String anomalyId,
    String? title,
    String? imageUrl,
    String? severityLevel,
  }) async {
    if (title == null && imageUrl == null && severityLevel == null) {
      emit(state.copyWith(
        anomalyError: 'Au moins un champ doit être fourni',
      ));
      return;
    }

    emit(state.copyWith(
      updatingAnomaly: true,
      anomalyError: null,
      anomalyOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.updateAnomaly(
        environment: environment,
        anomalyId: anomalyId,
        title: title,
        imageUrl: imageUrl,
        severityLevel: severityLevel,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to update anomaly: $failure');
          emit(state.copyWith(
            updatingAnomaly: false,
            anomalyError: failure,
            anomalyOperationSuccess: false,
          ));
        },
        (String success) {
          debugPrint('Anomaly updated successfully: $success');
          emit(state.copyWith(
            updatingAnomaly: false,
            anomalyError: null,
            anomalyOperationSuccess: true,
          ));
          // Refresh anomalies list
          fetchAnomalies(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception updating anomaly: $e');
      emit(state.copyWith(
        updatingAnomaly: false,
        anomalyError: 'Erreur inattendue: ${e.toString()}',
        anomalyOperationSuccess: false,
      ));
    }
  }

  /// Delete an anomaly
  Future<void> deleteAnomaly({
    required Environment environment,
    required String anomalyId,
  }) async {
    emit(state.copyWith(
      deletingAnomaly: true,
      anomalyError: null,
      anomalyOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.deleteAnomaly(
        environment: environment,
        anomalyId: anomalyId,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to delete anomaly: $failure');
          emit(state.copyWith(
            deletingAnomaly: false,
            anomalyError: failure,
            anomalyOperationSuccess: false,
          ));
        },
        (String success) {
          debugPrint('Anomaly deleted successfully: $success');
          emit(state.copyWith(
            deletingAnomaly: false,
            anomalyError: null,
            anomalyOperationSuccess: true,
          ));
          // Refresh anomalies list
          fetchAnomalies(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception deleting anomaly: $e');
      emit(state.copyWith(
        deletingAnomaly: false,
        anomalyError: 'Erreur inattendue: ${e.toString()}',
        anomalyOperationSuccess: false,
      ));
    }
  }

  /// Clear anomaly operation flags
  void clearAnomalyOperationFlags() {
    emit(state.copyWith(
      anomalyError: null,
      anomalyOperationSuccess: false,
    ));
  }

  // ==================== OFFER METHODS ====================

  /// Fetch offers for the selected client
  Future<void> fetchOffers(Environment environment) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot fetch offers: No client selected');
      return;
    }

    emit(state.copyWith(
      loadingOffers: true,
      offerError: null,
    ));

    try {
      final result = await _clientRepository.getAllClientOffers(
        environment: environment,
        clientUid: selectedClient.id,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to fetch offers: $failure');
          emit(state.copyWith(
            loadingOffers: false,
            offerError: failure,
            offers: [],
          ));
        },
        (List<repo.Offer> offers) {
          debugPrint('Fetched ${offers.length} offers');
          emit(state.copyWith(
            loadingOffers: false,
            offerError: null,
            offers: offers,
          ));
        },
      );
    } catch (e) {
      debugPrint('Exception fetching offers: $e');
      emit(state.copyWith(
        loadingOffers: false,
        offerError: 'Erreur inattendue: ${e.toString()}',
        offers: [],
      ));
    }
  }

  /// Create a new offer
  Future<void> createOffer({
    required Environment environment,
    required double price,
    required String notificationTitle,
    required String notificationBody,
    DateTime? scheduleTime,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot create offer: No client selected');
      emit(state.copyWith(
        offerError: 'Aucun client sélectionné',
      ));
      return;
    }

    // Check if client has reached max offers (6 active/pending)
    final activePendingCount = state.offers
        .where((offer) => offer.status == 'pending' || offer.status == 'active')
        .length;
    
    if (activePendingCount >= 6) {
      emit(state.copyWith(
        offerError: 'Le client a déjà 6 offres actives/en attente',
      ));
      return;
    }

    emit(state.copyWith(
      creatingOffer: true,
      offerError: null,
      offerOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.createOffer(
        environment: environment,
        clientUid: selectedClient.id,
        price: price,
        notificationTitle: notificationTitle,
        notificationBody: notificationBody,
        scheduleTime: scheduleTime,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to create offer: $failure');
          emit(state.copyWith(
            creatingOffer: false,
            offerError: failure,
            offerOperationSuccess: false,
          ));
        },
        (String offerId) {
          debugPrint('Offer created successfully: $offerId');
          emit(state.copyWith(
            creatingOffer: false,
            offerError: null,
            offerOperationSuccess: true,
          ));
          // Refresh offers list
          fetchOffers(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception creating offer: $e');
      emit(state.copyWith(
        creatingOffer: false,
        offerError: 'Erreur inattendue: ${e.toString()}',
        offerOperationSuccess: false,
      ));
    }
  }

  /// Update an existing offer
  Future<void> updateOffer({
    required Environment environment,
    required String offerId,
    required double price,
    required String notificationTitle,
    required String notificationBody,
    DateTime? scheduleTime,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot update offer: No client selected');
      emit(state.copyWith(offerError: 'Aucun client sélectionné'));
      return;
    }

    emit(state.copyWith(
      creatingOffer: true,
      offerError: null,
      offerOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.updateOffer(
        environment: environment,
        offerId: offerId,
        clientUid: selectedClient.id,
        price: price,
        notificationTitle: notificationTitle,
        notificationBody: notificationBody,
        scheduleTime: scheduleTime,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to update offer: $failure');
          emit(state.copyWith(
            creatingOffer: false,
            offerError: failure,
            offerOperationSuccess: false,
          ));
        },
        (String offerId) {
          debugPrint('Offer updated successfully: $offerId');
          emit(state.copyWith(
            creatingOffer: false,
            offerError: null,
            offerOperationSuccess: true,
          ));
          // Refresh offers list
          fetchOffers(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception updating offer: $e');
      emit(state.copyWith(
        creatingOffer: false,
        offerError: 'Erreur inattendue: ${e.toString()}',
        offerOperationSuccess: false,
      ));
    }
  }

  /// Activate an offer
  Future<void> activateOffer({
    required Environment environment,
    required String offerId,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot activate offer: No client selected');
      emit(state.copyWith(
        offerError: 'Aucun client sélectionné',
      ));
      return;
    }

    emit(state.copyWith(
      activatingOffer: true,
      offerError: null,
      offerOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.activateOffer(
        environment: environment,
        clientUid: selectedClient.id,
        offerId: offerId,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to activate offer: $failure');
          emit(state.copyWith(
            activatingOffer: false,
            offerError: failure,
            offerOperationSuccess: false,
          ));
        },
        (String success) {
          debugPrint('Offer activated successfully: $success');
          emit(state.copyWith(
            activatingOffer: false,
            offerError: null,
            offerOperationSuccess: true,
          ));
          // Refresh offers list
          fetchOffers(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception activating offer: $e');
      emit(state.copyWith(
        activatingOffer: false,
        offerError: 'Erreur inattendue: ${e.toString()}',
        offerOperationSuccess: false,
      ));
    }
  }

  /// Clear offer operation flags
  void clearOfferOperationFlags() {
    emit(state.copyWith(
      offerError: null,
      offerOperationSuccess: false,
    ));
  }

  // ==================== SCHEDULED NOTIFICATION METHODS ====================

  /// Fetch scheduled notifications for the selected client
  Future<void> fetchScheduledNotifications(Environment environment) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot fetch scheduled notifications: No client selected');
      return;
    }

    emit(state.copyWith(
      loadingScheduledNotifications: true,
      scheduledNotificationError: null,
    ));

    try {
      final result = await _clientRepository.getClientScheduledNotifications(
        environment: environment,
        clientUid: selectedClient.id,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to fetch scheduled notifications: $failure');
          emit(state.copyWith(
            loadingScheduledNotifications: false,
            scheduledNotificationError: failure,
            scheduledNotifications: [],
          ));
        },
        (List<repo.ScheduledNotification> notifications) {
          debugPrint('Fetched ${notifications.length} scheduled notifications');
          emit(state.copyWith(
            loadingScheduledNotifications: false,
            scheduledNotificationError: null,
            scheduledNotifications: notifications,
          ));
        },
      );
    } catch (e) {
      debugPrint('Exception fetching scheduled notifications: $e');
      emit(state.copyWith(
        loadingScheduledNotifications: false,
        scheduledNotificationError: 'Erreur inattendue: ${e.toString()}',
        scheduledNotifications: [],
      ));
    }
  }

  /// Create a new scheduled notification
  Future<void> createScheduledNotification({
    required Environment environment,
    required String title,
    required String body,
    required String type,
    required DateTime scheduleTime,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot create scheduled notification: No client selected');
      emit(state.copyWith(
        scheduledNotificationError: 'Aucun client sélectionné',
      ));
      return;
    }

    // Check if client has reached max notifications (4 pending)
    final pendingCount = state.scheduledNotifications
        .where((notification) => notification.status == 'pending')
        .length;

    if (pendingCount >= 4) {
      emit(state.copyWith(
        scheduledNotificationError:
            'Le client a déjà 4 notifications en attente',
      ));
      return;
    }

    emit(state.copyWith(
      creatingScheduledNotification: true,
      scheduledNotificationError: null,
      scheduledNotificationOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.createScheduledNotification(
        environment: environment,
        clientUid: selectedClient.id,
        title: title,
        body: body,
        type: type,
        scheduleTime: scheduleTime,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to create scheduled notification: $failure');
          emit(state.copyWith(
            creatingScheduledNotification: false,
            scheduledNotificationError: failure,
            scheduledNotificationOperationSuccess: false,
          ));
        },
        (String notificationId) {
          debugPrint(
              'Scheduled notification created successfully: $notificationId');
          emit(state.copyWith(
            creatingScheduledNotification: false,
            scheduledNotificationError: null,
            scheduledNotificationOperationSuccess: true,
          ));
          // Refresh notifications list
          fetchScheduledNotifications(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception creating scheduled notification: $e');
      emit(state.copyWith(
        creatingScheduledNotification: false,
        scheduledNotificationError: 'Erreur inattendue: ${e.toString()}',
        scheduledNotificationOperationSuccess: false,
      ));
    }
  }

  /// Update a scheduled notification
  Future<void> updateScheduledNotification({
    required Environment environment,
    required String notificationId,
    required String title,
    required String body,
    required String type,
    required DateTime scheduleTime,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot update scheduled notification: No client selected');
      emit(state.copyWith(
        scheduledNotificationError: 'Aucun client sélectionné',
      ));
      return;
    }

    emit(state.copyWith(
      updatingScheduledNotification: true,
      scheduledNotificationError: null,
      scheduledNotificationOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.updateScheduledNotification(
        environment: environment,
        notificationId: notificationId,
        clientUid: selectedClient.id,
        title: title,
        body: body,
        type: type,
        scheduleTime: scheduleTime,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to update scheduled notification: $failure');
          emit(state.copyWith(
            updatingScheduledNotification: false,
            scheduledNotificationError: failure,
            scheduledNotificationOperationSuccess: false,
          ));
        },
        (String success) {
          debugPrint('Scheduled notification updated successfully: $success');
          emit(state.copyWith(
            updatingScheduledNotification: false,
            scheduledNotificationError: null,
            scheduledNotificationOperationSuccess: true,
          ));
          // Refresh notifications list
          fetchScheduledNotifications(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception updating scheduled notification: $e');
      emit(state.copyWith(
        updatingScheduledNotification: false,
        scheduledNotificationError: 'Erreur inattendue: ${e.toString()}',
        scheduledNotificationOperationSuccess: false,
      ));
    }
  }

  /// Cancel a scheduled notification (set status to cancelled)
  Future<void> cancelScheduledNotification({
    required Environment environment,
    required String notificationId,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot cancel scheduled notification: No client selected');
      emit(state.copyWith(
        scheduledNotificationError: 'Aucun client sélectionné',
      ));
      return;
    }

    emit(state.copyWith(
      cancellingScheduledNotification: true,
      scheduledNotificationError: null,
      scheduledNotificationOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.cancelScheduledNotification(
        environment: environment,
        notificationId: notificationId,
        clientUid: selectedClient.id,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to cancel scheduled notification: $failure');
          emit(state.copyWith(
            cancellingScheduledNotification: false,
            scheduledNotificationError: failure,
            scheduledNotificationOperationSuccess: false,
          ));
        },
        (String success) {
          debugPrint('Scheduled notification cancelled successfully: $success');
          emit(state.copyWith(
            cancellingScheduledNotification: false,
            scheduledNotificationError: null,
            scheduledNotificationOperationSuccess: true,
          ));
          // Refresh notifications list
          fetchScheduledNotifications(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception cancelling scheduled notification: $e');
      emit(state.copyWith(
        cancellingScheduledNotification: false,
        scheduledNotificationError: 'Erreur inattendue: ${e.toString()}',
        scheduledNotificationOperationSuccess: false,
      ));
    }
  }

  /// Permanently delete a scheduled notification
  Future<void> deleteScheduledNotification({
    required Environment environment,
    required String notificationId,
  }) async {
    final selectedClient = state.selectedClient;
    if (selectedClient == null) {
      debugPrint('Cannot delete scheduled notification: No client selected');
      emit(state.copyWith(
        scheduledNotificationError: 'Aucun client sélectionné',
      ));
      return;
    }

    emit(state.copyWith(
      deletingScheduledNotification: true,
      scheduledNotificationError: null,
      scheduledNotificationOperationSuccess: false,
    ));

    try {
      final result = await _clientRepository.deleteScheduledNotification(
        environment: environment,
        notificationId: notificationId,
        clientUid: selectedClient.id,
      );

      result.fold(
        (String failure) {
          debugPrint('Failed to delete scheduled notification: $failure');
          emit(state.copyWith(
            deletingScheduledNotification: false,
            scheduledNotificationError: failure,
            scheduledNotificationOperationSuccess: false,
          ));
        },
        (String success) {
          debugPrint('Scheduled notification deleted successfully: $success');
          emit(state.copyWith(
            deletingScheduledNotification: false,
            scheduledNotificationError: null,
            scheduledNotificationOperationSuccess: true,
          ));
          // Refresh notifications list
          fetchScheduledNotifications(environment);
        },
      );
    } catch (e) {
      debugPrint('Exception deleting scheduled notification: $e');
      emit(state.copyWith(
        deletingScheduledNotification: false,
        scheduledNotificationError: 'Erreur inattendue: ${e.toString()}',
        scheduledNotificationOperationSuccess: false,
      ));
    }
  }

  /// Clear scheduled notification operation flags
  void clearScheduledNotificationOperationFlags() {
    emit(state.copyWith(
      scheduledNotificationError: null,
      scheduledNotificationOperationSuccess: false,
    ));
  }
}
