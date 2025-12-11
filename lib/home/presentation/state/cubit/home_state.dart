import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "home_state.freezed.dart";

@freezed
abstract class HomeState with _$HomeState {
  const factory HomeState({
    @Default(null) Client? client,
    @Default(<dynamic>[]) List<ChatMessage> chatMessages,
    @Default(null) ChatMetadata? chatMetadata,
    @Default(false) bool loading,
    @Default(null) String? alertFailure,
    @Default(null) String? alertSuccess,
    @Default(false) bool updatingMode,
    @Default(false) bool updatingReferrals,
    @Default(false) bool updatingSellPrice,
    @Default(false) bool acceptingImmediateSell,
    @Default(false) bool sendingMessage,
    @Default(<dynamic>[]) List<NotificationEntity> notifications,
    @Default(false) bool loadingNotifications,
  }) = _HomeState;
  const HomeState._();
}
