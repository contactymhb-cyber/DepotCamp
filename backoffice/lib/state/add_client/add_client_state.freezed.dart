// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_client_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddClientState {

 String? get password; VehicleStatus get vehicleStatus; bool get isModeHivernage; bool get isModeChargeComplete; bool get isModeTestEtancheite; bool get isLoading; bool get isSubmitted; String? get alertFailure; String? get alertSuccess; Location? get vehicleLocation;
/// Create a copy of AddClientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddClientStateCopyWith<AddClientState> get copyWith => _$AddClientStateCopyWithImpl<AddClientState>(this as AddClientState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddClientState&&(identical(other.password, password) || other.password == password)&&(identical(other.vehicleStatus, vehicleStatus) || other.vehicleStatus == vehicleStatus)&&(identical(other.isModeHivernage, isModeHivernage) || other.isModeHivernage == isModeHivernage)&&(identical(other.isModeChargeComplete, isModeChargeComplete) || other.isModeChargeComplete == isModeChargeComplete)&&(identical(other.isModeTestEtancheite, isModeTestEtancheite) || other.isModeTestEtancheite == isModeTestEtancheite)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSubmitted, isSubmitted) || other.isSubmitted == isSubmitted)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.vehicleLocation, vehicleLocation) || other.vehicleLocation == vehicleLocation));
}


@override
int get hashCode => Object.hash(runtimeType,password,vehicleStatus,isModeHivernage,isModeChargeComplete,isModeTestEtancheite,isLoading,isSubmitted,alertFailure,alertSuccess,vehicleLocation);

@override
String toString() {
  return 'AddClientState(password: $password, vehicleStatus: $vehicleStatus, isModeHivernage: $isModeHivernage, isModeChargeComplete: $isModeChargeComplete, isModeTestEtancheite: $isModeTestEtancheite, isLoading: $isLoading, isSubmitted: $isSubmitted, alertFailure: $alertFailure, alertSuccess: $alertSuccess, vehicleLocation: $vehicleLocation)';
}


}

/// @nodoc
abstract mixin class $AddClientStateCopyWith<$Res>  {
  factory $AddClientStateCopyWith(AddClientState value, $Res Function(AddClientState) _then) = _$AddClientStateCopyWithImpl;
@useResult
$Res call({
 String? password, VehicleStatus vehicleStatus, bool isModeHivernage, bool isModeChargeComplete, bool isModeTestEtancheite, bool isLoading, bool isSubmitted, String? alertFailure, String? alertSuccess, Location? vehicleLocation
});




}
/// @nodoc
class _$AddClientStateCopyWithImpl<$Res>
    implements $AddClientStateCopyWith<$Res> {
  _$AddClientStateCopyWithImpl(this._self, this._then);

  final AddClientState _self;
  final $Res Function(AddClientState) _then;

/// Create a copy of AddClientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? password = freezed,Object? vehicleStatus = null,Object? isModeHivernage = null,Object? isModeChargeComplete = null,Object? isModeTestEtancheite = null,Object? isLoading = null,Object? isSubmitted = null,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? vehicleLocation = freezed,}) {
  return _then(_self.copyWith(
password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,vehicleStatus: null == vehicleStatus ? _self.vehicleStatus : vehicleStatus // ignore: cast_nullable_to_non_nullable
as VehicleStatus,isModeHivernage: null == isModeHivernage ? _self.isModeHivernage : isModeHivernage // ignore: cast_nullable_to_non_nullable
as bool,isModeChargeComplete: null == isModeChargeComplete ? _self.isModeChargeComplete : isModeChargeComplete // ignore: cast_nullable_to_non_nullable
as bool,isModeTestEtancheite: null == isModeTestEtancheite ? _self.isModeTestEtancheite : isModeTestEtancheite // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSubmitted: null == isSubmitted ? _self.isSubmitted : isSubmitted // ignore: cast_nullable_to_non_nullable
as bool,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,vehicleLocation: freezed == vehicleLocation ? _self.vehicleLocation : vehicleLocation // ignore: cast_nullable_to_non_nullable
as Location?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddClientState].
extension AddClientStatePatterns on AddClientState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddClientState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddClientState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddClientState value)  $default,){
final _that = this;
switch (_that) {
case _AddClientState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddClientState value)?  $default,){
final _that = this;
switch (_that) {
case _AddClientState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? password,  VehicleStatus vehicleStatus,  bool isModeHivernage,  bool isModeChargeComplete,  bool isModeTestEtancheite,  bool isLoading,  bool isSubmitted,  String? alertFailure,  String? alertSuccess,  Location? vehicleLocation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddClientState() when $default != null:
return $default(_that.password,_that.vehicleStatus,_that.isModeHivernage,_that.isModeChargeComplete,_that.isModeTestEtancheite,_that.isLoading,_that.isSubmitted,_that.alertFailure,_that.alertSuccess,_that.vehicleLocation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? password,  VehicleStatus vehicleStatus,  bool isModeHivernage,  bool isModeChargeComplete,  bool isModeTestEtancheite,  bool isLoading,  bool isSubmitted,  String? alertFailure,  String? alertSuccess,  Location? vehicleLocation)  $default,) {final _that = this;
switch (_that) {
case _AddClientState():
return $default(_that.password,_that.vehicleStatus,_that.isModeHivernage,_that.isModeChargeComplete,_that.isModeTestEtancheite,_that.isLoading,_that.isSubmitted,_that.alertFailure,_that.alertSuccess,_that.vehicleLocation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? password,  VehicleStatus vehicleStatus,  bool isModeHivernage,  bool isModeChargeComplete,  bool isModeTestEtancheite,  bool isLoading,  bool isSubmitted,  String? alertFailure,  String? alertSuccess,  Location? vehicleLocation)?  $default,) {final _that = this;
switch (_that) {
case _AddClientState() when $default != null:
return $default(_that.password,_that.vehicleStatus,_that.isModeHivernage,_that.isModeChargeComplete,_that.isModeTestEtancheite,_that.isLoading,_that.isSubmitted,_that.alertFailure,_that.alertSuccess,_that.vehicleLocation);case _:
  return null;

}
}

}

/// @nodoc


class _AddClientState extends AddClientState {
  const _AddClientState({this.password = null, this.vehicleStatus = VehicleStatus.enVente, this.isModeHivernage = false, this.isModeChargeComplete = false, this.isModeTestEtancheite = false, this.isLoading = false, this.isSubmitted = false, this.alertFailure = null, this.alertSuccess = null, this.vehicleLocation = null}): super._();
  

@override@JsonKey() final  String? password;
@override@JsonKey() final  VehicleStatus vehicleStatus;
@override@JsonKey() final  bool isModeHivernage;
@override@JsonKey() final  bool isModeChargeComplete;
@override@JsonKey() final  bool isModeTestEtancheite;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSubmitted;
@override@JsonKey() final  String? alertFailure;
@override@JsonKey() final  String? alertSuccess;
@override@JsonKey() final  Location? vehicleLocation;

/// Create a copy of AddClientState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddClientStateCopyWith<_AddClientState> get copyWith => __$AddClientStateCopyWithImpl<_AddClientState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddClientState&&(identical(other.password, password) || other.password == password)&&(identical(other.vehicleStatus, vehicleStatus) || other.vehicleStatus == vehicleStatus)&&(identical(other.isModeHivernage, isModeHivernage) || other.isModeHivernage == isModeHivernage)&&(identical(other.isModeChargeComplete, isModeChargeComplete) || other.isModeChargeComplete == isModeChargeComplete)&&(identical(other.isModeTestEtancheite, isModeTestEtancheite) || other.isModeTestEtancheite == isModeTestEtancheite)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSubmitted, isSubmitted) || other.isSubmitted == isSubmitted)&&(identical(other.alertFailure, alertFailure) || other.alertFailure == alertFailure)&&(identical(other.alertSuccess, alertSuccess) || other.alertSuccess == alertSuccess)&&(identical(other.vehicleLocation, vehicleLocation) || other.vehicleLocation == vehicleLocation));
}


@override
int get hashCode => Object.hash(runtimeType,password,vehicleStatus,isModeHivernage,isModeChargeComplete,isModeTestEtancheite,isLoading,isSubmitted,alertFailure,alertSuccess,vehicleLocation);

@override
String toString() {
  return 'AddClientState(password: $password, vehicleStatus: $vehicleStatus, isModeHivernage: $isModeHivernage, isModeChargeComplete: $isModeChargeComplete, isModeTestEtancheite: $isModeTestEtancheite, isLoading: $isLoading, isSubmitted: $isSubmitted, alertFailure: $alertFailure, alertSuccess: $alertSuccess, vehicleLocation: $vehicleLocation)';
}


}

/// @nodoc
abstract mixin class _$AddClientStateCopyWith<$Res> implements $AddClientStateCopyWith<$Res> {
  factory _$AddClientStateCopyWith(_AddClientState value, $Res Function(_AddClientState) _then) = __$AddClientStateCopyWithImpl;
@override @useResult
$Res call({
 String? password, VehicleStatus vehicleStatus, bool isModeHivernage, bool isModeChargeComplete, bool isModeTestEtancheite, bool isLoading, bool isSubmitted, String? alertFailure, String? alertSuccess, Location? vehicleLocation
});




}
/// @nodoc
class __$AddClientStateCopyWithImpl<$Res>
    implements _$AddClientStateCopyWith<$Res> {
  __$AddClientStateCopyWithImpl(this._self, this._then);

  final _AddClientState _self;
  final $Res Function(_AddClientState) _then;

/// Create a copy of AddClientState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? password = freezed,Object? vehicleStatus = null,Object? isModeHivernage = null,Object? isModeChargeComplete = null,Object? isModeTestEtancheite = null,Object? isLoading = null,Object? isSubmitted = null,Object? alertFailure = freezed,Object? alertSuccess = freezed,Object? vehicleLocation = freezed,}) {
  return _then(_AddClientState(
password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,vehicleStatus: null == vehicleStatus ? _self.vehicleStatus : vehicleStatus // ignore: cast_nullable_to_non_nullable
as VehicleStatus,isModeHivernage: null == isModeHivernage ? _self.isModeHivernage : isModeHivernage // ignore: cast_nullable_to_non_nullable
as bool,isModeChargeComplete: null == isModeChargeComplete ? _self.isModeChargeComplete : isModeChargeComplete // ignore: cast_nullable_to_non_nullable
as bool,isModeTestEtancheite: null == isModeTestEtancheite ? _self.isModeTestEtancheite : isModeTestEtancheite // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSubmitted: null == isSubmitted ? _self.isSubmitted : isSubmitted // ignore: cast_nullable_to_non_nullable
as bool,alertFailure: freezed == alertFailure ? _self.alertFailure : alertFailure // ignore: cast_nullable_to_non_nullable
as String?,alertSuccess: freezed == alertSuccess ? _self.alertSuccess : alertSuccess // ignore: cast_nullable_to_non_nullable
as String?,vehicleLocation: freezed == vehicleLocation ? _self.vehicleLocation : vehicleLocation // ignore: cast_nullable_to_non_nullable
as Location?,
  ));
}


}

// dart format on
