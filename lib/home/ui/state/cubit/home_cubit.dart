import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:depotcamp/app/repository/chat_message.dart';
import 'package:depotcamp/app/repository/chat_metadata.dart';
import 'package:depotcamp/app/repository/client.dart';
import 'package:depotcamp/app/repository/repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(HomeState());

  final Repository _repository;
  StreamSubscription<Client?>? _clientSubscription;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;
  StreamSubscription<ChatMetadata?>? _metadataSubscription;

  @override
  Future<void> close() {
    _clientSubscription?.cancel();
    _messagesSubscription?.cancel();
    _metadataSubscription?.cancel();
    return super.close();
  }

  void watchClient() {
    emit(state.copyWith(loading: true));

    final uid = getCurrentUserId();
    if (uid == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }

    // Cancel any existing subscription
    _clientSubscription?.cancel();

    // Listen to the client stream
    _clientSubscription = _repository
        .watchClient(uid)
        .listen(
          (Client? client) {
            debugPrint("client=$client");
            if (client != null) {
              emit(state.copyWith(client: client, loading: false));
            } else {
              emit(
                state.copyWith(
                  alertFailure: "Client introuvable",
                  loading: false,
                ),
              );
            }
          },
          onError: (error) {
            emit(
              state.copyWith(alertFailure: error.toString(), loading: false),
            );
          },
        );
  }

  void watchChat() {
    try {
      final uid = getCurrentUserId();
      if (uid == null) {
        emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
        return;
      }
      // Subscribe to messages
      _messagesSubscription?.cancel();
      _messagesSubscription = _repository
          .watchMessages(uid)
          .listen(
            (messages) {
              debugPrint("chatMessages: $messages");
              emit(state.copyWith(chatMessages: messages));
            },
            onError: (error) {
              debugPrint("chatMessages stream error: $error");
            },
          );

      // Subscribe to metadata
      _metadataSubscription?.cancel();
      _metadataSubscription = _repository
          .getChatMetadata(uid)
          .listen(
            (metadata) {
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
      final uid = getCurrentUserId();
      if (uid == null) {
        emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
        return;
      }
      final Either<String, String> result = await _repository
          .markChatAsReadByClient(uid);
      result.fold(
        (failure) => debugPrint("markChatAsRead: $failure"),
        (success) => debugPrint("markChatAsRead: $success"),
      );
    } catch (error) {
      debugPrint('Error marking as read: $error');
    }
  }

  Future<void> sendMessage(String message) async {
    final user = getCurrentUser();
    if (user == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }
    emit(state.copyWith(sendingMessage: true));
    final Either<String, void> result = await _repository.sendMessage(
      message: message,
      isSenderClient: true,
      clientUid: user.uid,
      senderUid: user.uid,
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

  String? getCurrentUserId() => _repository.getCurrentUser()?.uid;

  User? getCurrentUser() => _repository.getCurrentUser();

  /// -----------------------
  /// 🔄 NEW METHODS
  /// -----------------------

  Future<void> updateSellPrice(double newPrice) async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingSellPrice: true));

    final result = await _repository.updateSellPrice(
      uid: uid,
      newPrice: newPrice,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(alertFailure: failure, updatingSellPrice: false)),
      (success) =>
          emit(state.copyWith(alertSuccess: success, updatingSellPrice: false)),
    );
  }

  Future<void> acceptImmediateSell() async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(acceptingImmediateSell: true));

    final Either<String, String> result = await _repository.acceptImmediateSell(
      uid,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(alertFailure: failure, acceptingImmediateSell: false),
      ),
      (success) => emit(
        state.copyWith(alertSuccess: success, acceptingImmediateSell: false),
      ),
    );
  }

  Future<void> setMode({
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
  }) async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingMode: true));

    final Either<String, String> result = await _repository.setMode(
      uid: uid,
      isModeHivernage: isModeHivernage,
      isModeChargeComplete: isModeChargeComplete,
      isModeTestEtancheite: isModeTestEtancheite,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(alertFailure: failure, updatingMode: false)),
      (success) =>
          emit(state.copyWith(alertSuccess: success, updatingMode: false)),
    );
  }

  void clearAlerts() =>
      emit(state.copyWith(alertFailure: null, alertSuccess: null));

  Future<void> updateReferralPlates(List<String> referrals) async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingReferrals: true));
    final result = await _repository.updateReferrals(
      uid: uid,
      referrals: referrals,
    );
    result.fold(
      (String failure) =>
          emit(state.copyWith(alertFailure: failure, updatingReferrals: false)),
      (String success) =>
          emit(state.copyWith(alertSuccess: success, updatingReferrals: false)),
    );
  }

  Future<void> getClientNotifications() async {
    final uid = getCurrentUserId();
    if (uid == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }

    emit(state.copyWith(loadingNotifications: true));

    final result = await _repository.getClientNotifications(uid: uid);

    result.fold(
      (failure) {
        debugPrint("getClientNotifications failure: $failure");
        emit(
          state.copyWith(alertFailure: failure, loadingNotifications: false),
        );
      },
      (notifications) {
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
