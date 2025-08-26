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

 Client? get client; bool get loading; String? get alertFailure; String? get alertSuccess; bool get updatingMode; bool get updatingReferrals; bool get updatingSellPrice; bool get acceptingImmediateSell;
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeStateCopyWith<HomeState> get copyWith => _$HomeStateCopyWithImpl<HomeState>(this as HomeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState&&(identical(other.client, client) || other.client == client)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.updatingMode, updatingMode) || other.updatingMode == updatingMode)&&(identical(other.updatingReferrals, updatingReferrals) || other.updatingReferrals == updatingReferrals)&&(identical(other.updatingSellPrice, updatingSellPrice) || other.updatingSellPrice == updatingSellPrice)&&(identical(other.acceptingImmediateSell, acceptingImmediateSell) || other.acceptingImmediateSell == acceptingImmediateSell));
}


@override
int get hashCode => Object.hash(runtimeType,client,loading,alertFailure,alertSuccess,updatingMode,updatingReferrals,updatingSellPrice,acceptingImmediateSell);

@override
String toString() {
  return 'HomeState(client: $client, loading: $loading, alertFailure: $alertFailure, alertSuccess: $alertSuccess, updatingMode: $updatingMode, updatingReferrals: $updatingReferrals, updatingSellPrice: $updatingSellPrice, acceptingImmediateSell: $acceptingImmediateSell)';
}


}

/// @nodoc
abstract mixin class $HomeStateCopyWith<$Res>  {
  factory $HomeStateCopyWith(HomeState value, $Res Function(HomeState) _then) = _$HomeStateCopyWithImpl;
@useResult
$Res call({
 Client? client, bool loading, String? alertFailure, String? alertSuccess, bool updatingMode, bool updatingReferrals, bool updatingSellPrice, bool acceptingImmediateSell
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
@pragma('vm:prefer-inline') @override $Res call({Object? client = freezed,Object? loading = null,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? updatingMode = null,Object? updatingReferrals = null,Object? updatingSellPrice = null,Object? acceptingImmediateSell = null,}) {
  return _then(_self.copyWith(
client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as Client?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,updatingMode: null == updatingMode ? _self.updatingMode : updatingMode // ignore: cast_nullable_to_non_nullable
as bool,updatingReferrals: null == updatingReferrals ? _self.updatingReferrals : updatingReferrals // ignore: cast_nullable_to_non_nullable
as bool,updatingSellPrice: null == updatingSellPrice ? _self.updatingSellPrice : updatingSellPrice // ignore: cast_nullable_to_non_nullable
as bool,acceptingImmediateSell: null == acceptingImmediateSell ? _self.acceptingImmediateSell : acceptingImmediateSell // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Client? client,  bool loading,  String? alertFailure,  String? alertSuccess,  bool updatingMode,  bool updatingReferrals,  bool updatingSellPrice,  bool acceptingImmediateSell)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.client,_that.loading,_that.alertFailure,_that.alertSuccess,_that.updatingMode,_that.updatingReferrals,_that.updatingSellPrice,_that.acceptingImmediateSell);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Client? client,  bool loading,  String? alertFailure,  String? alertSuccess,  bool updatingMode,  bool updatingReferrals,  bool updatingSellPrice,  bool acceptingImmediateSell)  $default,) {final _that = this;
switch (_that) {
case _HomeState():
return $default(_that.client,_that.loading,_that.alertFailure,_that.alertSuccess,_that.updatingMode,_that.updatingReferrals,_that.updatingSellPrice,_that.acceptingImmediateSell);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Client? client,  bool loading,  String? alertFailure,  String? alertSuccess,  bool updatingMode,  bool updatingReferrals,  bool updatingSellPrice,  bool acceptingImmediateSell)?  $default,) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.client,_that.loading,_that.alertFailure,_that.alertSuccess,_that.updatingMode,_that.updatingReferrals,_that.updatingSellPrice,_that.acceptingImmediateSell);case _:
  return null;

}
}

}

/// @nodoc


class _HomeState extends HomeState {
  const _HomeState({this.client = null, this.loading = false, this.alertFailure = null, this.alertSuccess = null, this.updatingMode = false, this.updatingReferrals = false, this.updatingSellPrice = false, this.acceptingImmediateSell = false}): super._();
  

@override@JsonKey() final  Client? client;
@override@JsonKey() final  bool loading;
@override@JsonKey() final  String? alertFailure;
@override@JsonKey() final  String? alertSuccess;
@override@JsonKey() final  bool updatingMode;
@override@JsonKey() final  bool updatingReferrals;
@override@JsonKey() final  bool updatingSellPrice;
@override@JsonKey() final  bool acceptingImmediateSell;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeStateCopyWith<_HomeState> get copyWith => __$HomeStateCopyWithImpl<_HomeState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeState&&(identical(other.client, client) || other.client == client)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.updatingMode, updatingMode) || other.updatingMode == updatingMode)&&(identical(other.updatingReferrals, updatingReferrals) || other.updatingReferrals == updatingReferrals)&&(identical(other.updatingSellPrice, updatingSellPrice) || other.updatingSellPrice == updatingSellPrice)&&(identical(other.acceptingImmediateSell, acceptingImmediateSell) || other.acceptingImmediateSell == acceptingImmediateSell));
}


@override
int get hashCode => Object.hash(runtimeType,client,loading,alertFailure,alertSuccess,updatingMode,updatingReferrals,updatingSellPrice,acceptingImmediateSell);

@override
String toString() {
  return 'HomeState(client: $client, loading: $loading, alertFailure: $alertFailure, alertSuccess: $alertSuccess, updatingMode: $updatingMode, updatingReferrals: $updatingReferrals, updatingSellPrice: $updatingSellPrice, acceptingImmediateSell: $acceptingImmediateSell)';
}


}

/// @nodoc
abstract mixin class _$HomeStateCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory _$HomeStateCopyWith(_HomeState value, $Res Function(_HomeState) _then) = __$HomeStateCopyWithImpl;
@override @useResult
$Res call({
 Client? client, bool loading, String? alertFailure, String? alertSuccess, bool updatingMode, bool updatingReferrals, bool updatingSellPrice, bool acceptingImmediateSell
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
@override @pragma('vm:prefer-inline') $Res call({Object? client = freezed,Object? loading = null,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? updatingMode = null,Object? updatingReferrals = null,Object? updatingSellPrice = null,Object? acceptingImmediateSell = null,}) {
  return _then(_HomeState(
client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as Client?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,updatingMode: null == updatingMode ? _self.updatingMode : updatingMode // ignore: cast_nullable_to_non_nullable
as bool,updatingReferrals: null == updatingReferrals ? _self.updatingReferrals : updatingReferrals // ignore: cast_nullable_to_non_nullable
as bool,updatingSellPrice: null == updatingSellPrice ? _self.updatingSellPrice : updatingSellPrice // ignore: cast_nullable_to_non_nullable
as bool,acceptingImmediateSell: null == acceptingImmediateSell ? _self.acceptingImmediateSell : acceptingImmediateSell // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
