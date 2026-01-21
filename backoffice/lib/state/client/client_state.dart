import 'package:depotcamp_backoffice/repository/anomaly.dart';
import 'package:depotcamp_backoffice/repository/attachment_item.dart';
import 'package:depotcamp_backoffice/repository/chat_conversation.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/repository/notification.dart';
import 'package:depotcamp_backoffice/repository/offer.dart';
import 'package:depotcamp_backoffice/repository/price_gauge.dart';
import 'package:depotcamp_backoffice/repository/scheduled_notification.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'client_state.freezed.dart';

@freezed
abstract class ClientState with _$ClientState {
  const ClientState._();

  const factory ClientState({
    @Default([]) List<Client> clients,
    @Default(null) Client? selectedClient,
    @Default(null) ChatConversation? selectedChat,
    @Default([]) List<ChatConversation> conversations,
    @Default(0) int selectedTabIndex,
    @Default(null) String? searchQuery,
    @Default([]) List<Notification> notifications,
    @Default(NotificationTarget.all) NotificationTarget groupNotificationTarget,
    @Default(null) String? notificationSearchQuery,
    @Default(null) String? alertFailure,
    @Default(null) String? alertSuccess,
    @Default(false) bool sendingClientNotification,
    @Default(false) bool clientNotificationSentSuccessfully,
    @Default(false) bool sendingGroupNotification,
    @Default(false) bool groupNotificationSentSuccessfully,
    @Default(false) bool sendingChatMessage,
    @Default([]) List<AttachmentItem> attachmentsBeingUploaded,
    @Default(false) bool pickingAttachment,
    @Default(null) PriceGauge? priceGauge,
    @Default(false) bool savingPriceGauge,
    @Default(false) bool priceGaugeSavedSuccessfully,
    @Default(null) String? priceGaugeError,
    @Default([]) List<Anomaly> anomalies,
    @Default(false) bool loadingAnomalies,
    @Default(false) bool addingAnomaly,
    @Default(false) bool updatingAnomaly,
    @Default(false) bool deletingAnomaly,
    @Default(null) String? anomalyError,
    @Default(false) bool anomalyOperationSuccess,
    @Default([]) List<Offer> offers,
    @Default(false) bool loadingOffers,
    @Default(false) bool creatingOffer,
    @Default(false) bool activatingOffer,
    @Default(null) String? offerError,
    @Default(false) bool offerOperationSuccess,
    @Default([]) List<ScheduledNotification> scheduledNotifications,
    @Default(false) bool loadingScheduledNotifications,
    @Default(false) bool creatingScheduledNotification,
    @Default(false) bool updatingScheduledNotification,
    @Default(false) bool cancellingScheduledNotification,
    @Default(false) bool deletingScheduledNotification,
    @Default(null) String? scheduledNotificationError,
    @Default(false) bool scheduledNotificationOperationSuccess,
  }) = _ClientState;
}
