// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_prefs_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationPrefsState {

/// Status of reading the saved switches.
 RequestStatus get status; NotificationPrefs get prefs; Failure? get failure;/// Why the last change could not be saved; the switch went back.
 Failure? get saveFailure;
/// Create a copy of NotificationPrefsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPrefsStateCopyWith<NotificationPrefsState> get copyWith => _$NotificationPrefsStateCopyWithImpl<NotificationPrefsState>(this as NotificationPrefsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationPrefsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPrefsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.prefs, _this.prefs) || other.prefs == _this.prefs)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.saveFailure, _this.saveFailure) || other.saveFailure == _this.saveFailure));
}


@override
int get hashCode {
  final _this = this as NotificationPrefsState;
  return Object.hash(runtimeType,_this.status,_this.prefs,_this.failure,_this.saveFailure);
}

@override
String toString() {
  final _this = this as NotificationPrefsState;
  return 'NotificationPrefsState(status: ${_this.status}, prefs: ${_this.prefs}, failure: ${_this.failure}, saveFailure: ${_this.saveFailure})';
}


}

/// @nodoc
abstract mixin class $NotificationPrefsStateCopyWith<$Res>  {
  factory $NotificationPrefsStateCopyWith(NotificationPrefsState value, $Res Function(NotificationPrefsState) _then) = _$NotificationPrefsStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, NotificationPrefs prefs, Failure? failure, Failure? saveFailure
});


$NotificationPrefsCopyWith<$Res> get prefs;

}
/// @nodoc
class _$NotificationPrefsStateCopyWithImpl<$Res>
    implements $NotificationPrefsStateCopyWith<$Res> {
  _$NotificationPrefsStateCopyWithImpl(this._self, this._then);

  final NotificationPrefsState _self;
  final $Res Function(NotificationPrefsState) _then;

/// Create a copy of NotificationPrefsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? prefs = null,Object? failure = freezed,Object? saveFailure = freezed,}) {
  return _then(NotificationPrefsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,prefs: null == prefs ? _self.prefs : prefs // ignore: cast_nullable_to_non_nullable
as NotificationPrefs,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of NotificationPrefsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationPrefsCopyWith<$Res> get prefs {
  
  return $NotificationPrefsCopyWith<$Res>(_self.prefs, (value) {
    return _then(_self.copyWith(prefs: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationPrefsState].
extension NotificationPrefsStatePatterns on NotificationPrefsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPrefsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPrefsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPrefsState value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPrefsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPrefsState value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPrefsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  NotificationPrefs prefs,  Failure? failure,  Failure? saveFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPrefsState() when $default != null:
return $default(_that.status,_that.prefs,_that.failure,_that.saveFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  NotificationPrefs prefs,  Failure? failure,  Failure? saveFailure)  $default,) {final _that = this;
switch (_that) {
case _NotificationPrefsState():
return $default(_that.status,_that.prefs,_that.failure,_that.saveFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  NotificationPrefs prefs,  Failure? failure,  Failure? saveFailure)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPrefsState() when $default != null:
return $default(_that.status,_that.prefs,_that.failure,_that.saveFailure);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationPrefsState extends NotificationPrefsState {
  const _NotificationPrefsState({this.status = RequestStatus.initial, this.prefs = const NotificationPrefs(), this.failure, this.saveFailure}): super._();
  

/// Status of reading the saved switches.
@override@JsonKey() final  RequestStatus status;
@override@JsonKey() final  NotificationPrefs prefs;
@override final  Failure? failure;
/// Why the last change could not be saved; the switch went back.
@override final  Failure? saveFailure;

/// Create a copy of NotificationPrefsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPrefsStateCopyWith<_NotificationPrefsState> get copyWith => __$NotificationPrefsStateCopyWithImpl<_NotificationPrefsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPrefsState&&(identical(other.status, status) || other.status == status)&&(identical(other.prefs, prefs) || other.prefs == prefs)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.saveFailure, saveFailure) || other.saveFailure == saveFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,prefs,failure,saveFailure);
}

@override
String toString() {
    return 'NotificationPrefsState(status: $status, prefs: $prefs, failure: $failure, saveFailure: $saveFailure)';
}


}

/// @nodoc
abstract mixin class _$NotificationPrefsStateCopyWith<$Res> implements $NotificationPrefsStateCopyWith<$Res> {
  factory _$NotificationPrefsStateCopyWith(_NotificationPrefsState value, $Res Function(_NotificationPrefsState) _then) = __$NotificationPrefsStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, NotificationPrefs prefs, Failure? failure, Failure? saveFailure
});


@override $NotificationPrefsCopyWith<$Res> get prefs;

}
/// @nodoc
class __$NotificationPrefsStateCopyWithImpl<$Res>
    implements _$NotificationPrefsStateCopyWith<$Res> {
  __$NotificationPrefsStateCopyWithImpl(this._self, this._then);

  final _NotificationPrefsState _self;
  final $Res Function(_NotificationPrefsState) _then;

/// Create a copy of NotificationPrefsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? prefs = null,Object? failure = freezed,Object? saveFailure = freezed,}) {
  return _then(_NotificationPrefsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,prefs: null == prefs ? _self.prefs : prefs // ignore: cast_nullable_to_non_nullable
as NotificationPrefs,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of NotificationPrefsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationPrefsCopyWith<$Res> get prefs {
  
  return $NotificationPrefsCopyWith<$Res>(_self.prefs, (value) {
    return _then(_self.copyWith(prefs: value));
  });
}
}

// dart format on
