import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";
import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "home_state.freezed.dart";

@freezed
abstract class HomeState with _$HomeState {
  factory HomeState({
    @Default(null) Client? client,
    @Default(<ChatMessage>[]) List<ChatMessage> chatMessages,
    @Default(null) ChatMetadata? chatMetadata,
    @Default(false) bool loading,
    @Default(null) String? alertFailure,
    @Default(null) String? alertSuccess,
    @Default(false) bool updatingMode,
    @Default(false) bool updatingReferrals,
    @Default(false) bool updatingSellPrice,
    @Default(false) bool acceptingImmediateSell,
    @Default(false) bool sendingMessage,
    @Default(<NotificationEntity>[]) List<NotificationEntity> notifications,
    @Default(false) bool loadingNotifications,
    @Default(<AttachmentItem>[]) List<AttachmentItem> attachmentsBeingUploaded,
    @Default(false) bool pickingAttachment,
    @Default(null) PriceGauge? priceGauge,
    @Default(false) bool boostingSellPrice,
  }) = _HomeState;

  const HomeState._();
}
