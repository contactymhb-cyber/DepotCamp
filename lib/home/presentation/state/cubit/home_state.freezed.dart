// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeState {

 Client? get client; List<ChatMessage> get chatMessages; ChatMetadata? get chatMetadata; bool get loading; String? get alertFailure; String? get alertSuccess; bool get updatingMode; bool get updatingReferrals; bool get updatingSellPrice; bool get acceptingImmediateSell; bool get sendingMessage; List<NotificationEntity> get notifications; bool get loadingNotifications; List<AttachmentItem> get attachmentsBeingUploaded; bool get pickingAttachment; PriceGauge? get priceGauge; bool get boostingSellPrice;
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeStateCopyWith<HomeState> get copyWith => _$HomeStateCopyWithImpl<HomeState>(this as HomeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState&&(identical(other.client, client) || other.client == client)&&const DeepCollectionEquality().equals(other.chatMessages, chatMessages)&&(identical(other.chatMetadata, chatMetadata) || other.chatMetadata == chatMetadata)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.updatingMode, updatingMode) || other.updatingMode == updatingMode)&&(identical(other.updatingReferrals, updatingReferrals) || other.updatingReferrals == updatingReferrals)&&(identical(other.updatingSellPrice, updatingSellPrice) || other.updatingSellPrice == updatingSellPrice)&&(identical(other.acceptingImmediateSell, acceptingImmediateSell) || other.acceptingImmediateSell == acceptingImmediateSell)&&(identical(other.sendingMessage, sendingMessage) || other.sendingMessage == sendingMessage)&&const DeepCollectionEquality().equals(other.notifications, notifications)&&(identical(other.loadingNotifications, loadingNotifications) || other.loadingNotifications == loadingNotifications)&&const DeepCollectionEquality().equals(other.attachmentsBeingUploaded, attachmentsBeingUploaded)&&(identical(other.pickingAttachment, pickingAttachment) || other.pickingAttachment == pickingAttachment)&&(identical(other.priceGauge, priceGauge) || other.priceGauge == priceGauge)&&(identical(other.boostingSellPrice, boostingSellPrice) || other.boostingSellPrice == boostingSellPrice));
}


@override
int get hashCode => Object.hash(runtimeType,client,const DeepCollectionEquality().hash(chatMessages),chatMetadata,loading,alertFailure,alertSuccess,updatingMode,updatingReferrals,updatingSellPrice,acceptingImmediateSell,sendingMessage,const DeepCollectionEquality().hash(notifications),loadingNotifications,const DeepCollectionEquality().hash(attachmentsBeingUploaded),pickingAttachment,priceGauge,boostingSellPrice);

@override
String toString() {
  return 'HomeState(client: $client, chatMessages: $chatMessages, chatMetadata: $chatMetadata, loading: $loading, alertFailure: $alertFailure, alertSuccess: $alertSuccess, updatingMode: $updatingMode, updatingReferrals: $updatingReferrals, updatingSellPrice: $updatingSellPrice, acceptingImmediateSell: $acceptingImmediateSell, sendingMessage: $sendingMessage, notifications: $notifications, loadingNotifications: $loadingNotifications, attachmentsBeingUploaded: $attachmentsBeingUploaded, pickingAttachment: $pickingAttachment, priceGauge: $priceGauge, boostingSellPrice: $boostingSellPrice)';
}


}

/// @nodoc
abstract mixin class $HomeStateCopyWith<$Res>  {
  factory $HomeStateCopyWith(HomeState value, $Res Function(HomeState) _then) = _$HomeStateCopyWithImpl;
@useResult
$Res call({
 Client? client, List<ChatMessage> chatMessages, ChatMetadata? chatMetadata, bool loading, String? alertFailure, String? alertSuccess, bool updatingMode, bool updatingReferrals, bool updatingSellPrice, bool acceptingImmediateSell, bool sendingMessage, List<NotificationEntity> notifications, bool loadingNotifications, List<AttachmentItem> attachmentsBeingUploaded, bool pickingAttachment, PriceGauge? priceGauge, bool boostingSellPrice
});




}
/// @nodoc
class _$HomeStateCopyWithImpl<$Res>
    implements $HomeStateCopyWith<$Res> {
  _$HomeStateCopyWithImpl(this._self, this._then);

  final HomeState _self;
  final $Res Function(HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? client = freezed,Object? chatMessages = null,Object? chatMetadata = freezed,Object? loading = null,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? updatingMode = null,Object? updatingReferrals = null,Object? updatingSellPrice = null,Object? acceptingImmediateSell = null,Object? sendingMessage = null,Object? notifications = null,Object? loadingNotifications = null,Object? attachmentsBeingUploaded = null,Object? pickingAttachment = null,Object? priceGauge = freezed,Object? boostingSellPrice = null,}) {
  return _then(_self.copyWith(
client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as Client?,chatMessages: null == chatMessages ? _self.chatMessages : chatMessages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,chatMetadata: freezed == chatMetadata ? _self.chatMetadata : chatMetadata // ignore: cast_nullable_to_non_nullable
as ChatMetadata?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,updatingMode: null == updatingMode ? _self.updatingMode : updatingMode // ignore: cast_nullable_to_non_nullable
as bool,updatingReferrals: null == updatingReferrals ? _self.updatingReferrals : updatingReferrals // ignore: cast_nullable_to_non_nullable
as bool,updatingSellPrice: null == updatingSellPrice ? _self.updatingSellPrice : updatingSellPrice // ignore: cast_nullable_to_non_nullable
as bool,acceptingImmediateSell: null == acceptingImmediateSell ? _self.acceptingImmediateSell : acceptingImmediateSell // ignore: cast_nullable_to_non_nullable
as bool,sendingMessage: null == sendingMessage ? _self.sendingMessage : sendingMessage // ignore: cast_nullable_to_non_nullable
as bool,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<NotificationEntity>,loadingNotifications: null == loadingNotifications ? _self.loadingNotifications : loadingNotifications // ignore: cast_nullable_to_non_nullable
as bool,attachmentsBeingUploaded: null == attachmentsBeingUploaded ? _self.attachmentsBeingUploaded : attachmentsBeingUploaded // ignore: cast_nullable_to_non_nullable
as List<AttachmentItem>,pickingAttachment: null == pickingAttachment ? _self.pickingAttachment : pickingAttachment // ignore: cast_nullable_to_non_nullable
as bool,priceGauge: freezed == priceGauge ? _self.priceGauge : priceGauge // ignore: cast_nullable_to_non_nullable
as PriceGauge?,boostingSellPrice: null == boostingSellPrice ? _self.boostingSellPrice : boostingSellPrice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeState value)  $default,){
final _that = this;
switch (_that) {
case _HomeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeState value)?  $default,){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Client? client,  List<ChatMessage> chatMessages,  ChatMetadata? chatMetadata,  bool loading,  String? alertFailure,  String? alertSuccess,  bool updatingMode,  bool updatingReferrals,  bool updatingSellPrice,  bool acceptingImmediateSell,  bool sendingMessage,  List<NotificationEntity> notifications,  bool loadingNotifications,  List<AttachmentItem> attachmentsBeingUploaded,  bool pickingAttachment,  PriceGauge? priceGauge,  bool boostingSellPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.client,_that.chatMessages,_that.chatMetadata,_that.loading,_that.alertFailure,_that.alertSuccess,_that.updatingMode,_that.updatingReferrals,_that.updatingSellPrice,_that.acceptingImmediateSell,_that.sendingMessage,_that.notifications,_that.loadingNotifications,_that.attachmentsBeingUploaded,_that.pickingAttachment,_that.priceGauge,_that.boostingSellPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Client? client,  List<ChatMessage> chatMessages,  ChatMetadata? chatMetadata,  bool loading,  String? alertFailure,  String? alertSuccess,  bool updatingMode,  bool updatingReferrals,  bool updatingSellPrice,  bool acceptingImmediateSell,  bool sendingMessage,  List<NotificationEntity> notifications,  bool loadingNotifications,  List<AttachmentItem> attachmentsBeingUploaded,  bool pickingAttachment,  PriceGauge? priceGauge,  bool boostingSellPrice)  $default,) {final _that = this;
switch (_that) {
case _HomeState():
return $default(_that.client,_that.chatMessages,_that.chatMetadata,_that.loading,_that.alertFailure,_that.alertSuccess,_that.updatingMode,_that.updatingReferrals,_that.updatingSellPrice,_that.acceptingImmediateSell,_that.sendingMessage,_that.notifications,_that.loadingNotifications,_that.attachmentsBeingUploaded,_that.pickingAttachment,_that.priceGauge,_that.boostingSellPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Client? client,  List<ChatMessage> chatMessages,  ChatMetadata? chatMetadata,  bool loading,  String? alertFailure,  String? alertSuccess,  bool updatingMode,  bool updatingReferrals,  bool updatingSellPrice,  bool acceptingImmediateSell,  bool sendingMessage,  List<NotificationEntity> notifications,  bool loadingNotifications,  List<AttachmentItem> attachmentsBeingUploaded,  bool pickingAttachment,  PriceGauge? priceGauge,  bool boostingSellPrice)?  $default,) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.client,_that.chatMessages,_that.chatMetadata,_that.loading,_that.alertFailure,_that.alertSuccess,_that.updatingMode,_that.updatingReferrals,_that.updatingSellPrice,_that.acceptingImmediateSell,_that.sendingMessage,_that.notifications,_that.loadingNotifications,_that.attachmentsBeingUploaded,_that.pickingAttachment,_that.priceGauge,_that.boostingSellPrice);case _:
  return null;

}
}

}

/// @nodoc


class _HomeState extends HomeState {
   _HomeState({this.client = null, final  List<ChatMessage> chatMessages = const <ChatMessage>[], this.chatMetadata = null, this.loading = false, this.alertFailure = null, this.alertSuccess = null, this.updatingMode = false, this.updatingReferrals = false, this.updatingSellPrice = false, this.acceptingImmediateSell = false, this.sendingMessage = false, final  List<NotificationEntity> notifications = const <NotificationEntity>[], this.loadingNotifications = false, final  List<AttachmentItem> attachmentsBeingUploaded = const <AttachmentItem>[], this.pickingAttachment = false, this.priceGauge = null, this.boostingSellPrice = false}): _chatMessages = chatMessages,_notifications = notifications,_attachmentsBeingUploaded = attachmentsBeingUploaded,super._();
  

@override@JsonKey() final  Client? client;
 final  List<ChatMessage> _chatMessages;
@override@JsonKey() List<ChatMessage> get chatMessages {
  if (_chatMessages is EqualUnmodifiableListView) return _chatMessages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chatMessages);
}

@override@JsonKey() final  ChatMetadata? chatMetadata;
@override@JsonKey() final  bool loading;
@override@JsonKey() final  String? alertFailure;
@override@JsonKey() final  String? alertSuccess;
@override@JsonKey() final  bool updatingMode;
@override@JsonKey() final  bool updatingReferrals;
@override@JsonKey() final  bool updatingSellPrice;
@override@JsonKey() final  bool acceptingImmediateSell;
@override@JsonKey() final  bool sendingMessage;
 final  List<NotificationEntity> _notifications;
@override@JsonKey() List<NotificationEntity> get notifications {
  if (_notifications is EqualUnmodifiableListView) return _notifications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notifications);
}

@override@JsonKey() final  bool loadingNotifications;
 final  List<AttachmentItem> _attachmentsBeingUploaded;
@override@JsonKey() List<AttachmentItem> get attachmentsBeingUploaded {
  if (_attachmentsBeingUploaded is EqualUnmodifiableListView) return _attachmentsBeingUploaded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachmentsBeingUploaded);
}

@override@JsonKey() final  bool pickingAttachment;
@override@JsonKey() final  PriceGauge? priceGauge;
@override@JsonKey() final  bool boostingSellPrice;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeStateCopyWith<_HomeState> get copyWith => __$HomeStateCopyWithImpl<_HomeState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeState&&(identical(other.client, client) || other.client == client)&&const DeepCollectionEquality().equals(other._chatMessages, _chatMessages)&&(identical(other.chatMetadata, chatMetadata) || other.chatMetadata == chatMetadata)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.updatingMode, updatingMode) || other.updatingMode == updatingMode)&&(identical(other.updatingReferrals, updatingReferrals) || other.updatingReferrals == updatingReferrals)&&(identical(other.updatingSellPrice, updatingSellPrice) || other.updatingSellPrice == updatingSellPrice)&&(identical(other.acceptingImmediateSell, acceptingImmediateSell) || other.acceptingImmediateSell == acceptingImmediateSell)&&(identical(other.sendingMessage, sendingMessage) || other.sendingMessage == sendingMessage)&&const DeepCollectionEquality().equals(other._notifications, _notifications)&&(identical(other.loadingNotifications, loadingNotifications) || other.loadingNotifications == loadingNotifications)&&const DeepCollectionEquality().equals(other._attachmentsBeingUploaded, _attachmentsBeingUploaded)&&(identical(other.pickingAttachment, pickingAttachment) || other.pickingAttachment == pickingAttachment)&&(identical(other.priceGauge, priceGauge) || other.priceGauge == priceGauge)&&(identical(other.boostingSellPrice, boostingSellPrice) || other.boostingSellPrice == boostingSellPrice));
}


@override
int get hashCode => Object.hash(runtimeType,client,const DeepCollectionEquality().hash(_chatMessages),chatMetadata,loading,alertFailure,alertSuccess,updatingMode,updatingReferrals,updatingSellPrice,acceptingImmediateSell,sendingMessage,const DeepCollectionEquality().hash(_notifications),loadingNotifications,const DeepCollectionEquality().hash(_attachmentsBeingUploaded),pickingAttachment,priceGauge,boostingSellPrice);

@override
String toString() {
  return 'HomeState(client: $client, chatMessages: $chatMessages, chatMetadata: $chatMetadata, loading: $loading, alertFailure: $alertFailure, alertSuccess: $alertSuccess, updatingMode: $updatingMode, updatingReferrals: $updatingReferrals, updatingSellPrice: $updatingSellPrice, acceptingImmediateSell: $acceptingImmediateSell, sendingMessage: $sendingMessage, notifications: $notifications, loadingNotifications: $loadingNotifications, attachmentsBeingUploaded: $attachmentsBeingUploaded, pickingAttachment: $pickingAttachment, priceGauge: $priceGauge, boostingSellPrice: $boostingSellPrice)';
}


}

/// @nodoc
abstract mixin class _$HomeStateCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory _$HomeStateCopyWith(_HomeState value, $Res Function(_HomeState) _then) = __$HomeStateCopyWithImpl;
@override @useResult
$Res call({
 Client? client, List<ChatMessage> chatMessages, ChatMetadata? chatMetadata, bool loading, String? alertFailure, String? alertSuccess, bool updatingMode, bool updatingReferrals, bool updatingSellPrice, bool acceptingImmediateSell, bool sendingMessage, List<NotificationEntity> notifications, bool loadingNotifications, List<AttachmentItem> attachmentsBeingUploaded, bool pickingAttachment, PriceGauge? priceGauge, bool boostingSellPrice
});




}
/// @nodoc
class __$HomeStateCopyWithImpl<$Res>
    implements _$HomeStateCopyWith<$Res> {
  __$HomeStateCopyWithImpl(this._self, this._then);

  final _HomeState _self;
  final $Res Function(_HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? client = freezed,Object? chatMessages = null,Object? chatMetadata = freezed,Object? loading = null,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? updatingMode = null,Object? updatingReferrals = null,Object? updatingSellPrice = null,Object? acceptingImmediateSell = null,Object? sendingMessage = null,Object? notifications = null,Object? loadingNotifications = null,Object? attachmentsBeingUploaded = null,Object? pickingAttachment = null,Object? priceGauge = freezed,Object? boostingSellPrice = null,}) {
  return _then(_HomeState(
client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as Client?,chatMessages: null == chatMessages ? _self._chatMessages : chatMessages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,chatMetadata: freezed == chatMetadata ? _self.chatMetadata : chatMetadata // ignore: cast_nullable_to_non_nullable
as ChatMetadata?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,updatingMode: null == updatingMode ? _self.updatingMode : updatingMode // ignore: cast_nullable_to_non_nullable
as bool,updatingReferrals: null == updatingReferrals ? _self.updatingReferrals : updatingReferrals // ignore: cast_nullable_to_non_nullable
as bool,updatingSellPrice: null == updatingSellPrice ? _self.updatingSellPrice : updatingSellPrice // ignore: cast_nullable_to_non_nullable
as bool,acceptingImmediateSell: null == acceptingImmediateSell ? _self.acceptingImmediateSell : acceptingImmediateSell // ignore: cast_nullable_to_non_nullable
as bool,sendingMessage: null == sendingMessage ? _self.sendingMessage : sendingMessage // ignore: cast_nullable_to_non_nullable
as bool,notifications: null == notifications ? _self._notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<NotificationEntity>,loadingNotifications: null == loadingNotifications ? _self.loadingNotifications : loadingNotifications // ignore: cast_nullable_to_non_nullable
as bool,attachmentsBeingUploaded: null == attachmentsBeingUploaded ? _self._attachmentsBeingUploaded : attachmentsBeingUploaded // ignore: cast_nullable_to_non_nullable
as List<AttachmentItem>,pickingAttachment: null == pickingAttachment ? _self.pickingAttachment : pickingAttachment // ignore: cast_nullable_to_non_nullable
as bool,priceGauge: freezed == priceGauge ? _self.priceGauge : priceGauge // ignore: cast_nullable_to_non_nullable
as PriceGauge?,boostingSellPrice: null == boostingSellPrice ? _self.boostingSellPrice : boostingSellPrice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
