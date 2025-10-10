import 'package:depotcamp/app/repository/chat_message.dart';
import 'package:depotcamp/app/repository/chat_metadata.dart';
import 'package:depotcamp/app/repository/client.dart';
import 'package:depotcamp/app/repository/notification.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_state.freezed.dart';

@freezed
abstract class HomeState with _$HomeState {
  const HomeState._();
  const factory HomeState({
    @Default(null) Client? client,
    @Default([]) List<ChatMessage> chatMessages,
    @Default(null) ChatMetadata? chatMetadata,
    @Default(false) bool loading,
    @Default(null) String? alertFailure,
    @Default(null) String? alertSuccess,
    @Default(false) bool updatingMode,
    @Default(false) bool updatingReferrals,
    @Default(false) bool updatingSellPrice,
    @Default(false) bool acceptingImmediateSell,
    @Default(false) bool sendingMessage,
    @Default([]) List<Notification> notifications, // Add this
    @Default(false) bool loadingNotifications, // Add this
  }) = _HomeState;
}