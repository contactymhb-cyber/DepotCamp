// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClientState {

 List<Client> get clients; Client? get selectedClient; ChatConversation? get selectedChat; List<ChatConversation> get conversations; int get selectedTabIndex; String? get searchQuery; List<Notification> get notifications; NotificationTarget get groupNotificationTarget; String? get notificationSearchQuery; String? get alertFailure; String? get alertSuccess; bool get sendingClientNotification; bool get clientNotificationSentSuccessfully; bool get sendingGroupNotification; bool get groupNotificationSentSuccessfully; bool get sendingChatMessage; List<AttachmentItem> get attachmentsBeingUploaded; bool get pickingAttachment; PriceGauge? get priceGauge; bool get savingPriceGauge; bool get priceGaugeSavedSuccessfully; String? get priceGaugeError; List<Anomaly> get anomalies; bool get loadingAnomalies; bool get addingAnomaly; bool get updatingAnomaly; bool get deletingAnomaly; String? get anomalyError; bool get anomalyOperationSuccess; List<Offer> get offers; bool get loadingOffers; bool get creatingOffer; bool get activatingOffer; String? get offerError; bool get offerOperationSuccess; List<ScheduledNotification> get scheduledNotifications; bool get loadingScheduledNotifications; bool get creatingScheduledNotification; bool get updatingScheduledNotification; bool get cancellingScheduledNotification; bool get deletingScheduledNotification; String? get scheduledNotificationError; bool get scheduledNotificationOperationSuccess;
/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientStateCopyWith<ClientState> get copyWith => _$ClientStateCopyWithImpl<ClientState>(this as ClientState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientState&&const DeepCollectionEquality().equals(other.clients, clients)&&(identical(other.selectedClient, selectedClient) || other.selectedClient == selectedClient)&&(identical(other.selectedChat, selectedChat) || other.selectedChat == selectedChat)&&const DeepCollectionEquality().equals(other.conversations, conversations)&&(identical(other.selectedTabIndex, selectedTabIndex) || other.selectedTabIndex == selectedTabIndex)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&const DeepCollectionEquality().equals(other.notifications, notifications)&&(identical(other.groupNotificationTarget, groupNotificationTarget) || other.groupNotificationTarget == groupNotificationTarget)&&(identical(other.notificationSearchQuery, notificationSearchQuery) || other.notificationSearchQuery == notificationSearchQuery)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.sendingClientNotification, sendingClientNotification) || other.sendingClientNotification == sendingClientNotification)&&(identical(other.clientNotificationSentSuccessfully, clientNotificationSentSuccessfully) || other.clientNotificationSentSuccessfully == clientNotificationSentSuccessfully)&&(identical(other.sendingGroupNotification, sendingGroupNotification) || other.sendingGroupNotification == sendingGroupNotification)&&(identical(other.groupNotificationSentSuccessfully, groupNotificationSentSuccessfully) || other.groupNotificationSentSuccessfully == groupNotificationSentSuccessfully)&&(identical(other.sendingChatMessage, sendingChatMessage) || other.sendingChatMessage == sendingChatMessage)&&const DeepCollectionEquality().equals(other.attachmentsBeingUploaded, attachmentsBeingUploaded)&&(identical(other.pickingAttachment, pickingAttachment) || other.pickingAttachment == pickingAttachment)&&(identical(other.priceGauge, priceGauge) || other.priceGauge == priceGauge)&&(identical(other.savingPriceGauge, savingPriceGauge) || other.savingPriceGauge == savingPriceGauge)&&(identical(other.priceGaugeSavedSuccessfully, priceGaugeSavedSuccessfully) || other.priceGaugeSavedSuccessfully == priceGaugeSavedSuccessfully)&&(identical(other.priceGaugeError, priceGaugeError) || other.priceGaugeError == priceGaugeError)&&const DeepCollectionEquality().equals(other.anomalies, anomalies)&&(identical(other.loadingAnomalies, loadingAnomalies) || other.loadingAnomalies == loadingAnomalies)&&(identical(other.addingAnomaly, addingAnomaly) || other.addingAnomaly == addingAnomaly)&&(identical(other.updatingAnomaly, updatingAnomaly) || other.updatingAnomaly == updatingAnomaly)&&(identical(other.deletingAnomaly, deletingAnomaly) || other.deletingAnomaly == deletingAnomaly)&&(identical(other.anomalyError, anomalyError) || other.anomalyError == anomalyError)&&(identical(other.anomalyOperationSuccess, anomalyOperationSuccess) || other.anomalyOperationSuccess == anomalyOperationSuccess)&&const DeepCollectionEquality().equals(other.offers, offers)&&(identical(other.loadingOffers, loadingOffers) || other.loadingOffers == loadingOffers)&&(identical(other.creatingOffer, creatingOffer) || other.creatingOffer == creatingOffer)&&(identical(other.activatingOffer, activatingOffer) || other.activatingOffer == activatingOffer)&&(identical(other.offerError, offerError) || other.offerError == offerError)&&(identical(other.offerOperationSuccess, offerOperationSuccess) || other.offerOperationSuccess == offerOperationSuccess)&&const DeepCollectionEquality().equals(other.scheduledNotifications, scheduledNotifications)&&(identical(other.loadingScheduledNotifications, loadingScheduledNotifications) || other.loadingScheduledNotifications == loadingScheduledNotifications)&&(identical(other.creatingScheduledNotification, creatingScheduledNotification) || other.creatingScheduledNotification == creatingScheduledNotification)&&(identical(other.updatingScheduledNotification, updatingScheduledNotification) || other.updatingScheduledNotification == updatingScheduledNotification)&&(identical(other.cancellingScheduledNotification, cancellingScheduledNotification) || other.cancellingScheduledNotification == cancellingScheduledNotification)&&(identical(other.deletingScheduledNotification, deletingScheduledNotification) || other.deletingScheduledNotification == deletingScheduledNotification)&&(identical(other.scheduledNotificationError, scheduledNotificationError) || other.scheduledNotificationError == scheduledNotificationError)&&(identical(other.scheduledNotificationOperationSuccess, scheduledNotificationOperationSuccess) || other.scheduledNotificationOperationSuccess == scheduledNotificationOperationSuccess));
}


@override
int get hashCode => Object.hashAll([runtimeType,const DeepCollectionEquality().hash(clients),selectedClient,selectedChat,const DeepCollectionEquality().hash(conversations),selectedTabIndex,searchQuery,const DeepCollectionEquality().hash(notifications),groupNotificationTarget,notificationSearchQuery,alertFailure,alertSuccess,sendingClientNotification,clientNotificationSentSuccessfully,sendingGroupNotification,groupNotificationSentSuccessfully,sendingChatMessage,const DeepCollectionEquality().hash(attachmentsBeingUploaded),pickingAttachment,priceGauge,savingPriceGauge,priceGaugeSavedSuccessfully,priceGaugeError,const DeepCollectionEquality().hash(anomalies),loadingAnomalies,addingAnomaly,updatingAnomaly,deletingAnomaly,anomalyError,anomalyOperationSuccess,const DeepCollectionEquality().hash(offers),loadingOffers,creatingOffer,activatingOffer,offerError,offerOperationSuccess,const DeepCollectionEquality().hash(scheduledNotifications),loadingScheduledNotifications,creatingScheduledNotification,updatingScheduledNotification,cancellingScheduledNotification,deletingScheduledNotification,scheduledNotificationError,scheduledNotificationOperationSuccess]);

@override
String toString() {
  return 'ClientState(clients: $clients, selectedClient: $selectedClient, selectedChat: $selectedChat, conversations: $conversations, selectedTabIndex: $selectedTabIndex, searchQuery: $searchQuery, notifications: $notifications, groupNotificationTarget: $groupNotificationTarget, notificationSearchQuery: $notificationSearchQuery, alertFailure: $alertFailure, alertSuccess: $alertSuccess, sendingClientNotification: $sendingClientNotification, clientNotificationSentSuccessfully: $clientNotificationSentSuccessfully, sendingGroupNotification: $sendingGroupNotification, groupNotificationSentSuccessfully: $groupNotificationSentSuccessfully, sendingChatMessage: $sendingChatMessage, attachmentsBeingUploaded: $attachmentsBeingUploaded, pickingAttachment: $pickingAttachment, priceGauge: $priceGauge, savingPriceGauge: $savingPriceGauge, priceGaugeSavedSuccessfully: $priceGaugeSavedSuccessfully, priceGaugeError: $priceGaugeError, anomalies: $anomalies, loadingAnomalies: $loadingAnomalies, addingAnomaly: $addingAnomaly, updatingAnomaly: $updatingAnomaly, deletingAnomaly: $deletingAnomaly, anomalyError: $anomalyError, anomalyOperationSuccess: $anomalyOperationSuccess, offers: $offers, loadingOffers: $loadingOffers, creatingOffer: $creatingOffer, activatingOffer: $activatingOffer, offerError: $offerError, offerOperationSuccess: $offerOperationSuccess, scheduledNotifications: $scheduledNotifications, loadingScheduledNotifications: $loadingScheduledNotifications, creatingScheduledNotification: $creatingScheduledNotification, updatingScheduledNotification: $updatingScheduledNotification, cancellingScheduledNotification: $cancellingScheduledNotification, deletingScheduledNotification: $deletingScheduledNotification, scheduledNotificationError: $scheduledNotificationError, scheduledNotificationOperationSuccess: $scheduledNotificationOperationSuccess)';
}


}

/// @nodoc
abstract mixin class $ClientStateCopyWith<$Res>  {
  factory $ClientStateCopyWith(ClientState value, $Res Function(ClientState) _then) = _$ClientStateCopyWithImpl;
@useResult
$Res call({
 List<Client> clients, Client? selectedClient, ChatConversation? selectedChat, List<ChatConversation> conversations, int selectedTabIndex, String? searchQuery, List<Notification> notifications, NotificationTarget groupNotificationTarget, String? notificationSearchQuery, String? alertFailure, String? alertSuccess, bool sendingClientNotification, bool clientNotificationSentSuccessfully, bool sendingGroupNotification, bool groupNotificationSentSuccessfully, bool sendingChatMessage, List<AttachmentItem> attachmentsBeingUploaded, bool pickingAttachment, PriceGauge? priceGauge, bool savingPriceGauge, bool priceGaugeSavedSuccessfully, String? priceGaugeError, List<Anomaly> anomalies, bool loadingAnomalies, bool addingAnomaly, bool updatingAnomaly, bool deletingAnomaly, String? anomalyError, bool anomalyOperationSuccess, List<Offer> offers, bool loadingOffers, bool creatingOffer, bool activatingOffer, String? offerError, bool offerOperationSuccess, List<ScheduledNotification> scheduledNotifications, bool loadingScheduledNotifications, bool creatingScheduledNotification, bool updatingScheduledNotification, bool cancellingScheduledNotification, bool deletingScheduledNotification, String? scheduledNotificationError, bool scheduledNotificationOperationSuccess
});




}
/// @nodoc
class _$ClientStateCopyWithImpl<$Res>
    implements $ClientStateCopyWith<$Res> {
  _$ClientStateCopyWithImpl(this._self, this._then);

  final ClientState _self;
  final $Res Function(ClientState) _then;

/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clients = null,Object? selectedClient = freezed,Object? selectedChat = freezed,Object? conversations = null,Object? selectedTabIndex = null,Object? searchQuery = freezed,Object? notifications = null,Object? groupNotificationTarget = null,Object? notificationSearchQuery = freezed,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? sendingClientNotification = null,Object? clientNotificationSentSuccessfully = null,Object? sendingGroupNotification = null,Object? groupNotificationSentSuccessfully = null,Object? sendingChatMessage = null,Object? attachmentsBeingUploaded = null,Object? pickingAttachment = null,Object? priceGauge = freezed,Object? savingPriceGauge = null,Object? priceGaugeSavedSuccessfully = null,Object? priceGaugeError = freezed,Object? anomalies = null,Object? loadingAnomalies = null,Object? addingAnomaly = null,Object? updatingAnomaly = null,Object? deletingAnomaly = null,Object? anomalyError = freezed,Object? anomalyOperationSuccess = null,Object? offers = null,Object? loadingOffers = null,Object? creatingOffer = null,Object? activatingOffer = null,Object? offerError = freezed,Object? offerOperationSuccess = null,Object? scheduledNotifications = null,Object? loadingScheduledNotifications = null,Object? creatingScheduledNotification = null,Object? updatingScheduledNotification = null,Object? cancellingScheduledNotification = null,Object? deletingScheduledNotification = null,Object? scheduledNotificationError = freezed,Object? scheduledNotificationOperationSuccess = null,}) {
  return _then(_self.copyWith(
clients: null == clients ? _self.clients : clients // ignore: cast_nullable_to_non_nullable
as List<Client>,selectedClient: freezed == selectedClient ? _self.selectedClient : selectedClient // ignore: cast_nullable_to_non_nullable
as Client?,selectedChat: freezed == selectedChat ? _self.selectedChat : selectedChat // ignore: cast_nullable_to_non_nullable
as ChatConversation?,conversations: null == conversations ? _self.conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ChatConversation>,selectedTabIndex: null == selectedTabIndex ? _self.selectedTabIndex : selectedTabIndex // ignore: cast_nullable_to_non_nullable
as int,searchQuery: freezed == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String?,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<Notification>,groupNotificationTarget: null == groupNotificationTarget ? _self.groupNotificationTarget : groupNotificationTarget // ignore: cast_nullable_to_non_nullable
as NotificationTarget,notificationSearchQuery: freezed == notificationSearchQuery ? _self.notificationSearchQuery : notificationSearchQuery // ignore: cast_nullable_to_non_nullable
as String?,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,sendingClientNotification: null == sendingClientNotification ? _self.sendingClientNotification : sendingClientNotification // ignore: cast_nullable_to_non_nullable
as bool,clientNotificationSentSuccessfully: null == clientNotificationSentSuccessfully ? _self.clientNotificationSentSuccessfully : clientNotificationSentSuccessfully // ignore: cast_nullable_to_non_nullable
as bool,sendingGroupNotification: null == sendingGroupNotification ? _self.sendingGroupNotification : sendingGroupNotification // ignore: cast_nullable_to_non_nullable
as bool,groupNotificationSentSuccessfully: null == groupNotificationSentSuccessfully ? _self.groupNotificationSentSuccessfully : groupNotificationSentSuccessfully // ignore: cast_nullable_to_non_nullable
as bool,sendingChatMessage: null == sendingChatMessage ? _self.sendingChatMessage : sendingChatMessage // ignore: cast_nullable_to_non_nullable
as bool,attachmentsBeingUploaded: null == attachmentsBeingUploaded ? _self.attachmentsBeingUploaded : attachmentsBeingUploaded // ignore: cast_nullable_to_non_nullable
as List<AttachmentItem>,pickingAttachment: null == pickingAttachment ? _self.pickingAttachment : pickingAttachment // ignore: cast_nullable_to_non_nullable
as bool,priceGauge: freezed == priceGauge ? _self.priceGauge : priceGauge // ignore: cast_nullable_to_non_nullable
as PriceGauge?,savingPriceGauge: null == savingPriceGauge ? _self.savingPriceGauge : savingPriceGauge // ignore: cast_nullable_to_non_nullable
as bool,priceGaugeSavedSuccessfully: null == priceGaugeSavedSuccessfully ? _self.priceGaugeSavedSuccessfully : priceGaugeSavedSuccessfully // ignore: cast_nullable_to_non_nullable
as bool,priceGaugeError: freezed == priceGaugeError ? _self.priceGaugeError : priceGaugeError // ignore: cast_nullable_to_non_nullable
as String?,anomalies: null == anomalies ? _self.anomalies : anomalies // ignore: cast_nullable_to_non_nullable
as List<Anomaly>,loadingAnomalies: null == loadingAnomalies ? _self.loadingAnomalies : loadingAnomalies // ignore: cast_nullable_to_non_nullable
as bool,addingAnomaly: null == addingAnomaly ? _self.addingAnomaly : addingAnomaly // ignore: cast_nullable_to_non_nullable
as bool,updatingAnomaly: null == updatingAnomaly ? _self.updatingAnomaly : updatingAnomaly // ignore: cast_nullable_to_non_nullable
as bool,deletingAnomaly: null == deletingAnomaly ? _self.deletingAnomaly : deletingAnomaly // ignore: cast_nullable_to_non_nullable
as bool,anomalyError: freezed == anomalyError ? _self.anomalyError : anomalyError // ignore: cast_nullable_to_non_nullable
as String?,anomalyOperationSuccess: null == anomalyOperationSuccess ? _self.anomalyOperationSuccess : anomalyOperationSuccess // ignore: cast_nullable_to_non_nullable
as bool,offers: null == offers ? _self.offers : offers // ignore: cast_nullable_to_non_nullable
as List<Offer>,loadingOffers: null == loadingOffers ? _self.loadingOffers : loadingOffers // ignore: cast_nullable_to_non_nullable
as bool,creatingOffer: null == creatingOffer ? _self.creatingOffer : creatingOffer // ignore: cast_nullable_to_non_nullable
as bool,activatingOffer: null == activatingOffer ? _self.activatingOffer : activatingOffer // ignore: cast_nullable_to_non_nullable
as bool,offerError: freezed == offerError ? _self.offerError : offerError // ignore: cast_nullable_to_non_nullable
as String?,offerOperationSuccess: null == offerOperationSuccess ? _self.offerOperationSuccess : offerOperationSuccess // ignore: cast_nullable_to_non_nullable
as bool,scheduledNotifications: null == scheduledNotifications ? _self.scheduledNotifications : scheduledNotifications // ignore: cast_nullable_to_non_nullable
as List<ScheduledNotification>,loadingScheduledNotifications: null == loadingScheduledNotifications ? _self.loadingScheduledNotifications : loadingScheduledNotifications // ignore: cast_nullable_to_non_nullable
as bool,creatingScheduledNotification: null == creatingScheduledNotification ? _self.creatingScheduledNotification : creatingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,updatingScheduledNotification: null == updatingScheduledNotification ? _self.updatingScheduledNotification : updatingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,cancellingScheduledNotification: null == cancellingScheduledNotification ? _self.cancellingScheduledNotification : cancellingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,deletingScheduledNotification: null == deletingScheduledNotification ? _self.deletingScheduledNotification : deletingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,scheduledNotificationError: freezed == scheduledNotificationError ? _self.scheduledNotificationError : scheduledNotificationError // ignore: cast_nullable_to_non_nullable
as String?,scheduledNotificationOperationSuccess: null == scheduledNotificationOperationSuccess ? _self.scheduledNotificationOperationSuccess : scheduledNotificationOperationSuccess // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientState].
extension ClientStatePatterns on ClientState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientState value)  $default,){
final _that = this;
switch (_that) {
case _ClientState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientState value)?  $default,){
final _that = this;
switch (_that) {
case _ClientState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Client> clients,  Client? selectedClient,  ChatConversation? selectedChat,  List<ChatConversation> conversations,  int selectedTabIndex,  String? searchQuery,  List<Notification> notifications,  NotificationTarget groupNotificationTarget,  String? notificationSearchQuery,  String? alertFailure,  String? alertSuccess,  bool sendingClientNotification,  bool clientNotificationSentSuccessfully,  bool sendingGroupNotification,  bool groupNotificationSentSuccessfully,  bool sendingChatMessage,  List<AttachmentItem> attachmentsBeingUploaded,  bool pickingAttachment,  PriceGauge? priceGauge,  bool savingPriceGauge,  bool priceGaugeSavedSuccessfully,  String? priceGaugeError,  List<Anomaly> anomalies,  bool loadingAnomalies,  bool addingAnomaly,  bool updatingAnomaly,  bool deletingAnomaly,  String? anomalyError,  bool anomalyOperationSuccess,  List<Offer> offers,  bool loadingOffers,  bool creatingOffer,  bool activatingOffer,  String? offerError,  bool offerOperationSuccess,  List<ScheduledNotification> scheduledNotifications,  bool loadingScheduledNotifications,  bool creatingScheduledNotification,  bool updatingScheduledNotification,  bool cancellingScheduledNotification,  bool deletingScheduledNotification,  String? scheduledNotificationError,  bool scheduledNotificationOperationSuccess)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientState() when $default != null:
return $default(_that.clients,_that.selectedClient,_that.selectedChat,_that.conversations,_that.selectedTabIndex,_that.searchQuery,_that.notifications,_that.groupNotificationTarget,_that.notificationSearchQuery,_that.alertFailure,_that.alertSuccess,_that.sendingClientNotification,_that.clientNotificationSentSuccessfully,_that.sendingGroupNotification,_that.groupNotificationSentSuccessfully,_that.sendingChatMessage,_that.attachmentsBeingUploaded,_that.pickingAttachment,_that.priceGauge,_that.savingPriceGauge,_that.priceGaugeSavedSuccessfully,_that.priceGaugeError,_that.anomalies,_that.loadingAnomalies,_that.addingAnomaly,_that.updatingAnomaly,_that.deletingAnomaly,_that.anomalyError,_that.anomalyOperationSuccess,_that.offers,_that.loadingOffers,_that.creatingOffer,_that.activatingOffer,_that.offerError,_that.offerOperationSuccess,_that.scheduledNotifications,_that.loadingScheduledNotifications,_that.creatingScheduledNotification,_that.updatingScheduledNotification,_that.cancellingScheduledNotification,_that.deletingScheduledNotification,_that.scheduledNotificationError,_that.scheduledNotificationOperationSuccess);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Client> clients,  Client? selectedClient,  ChatConversation? selectedChat,  List<ChatConversation> conversations,  int selectedTabIndex,  String? searchQuery,  List<Notification> notifications,  NotificationTarget groupNotificationTarget,  String? notificationSearchQuery,  String? alertFailure,  String? alertSuccess,  bool sendingClientNotification,  bool clientNotificationSentSuccessfully,  bool sendingGroupNotification,  bool groupNotificationSentSuccessfully,  bool sendingChatMessage,  List<AttachmentItem> attachmentsBeingUploaded,  bool pickingAttachment,  PriceGauge? priceGauge,  bool savingPriceGauge,  bool priceGaugeSavedSuccessfully,  String? priceGaugeError,  List<Anomaly> anomalies,  bool loadingAnomalies,  bool addingAnomaly,  bool updatingAnomaly,  bool deletingAnomaly,  String? anomalyError,  bool anomalyOperationSuccess,  List<Offer> offers,  bool loadingOffers,  bool creatingOffer,  bool activatingOffer,  String? offerError,  bool offerOperationSuccess,  List<ScheduledNotification> scheduledNotifications,  bool loadingScheduledNotifications,  bool creatingScheduledNotification,  bool updatingScheduledNotification,  bool cancellingScheduledNotification,  bool deletingScheduledNotification,  String? scheduledNotificationError,  bool scheduledNotificationOperationSuccess)  $default,) {final _that = this;
switch (_that) {
case _ClientState():
return $default(_that.clients,_that.selectedClient,_that.selectedChat,_that.conversations,_that.selectedTabIndex,_that.searchQuery,_that.notifications,_that.groupNotificationTarget,_that.notificationSearchQuery,_that.alertFailure,_that.alertSuccess,_that.sendingClientNotification,_that.clientNotificationSentSuccessfully,_that.sendingGroupNotification,_that.groupNotificationSentSuccessfully,_that.sendingChatMessage,_that.attachmentsBeingUploaded,_that.pickingAttachment,_that.priceGauge,_that.savingPriceGauge,_that.priceGaugeSavedSuccessfully,_that.priceGaugeError,_that.anomalies,_that.loadingAnomalies,_that.addingAnomaly,_that.updatingAnomaly,_that.deletingAnomaly,_that.anomalyError,_that.anomalyOperationSuccess,_that.offers,_that.loadingOffers,_that.creatingOffer,_that.activatingOffer,_that.offerError,_that.offerOperationSuccess,_that.scheduledNotifications,_that.loadingScheduledNotifications,_that.creatingScheduledNotification,_that.updatingScheduledNotification,_that.cancellingScheduledNotification,_that.deletingScheduledNotification,_that.scheduledNotificationError,_that.scheduledNotificationOperationSuccess);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Client> clients,  Client? selectedClient,  ChatConversation? selectedChat,  List<ChatConversation> conversations,  int selectedTabIndex,  String? searchQuery,  List<Notification> notifications,  NotificationTarget groupNotificationTarget,  String? notificationSearchQuery,  String? alertFailure,  String? alertSuccess,  bool sendingClientNotification,  bool clientNotificationSentSuccessfully,  bool sendingGroupNotification,  bool groupNotificationSentSuccessfully,  bool sendingChatMessage,  List<AttachmentItem> attachmentsBeingUploaded,  bool pickingAttachment,  PriceGauge? priceGauge,  bool savingPriceGauge,  bool priceGaugeSavedSuccessfully,  String? priceGaugeError,  List<Anomaly> anomalies,  bool loadingAnomalies,  bool addingAnomaly,  bool updatingAnomaly,  bool deletingAnomaly,  String? anomalyError,  bool anomalyOperationSuccess,  List<Offer> offers,  bool loadingOffers,  bool creatingOffer,  bool activatingOffer,  String? offerError,  bool offerOperationSuccess,  List<ScheduledNotification> scheduledNotifications,  bool loadingScheduledNotifications,  bool creatingScheduledNotification,  bool updatingScheduledNotification,  bool cancellingScheduledNotification,  bool deletingScheduledNotification,  String? scheduledNotificationError,  bool scheduledNotificationOperationSuccess)?  $default,) {final _that = this;
switch (_that) {
case _ClientState() when $default != null:
return $default(_that.clients,_that.selectedClient,_that.selectedChat,_that.conversations,_that.selectedTabIndex,_that.searchQuery,_that.notifications,_that.groupNotificationTarget,_that.notificationSearchQuery,_that.alertFailure,_that.alertSuccess,_that.sendingClientNotification,_that.clientNotificationSentSuccessfully,_that.sendingGroupNotification,_that.groupNotificationSentSuccessfully,_that.sendingChatMessage,_that.attachmentsBeingUploaded,_that.pickingAttachment,_that.priceGauge,_that.savingPriceGauge,_that.priceGaugeSavedSuccessfully,_that.priceGaugeError,_that.anomalies,_that.loadingAnomalies,_that.addingAnomaly,_that.updatingAnomaly,_that.deletingAnomaly,_that.anomalyError,_that.anomalyOperationSuccess,_that.offers,_that.loadingOffers,_that.creatingOffer,_that.activatingOffer,_that.offerError,_that.offerOperationSuccess,_that.scheduledNotifications,_that.loadingScheduledNotifications,_that.creatingScheduledNotification,_that.updatingScheduledNotification,_that.cancellingScheduledNotification,_that.deletingScheduledNotification,_that.scheduledNotificationError,_that.scheduledNotificationOperationSuccess);case _:
  return null;

}
}

}

/// @nodoc


class _ClientState extends ClientState {
  const _ClientState({final  List<Client> clients = const [], this.selectedClient = null, this.selectedChat = null, final  List<ChatConversation> conversations = const [], this.selectedTabIndex = 0, this.searchQuery = null, final  List<Notification> notifications = const [], this.groupNotificationTarget = NotificationTarget.all, this.notificationSearchQuery = null, this.alertFailure = null, this.alertSuccess = null, this.sendingClientNotification = false, this.clientNotificationSentSuccessfully = false, this.sendingGroupNotification = false, this.groupNotificationSentSuccessfully = false, this.sendingChatMessage = false, final  List<AttachmentItem> attachmentsBeingUploaded = const [], this.pickingAttachment = false, this.priceGauge = null, this.savingPriceGauge = false, this.priceGaugeSavedSuccessfully = false, this.priceGaugeError = null, final  List<Anomaly> anomalies = const [], this.loadingAnomalies = false, this.addingAnomaly = false, this.updatingAnomaly = false, this.deletingAnomaly = false, this.anomalyError = null, this.anomalyOperationSuccess = false, final  List<Offer> offers = const [], this.loadingOffers = false, this.creatingOffer = false, this.activatingOffer = false, this.offerError = null, this.offerOperationSuccess = false, final  List<ScheduledNotification> scheduledNotifications = const [], this.loadingScheduledNotifications = false, this.creatingScheduledNotification = false, this.updatingScheduledNotification = false, this.cancellingScheduledNotification = false, this.deletingScheduledNotification = false, this.scheduledNotificationError = null, this.scheduledNotificationOperationSuccess = false}): _clients = clients,_conversations = conversations,_notifications = notifications,_attachmentsBeingUploaded = attachmentsBeingUploaded,_anomalies = anomalies,_offers = offers,_scheduledNotifications = scheduledNotifications,super._();
  

 final  List<Client> _clients;
@override@JsonKey() List<Client> get clients {
  if (_clients is EqualUnmodifiableListView) return _clients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_clients);
}

@override@JsonKey() final  Client? selectedClient;
@override@JsonKey() final  ChatConversation? selectedChat;
 final  List<ChatConversation> _conversations;
@override@JsonKey() List<ChatConversation> get conversations {
  if (_conversations is EqualUnmodifiableListView) return _conversations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conversations);
}

@override@JsonKey() final  int selectedTabIndex;
@override@JsonKey() final  String? searchQuery;
 final  List<Notification> _notifications;
@override@JsonKey() List<Notification> get notifications {
  if (_notifications is EqualUnmodifiableListView) return _notifications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notifications);
}

@override@JsonKey() final  NotificationTarget groupNotificationTarget;
@override@JsonKey() final  String? notificationSearchQuery;
@override@JsonKey() final  String? alertFailure;
@override@JsonKey() final  String? alertSuccess;
@override@JsonKey() final  bool sendingClientNotification;
@override@JsonKey() final  bool clientNotificationSentSuccessfully;
@override@JsonKey() final  bool sendingGroupNotification;
@override@JsonKey() final  bool groupNotificationSentSuccessfully;
@override@JsonKey() final  bool sendingChatMessage;
 final  List<AttachmentItem> _attachmentsBeingUploaded;
@override@JsonKey() List<AttachmentItem> get attachmentsBeingUploaded {
  if (_attachmentsBeingUploaded is EqualUnmodifiableListView) return _attachmentsBeingUploaded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachmentsBeingUploaded);
}

@override@JsonKey() final  bool pickingAttachment;
@override@JsonKey() final  PriceGauge? priceGauge;
@override@JsonKey() final  bool savingPriceGauge;
@override@JsonKey() final  bool priceGaugeSavedSuccessfully;
@override@JsonKey() final  String? priceGaugeError;
 final  List<Anomaly> _anomalies;
@override@JsonKey() List<Anomaly> get anomalies {
  if (_anomalies is EqualUnmodifiableListView) return _anomalies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_anomalies);
}

@override@JsonKey() final  bool loadingAnomalies;
@override@JsonKey() final  bool addingAnomaly;
@override@JsonKey() final  bool updatingAnomaly;
@override@JsonKey() final  bool deletingAnomaly;
@override@JsonKey() final  String? anomalyError;
@override@JsonKey() final  bool anomalyOperationSuccess;
 final  List<Offer> _offers;
@override@JsonKey() List<Offer> get offers {
  if (_offers is EqualUnmodifiableListView) return _offers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offers);
}

@override@JsonKey() final  bool loadingOffers;
@override@JsonKey() final  bool creatingOffer;
@override@JsonKey() final  bool activatingOffer;
@override@JsonKey() final  String? offerError;
@override@JsonKey() final  bool offerOperationSuccess;
 final  List<ScheduledNotification> _scheduledNotifications;
@override@JsonKey() List<ScheduledNotification> get scheduledNotifications {
  if (_scheduledNotifications is EqualUnmodifiableListView) return _scheduledNotifications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scheduledNotifications);
}

@override@JsonKey() final  bool loadingScheduledNotifications;
@override@JsonKey() final  bool creatingScheduledNotification;
@override@JsonKey() final  bool updatingScheduledNotification;
@override@JsonKey() final  bool cancellingScheduledNotification;
@override@JsonKey() final  bool deletingScheduledNotification;
@override@JsonKey() final  String? scheduledNotificationError;
@override@JsonKey() final  bool scheduledNotificationOperationSuccess;

/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientStateCopyWith<_ClientState> get copyWith => __$ClientStateCopyWithImpl<_ClientState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientState&&const DeepCollectionEquality().equals(other._clients, _clients)&&(identical(other.selectedClient, selectedClient) || other.selectedClient == selectedClient)&&(identical(other.selectedChat, selectedChat) || other.selectedChat == selectedChat)&&const DeepCollectionEquality().equals(other._conversations, _conversations)&&(identical(other.selectedTabIndex, selectedTabIndex) || other.selectedTabIndex == selectedTabIndex)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&const DeepCollectionEquality().equals(other._notifications, _notifications)&&(identical(other.groupNotificationTarget, groupNotificationTarget) || other.groupNotificationTarget == groupNotificationTarget)&&(identical(other.notificationSearchQuery, notificationSearchQuery) || other.notificationSearchQuery == notificationSearchQuery)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.sendingClientNotification, sendingClientNotification) || other.sendingClientNotification == sendingClientNotification)&&(identical(other.clientNotificationSentSuccessfully, clientNotificationSentSuccessfully) || other.clientNotificationSentSuccessfully == clientNotificationSentSuccessfully)&&(identical(other.sendingGroupNotification, sendingGroupNotification) || other.sendingGroupNotification == sendingGroupNotification)&&(identical(other.groupNotificationSentSuccessfully, groupNotificationSentSuccessfully) || other.groupNotificationSentSuccessfully == groupNotificationSentSuccessfully)&&(identical(other.sendingChatMessage, sendingChatMessage) || other.sendingChatMessage == sendingChatMessage)&&const DeepCollectionEquality().equals(other._attachmentsBeingUploaded, _attachmentsBeingUploaded)&&(identical(other.pickingAttachment, pickingAttachment) || other.pickingAttachment == pickingAttachment)&&(identical(other.priceGauge, priceGauge) || other.priceGauge == priceGauge)&&(identical(other.savingPriceGauge, savingPriceGauge) || other.savingPriceGauge == savingPriceGauge)&&(identical(other.priceGaugeSavedSuccessfully, priceGaugeSavedSuccessfully) || other.priceGaugeSavedSuccessfully == priceGaugeSavedSuccessfully)&&(identical(other.priceGaugeError, priceGaugeError) || other.priceGaugeError == priceGaugeError)&&const DeepCollectionEquality().equals(other._anomalies, _anomalies)&&(identical(other.loadingAnomalies, loadingAnomalies) || other.loadingAnomalies == loadingAnomalies)&&(identical(other.addingAnomaly, addingAnomaly) || other.addingAnomaly == addingAnomaly)&&(identical(other.updatingAnomaly, updatingAnomaly) || other.updatingAnomaly == updatingAnomaly)&&(identical(other.deletingAnomaly, deletingAnomaly) || other.deletingAnomaly == deletingAnomaly)&&(identical(other.anomalyError, anomalyError) || other.anomalyError == anomalyError)&&(identical(other.anomalyOperationSuccess, anomalyOperationSuccess) || other.anomalyOperationSuccess == anomalyOperationSuccess)&&const DeepCollectionEquality().equals(other._offers, _offers)&&(identical(other.loadingOffers, loadingOffers) || other.loadingOffers == loadingOffers)&&(identical(other.creatingOffer, creatingOffer) || other.creatingOffer == creatingOffer)&&(identical(other.activatingOffer, activatingOffer) || other.activatingOffer == activatingOffer)&&(identical(other.offerError, offerError) || other.offerError == offerError)&&(identical(other.offerOperationSuccess, offerOperationSuccess) || other.offerOperationSuccess == offerOperationSuccess)&&const DeepCollectionEquality().equals(other._scheduledNotifications, _scheduledNotifications)&&(identical(other.loadingScheduledNotifications, loadingScheduledNotifications) || other.loadingScheduledNotifications == loadingScheduledNotifications)&&(identical(other.creatingScheduledNotification, creatingScheduledNotification) || other.creatingScheduledNotification == creatingScheduledNotification)&&(identical(other.updatingScheduledNotification, updatingScheduledNotification) || other.updatingScheduledNotification == updatingScheduledNotification)&&(identical(other.cancellingScheduledNotification, cancellingScheduledNotification) || other.cancellingScheduledNotification == cancellingScheduledNotification)&&(identical(other.deletingScheduledNotification, deletingScheduledNotification) || other.deletingScheduledNotification == deletingScheduledNotification)&&(identical(other.scheduledNotificationError, scheduledNotificationError) || other.scheduledNotificationError == scheduledNotificationError)&&(identical(other.scheduledNotificationOperationSuccess, scheduledNotificationOperationSuccess) || other.scheduledNotificationOperationSuccess == scheduledNotificationOperationSuccess));
}


@override
int get hashCode => Object.hashAll([runtimeType,const DeepCollectionEquality().hash(_clients),selectedClient,selectedChat,const DeepCollectionEquality().hash(_conversations),selectedTabIndex,searchQuery,const DeepCollectionEquality().hash(_notifications),groupNotificationTarget,notificationSearchQuery,alertFailure,alertSuccess,sendingClientNotification,clientNotificationSentSuccessfully,sendingGroupNotification,groupNotificationSentSuccessfully,sendingChatMessage,const DeepCollectionEquality().hash(_attachmentsBeingUploaded),pickingAttachment,priceGauge,savingPriceGauge,priceGaugeSavedSuccessfully,priceGaugeError,const DeepCollectionEquality().hash(_anomalies),loadingAnomalies,addingAnomaly,updatingAnomaly,deletingAnomaly,anomalyError,anomalyOperationSuccess,const DeepCollectionEquality().hash(_offers),loadingOffers,creatingOffer,activatingOffer,offerError,offerOperationSuccess,const DeepCollectionEquality().hash(_scheduledNotifications),loadingScheduledNotifications,creatingScheduledNotification,updatingScheduledNotification,cancellingScheduledNotification,deletingScheduledNotification,scheduledNotificationError,scheduledNotificationOperationSuccess]);

@override
String toString() {
  return 'ClientState(clients: $clients, selectedClient: $selectedClient, selectedChat: $selectedChat, conversations: $conversations, selectedTabIndex: $selectedTabIndex, searchQuery: $searchQuery, notifications: $notifications, groupNotificationTarget: $groupNotificationTarget, notificationSearchQuery: $notificationSearchQuery, alertFailure: $alertFailure, alertSuccess: $alertSuccess, sendingClientNotification: $sendingClientNotification, clientNotificationSentSuccessfully: $clientNotificationSentSuccessfully, sendingGroupNotification: $sendingGroupNotification, groupNotificationSentSuccessfully: $groupNotificationSentSuccessfully, sendingChatMessage: $sendingChatMessage, attachmentsBeingUploaded: $attachmentsBeingUploaded, pickingAttachment: $pickingAttachment, priceGauge: $priceGauge, savingPriceGauge: $savingPriceGauge, priceGaugeSavedSuccessfully: $priceGaugeSavedSuccessfully, priceGaugeError: $priceGaugeError, anomalies: $anomalies, loadingAnomalies: $loadingAnomalies, addingAnomaly: $addingAnomaly, updatingAnomaly: $updatingAnomaly, deletingAnomaly: $deletingAnomaly, anomalyError: $anomalyError, anomalyOperationSuccess: $anomalyOperationSuccess, offers: $offers, loadingOffers: $loadingOffers, creatingOffer: $creatingOffer, activatingOffer: $activatingOffer, offerError: $offerError, offerOperationSuccess: $offerOperationSuccess, scheduledNotifications: $scheduledNotifications, loadingScheduledNotifications: $loadingScheduledNotifications, creatingScheduledNotification: $creatingScheduledNotification, updatingScheduledNotification: $updatingScheduledNotification, cancellingScheduledNotification: $cancellingScheduledNotification, deletingScheduledNotification: $deletingScheduledNotification, scheduledNotificationError: $scheduledNotificationError, scheduledNotificationOperationSuccess: $scheduledNotificationOperationSuccess)';
}


}

/// @nodoc
abstract mixin class _$ClientStateCopyWith<$Res> implements $ClientStateCopyWith<$Res> {
  factory _$ClientStateCopyWith(_ClientState value, $Res Function(_ClientState) _then) = __$ClientStateCopyWithImpl;
@override @useResult
$Res call({
 List<Client> clients, Client? selectedClient, ChatConversation? selectedChat, List<ChatConversation> conversations, int selectedTabIndex, String? searchQuery, List<Notification> notifications, NotificationTarget groupNotificationTarget, String? notificationSearchQuery, String? alertFailure, String? alertSuccess, bool sendingClientNotification, bool clientNotificationSentSuccessfully, bool sendingGroupNotification, bool groupNotificationSentSuccessfully, bool sendingChatMessage, List<AttachmentItem> attachmentsBeingUploaded, bool pickingAttachment, PriceGauge? priceGauge, bool savingPriceGauge, bool priceGaugeSavedSuccessfully, String? priceGaugeError, List<Anomaly> anomalies, bool loadingAnomalies, bool addingAnomaly, bool updatingAnomaly, bool deletingAnomaly, String? anomalyError, bool anomalyOperationSuccess, List<Offer> offers, bool loadingOffers, bool creatingOffer, bool activatingOffer, String? offerError, bool offerOperationSuccess, List<ScheduledNotification> scheduledNotifications, bool loadingScheduledNotifications, bool creatingScheduledNotification, bool updatingScheduledNotification, bool cancellingScheduledNotification, bool deletingScheduledNotification, String? scheduledNotificationError, bool scheduledNotificationOperationSuccess
});




}
/// @nodoc
class __$ClientStateCopyWithImpl<$Res>
    implements _$ClientStateCopyWith<$Res> {
  __$ClientStateCopyWithImpl(this._self, this._then);

  final _ClientState _self;
  final $Res Function(_ClientState) _then;

/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clients = null,Object? selectedClient = freezed,Object? selectedChat = freezed,Object? conversations = null,Object? selectedTabIndex = null,Object? searchQuery = freezed,Object? notifications = null,Object? groupNotificationTarget = null,Object? notificationSearchQuery = freezed,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? sendingClientNotification = null,Object? clientNotificationSentSuccessfully = null,Object? sendingGroupNotification = null,Object? groupNotificationSentSuccessfully = null,Object? sendingChatMessage = null,Object? attachmentsBeingUploaded = null,Object? pickingAttachment = null,Object? priceGauge = freezed,Object? savingPriceGauge = null,Object? priceGaugeSavedSuccessfully = null,Object? priceGaugeError = freezed,Object? anomalies = null,Object? loadingAnomalies = null,Object? addingAnomaly = null,Object? updatingAnomaly = null,Object? deletingAnomaly = null,Object? anomalyError = freezed,Object? anomalyOperationSuccess = null,Object? offers = null,Object? loadingOffers = null,Object? creatingOffer = null,Object? activatingOffer = null,Object? offerError = freezed,Object? offerOperationSuccess = null,Object? scheduledNotifications = null,Object? loadingScheduledNotifications = null,Object? creatingScheduledNotification = null,Object? updatingScheduledNotification = null,Object? cancellingScheduledNotification = null,Object? deletingScheduledNotification = null,Object? scheduledNotificationError = freezed,Object? scheduledNotificationOperationSuccess = null,}) {
  return _then(_ClientState(
clients: null == clients ? _self._clients : clients // ignore: cast_nullable_to_non_nullable
as List<Client>,selectedClient: freezed == selectedClient ? _self.selectedClient : selectedClient // ignore: cast_nullable_to_non_nullable
as Client?,selectedChat: freezed == selectedChat ? _self.selectedChat : selectedChat // ignore: cast_nullable_to_non_nullable
as ChatConversation?,conversations: null == conversations ? _self._conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ChatConversation>,selectedTabIndex: null == selectedTabIndex ? _self.selectedTabIndex : selectedTabIndex // ignore: cast_nullable_to_non_nullable
as int,searchQuery: freezed == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String?,notifications: null == notifications ? _self._notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<Notification>,groupNotificationTarget: null == groupNotificationTarget ? _self.groupNotificationTarget : groupNotificationTarget // ignore: cast_nullable_to_non_nullable
as NotificationTarget,notificationSearchQuery: freezed == notificationSearchQuery ? _self.notificationSearchQuery : notificationSearchQuery // ignore: cast_nullable_to_non_nullable
as String?,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,sendingClientNotification: null == sendingClientNotification ? _self.sendingClientNotification : sendingClientNotification // ignore: cast_nullable_to_non_nullable
as bool,clientNotificationSentSuccessfully: null == clientNotificationSentSuccessfully ? _self.clientNotificationSentSuccessfully : clientNotificationSentSuccessfully // ignore: cast_nullable_to_non_nullable
as bool,sendingGroupNotification: null == sendingGroupNotification ? _self.sendingGroupNotification : sendingGroupNotification // ignore: cast_nullable_to_non_nullable
as bool,groupNotificationSentSuccessfully: null == groupNotificationSentSuccessfully ? _self.groupNotificationSentSuccessfully : groupNotificationSentSuccessfully // ignore: cast_nullable_to_non_nullable
as bool,sendingChatMessage: null == sendingChatMessage ? _self.sendingChatMessage : sendingChatMessage // ignore: cast_nullable_to_non_nullable
as bool,attachmentsBeingUploaded: null == attachmentsBeingUploaded ? _self._attachmentsBeingUploaded : attachmentsBeingUploaded // ignore: cast_nullable_to_non_nullable
as List<AttachmentItem>,pickingAttachment: null == pickingAttachment ? _self.pickingAttachment : pickingAttachment // ignore: cast_nullable_to_non_nullable
as bool,priceGauge: freezed == priceGauge ? _self.priceGauge : priceGauge // ignore: cast_nullable_to_non_nullable
as PriceGauge?,savingPriceGauge: null == savingPriceGauge ? _self.savingPriceGauge : savingPriceGauge // ignore: cast_nullable_to_non_nullable
as bool,priceGaugeSavedSuccessfully: null == priceGaugeSavedSuccessfully ? _self.priceGaugeSavedSuccessfully : priceGaugeSavedSuccessfully // ignore: cast_nullable_to_non_nullable
as bool,priceGaugeError: freezed == priceGaugeError ? _self.priceGaugeError : priceGaugeError // ignore: cast_nullable_to_non_nullable
as String?,anomalies: null == anomalies ? _self._anomalies : anomalies // ignore: cast_nullable_to_non_nullable
as List<Anomaly>,loadingAnomalies: null == loadingAnomalies ? _self.loadingAnomalies : loadingAnomalies // ignore: cast_nullable_to_non_nullable
as bool,addingAnomaly: null == addingAnomaly ? _self.addingAnomaly : addingAnomaly // ignore: cast_nullable_to_non_nullable
as bool,updatingAnomaly: null == updatingAnomaly ? _self.updatingAnomaly : updatingAnomaly // ignore: cast_nullable_to_non_nullable
as bool,deletingAnomaly: null == deletingAnomaly ? _self.deletingAnomaly : deletingAnomaly // ignore: cast_nullable_to_non_nullable
as bool,anomalyError: freezed == anomalyError ? _self.anomalyError : anomalyError // ignore: cast_nullable_to_non_nullable
as String?,anomalyOperationSuccess: null == anomalyOperationSuccess ? _self.anomalyOperationSuccess : anomalyOperationSuccess // ignore: cast_nullable_to_non_nullable
as bool,offers: null == offers ? _self._offers : offers // ignore: cast_nullable_to_non_nullable
as List<Offer>,loadingOffers: null == loadingOffers ? _self.loadingOffers : loadingOffers // ignore: cast_nullable_to_non_nullable
as bool,creatingOffer: null == creatingOffer ? _self.creatingOffer : creatingOffer // ignore: cast_nullable_to_non_nullable
as bool,activatingOffer: null == activatingOffer ? _self.activatingOffer : activatingOffer // ignore: cast_nullable_to_non_nullable
as bool,offerError: freezed == offerError ? _self.offerError : offerError // ignore: cast_nullable_to_non_nullable
as String?,offerOperationSuccess: null == offerOperationSuccess ? _self.offerOperationSuccess : offerOperationSuccess // ignore: cast_nullable_to_non_nullable
as bool,scheduledNotifications: null == scheduledNotifications ? _self._scheduledNotifications : scheduledNotifications // ignore: cast_nullable_to_non_nullable
as List<ScheduledNotification>,loadingScheduledNotifications: null == loadingScheduledNotifications ? _self.loadingScheduledNotifications : loadingScheduledNotifications // ignore: cast_nullable_to_non_nullable
as bool,creatingScheduledNotification: null == creatingScheduledNotification ? _self.creatingScheduledNotification : creatingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,updatingScheduledNotification: null == updatingScheduledNotification ? _self.updatingScheduledNotification : updatingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,cancellingScheduledNotification: null == cancellingScheduledNotification ? _self.cancellingScheduledNotification : cancellingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,deletingScheduledNotification: null == deletingScheduledNotification ? _self.deletingScheduledNotification : deletingScheduledNotification // ignore: cast_nullable_to_non_nullable
as bool,scheduledNotificationError: freezed == scheduledNotificationError ? _self.scheduledNotificationError : scheduledNotificationError // ignore: cast_nullable_to_non_nullable
as String?,scheduledNotificationOperationSuccess: null == scheduledNotificationOperationSuccess ? _self.scheduledNotificationOperationSuccess : scheduledNotificationOperationSuccess // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
