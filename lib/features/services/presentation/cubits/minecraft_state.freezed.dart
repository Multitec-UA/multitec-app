// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'minecraft_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MinecraftState {

 RequestStatus get status; ServiceStatus? get server;/// An allow or a remove is being saved.
 bool get busy; DateTime? get lastUpdated; Failure? get failure;
/// Create a copy of MinecraftState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MinecraftStateCopyWith<MinecraftState> get copyWith => _$MinecraftStateCopyWithImpl<MinecraftState>(this as MinecraftState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MinecraftState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MinecraftState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.server, _this.server) || other.server == _this.server)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.lastUpdated, _this.lastUpdated) || other.lastUpdated == _this.lastUpdated)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as MinecraftState;
  return Object.hash(runtimeType,_this.status,_this.server,_this.busy,_this.lastUpdated,_this.failure);
}

@override
String toString() {
  final _this = this as MinecraftState;
  return 'MinecraftState(status: ${_this.status}, server: ${_this.server}, busy: ${_this.busy}, lastUpdated: ${_this.lastUpdated}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $MinecraftStateCopyWith<$Res>  {
  factory $MinecraftStateCopyWith(MinecraftState value, $Res Function(MinecraftState) _then) = _$MinecraftStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, ServiceStatus? server, bool busy, DateTime? lastUpdated, Failure? failure
});


$ServiceStatusCopyWith<$Res>? get server;

}
/// @nodoc
class _$MinecraftStateCopyWithImpl<$Res>
    implements $MinecraftStateCopyWith<$Res> {
  _$MinecraftStateCopyWithImpl(this._self, this._then);

  final MinecraftState _self;
  final $Res Function(MinecraftState) _then;

/// Create a copy of MinecraftState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? server = freezed,Object? busy = null,Object? lastUpdated = freezed,Object? failure = freezed,}) {
  return _then(MinecraftState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,server: freezed == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as ServiceStatus?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of MinecraftState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceStatusCopyWith<$Res>? get server {
    if (_self.server == null) {
    return null;
  }

  return $ServiceStatusCopyWith<$Res>(_self.server!, (value) {
    return _then(_self.copyWith(server: value));
  });
}
}


/// Adds pattern-matching-related methods to [MinecraftState].
extension MinecraftStatePatterns on MinecraftState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MinecraftState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MinecraftState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MinecraftState value)  $default,){
final _that = this;
switch (_that) {
case _MinecraftState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MinecraftState value)?  $default,){
final _that = this;
switch (_that) {
case _MinecraftState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  ServiceStatus? server,  bool busy,  DateTime? lastUpdated,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MinecraftState() when $default != null:
return $default(_that.status,_that.server,_that.busy,_that.lastUpdated,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  ServiceStatus? server,  bool busy,  DateTime? lastUpdated,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _MinecraftState():
return $default(_that.status,_that.server,_that.busy,_that.lastUpdated,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  ServiceStatus? server,  bool busy,  DateTime? lastUpdated,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _MinecraftState() when $default != null:
return $default(_that.status,_that.server,_that.busy,_that.lastUpdated,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _MinecraftState extends MinecraftState {
  const _MinecraftState({this.status = RequestStatus.initial, this.server, this.busy = false, this.lastUpdated, this.failure}): super._();
  

@override@JsonKey() final  RequestStatus status;
@override final  ServiceStatus? server;
/// An allow or a remove is being saved.
@override@JsonKey() final  bool busy;
@override final  DateTime? lastUpdated;
@override final  Failure? failure;

/// Create a copy of MinecraftState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MinecraftStateCopyWith<_MinecraftState> get copyWith => __$MinecraftStateCopyWithImpl<_MinecraftState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MinecraftState&&(identical(other.status, status) || other.status == status)&&(identical(other.server, server) || other.server == server)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.lastUpdated, lastUpdated) || other.lastUpdated == lastUpdated)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,server,busy,lastUpdated,failure);
}

@override
String toString() {
    return 'MinecraftState(status: $status, server: $server, busy: $busy, lastUpdated: $lastUpdated, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$MinecraftStateCopyWith<$Res> implements $MinecraftStateCopyWith<$Res> {
  factory _$MinecraftStateCopyWith(_MinecraftState value, $Res Function(_MinecraftState) _then) = __$MinecraftStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, ServiceStatus? server, bool busy, DateTime? lastUpdated, Failure? failure
});


@override $ServiceStatusCopyWith<$Res>? get server;

}
/// @nodoc
class __$MinecraftStateCopyWithImpl<$Res>
    implements _$MinecraftStateCopyWith<$Res> {
  __$MinecraftStateCopyWithImpl(this._self, this._then);

  final _MinecraftState _self;
  final $Res Function(_MinecraftState) _then;

/// Create a copy of MinecraftState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? server = freezed,Object? busy = null,Object? lastUpdated = freezed,Object? failure = freezed,}) {
  return _then(_MinecraftState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,server: freezed == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as ServiceStatus?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of MinecraftState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceStatusCopyWith<$Res>? get server {
    if (_self.server == null) {
    return null;
  }

  return $ServiceStatusCopyWith<$Res>(_self.server!, (value) {
    return _then(_self.copyWith(server: value));
  });
}
}

// dart format on
