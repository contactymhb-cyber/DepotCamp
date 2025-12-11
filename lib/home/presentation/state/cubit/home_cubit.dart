import "dart:async";

import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";
import "package:depotcamp/home/domain/entities/params.dart";
import "package:depotcamp/home/domain/usecases/accept_immediate_sell.dart";
import "package:depotcamp/home/domain/usecases/get_chat_metadata.dart";
import "package:depotcamp/home/domain/usecases/get_client_notifications.dart";
import "package:depotcamp/home/domain/usecases/mark_chat_as_read.dart";
import "package:depotcamp/home/domain/usecases/send_message.dart";
import "package:depotcamp/home/domain/usecases/set_mode.dart";
import "package:depotcamp/home/domain/usecases/update_referrals.dart";
import "package:depotcamp/home/domain/usecases/update_sell_price.dart";
import "package:depotcamp/home/domain/usecases/watch_client.dart";
import "package:depotcamp/home/domain/usecases/watch_messages.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:depotcamp/login/domain/entities/user_entity.dart";
import "package:depotcamp/login/domain/usecases/get_current_user.dart";
import "package:flutter/cupertino.dart";
import "package:flutter_bloc/flutter_bloc.dart";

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
  final UseCaseGetCurrentUser _useCaseGetCurrentUser;

  StreamSubscription<Client?>? _clientSubscription;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;
  StreamSubscription<ChatMetadata?>? _metadataSubscription;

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
    required UseCaseGetCurrentUser useCaseGetCurrentUser,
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
       _useCaseGetCurrentUser = useCaseGetCurrentUser,
       super(HomeState());

  @override
  Future<void> close() {
    _clientSubscription?.cancel();
    _messagesSubscription?.cancel();
    _metadataSubscription?.cancel();
    return super.close();
  }

  void watchClient() {
    emit(state.copyWith(loading: true));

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
        } else {
          emit(
            state.copyWith(alertFailure: "Client introuvable", loading: false),
          );
        }
      },
      onError: (error) {
        emit(state.copyWith(alertFailure: error.toString(), loading: false));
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

  Future<void> markChatAsRead() async {
    try {
      final String? uid = getCurrentUserId();
      if (uid == null) {
        emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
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
}
