// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agenda_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgendaState {

 RequestStatus get status; List<MtEvent> get events;/// Null shows every category.
 EventCategory? get filter; DateTime? get lastUpdated; Failure? get failure;/// Event whose RSVP is being saved.
 String? get busyId;
/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaStateCopyWith<AgendaState> get copyWith => _$AgendaStateCopyWithImpl<AgendaState>(this as AgendaState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AgendaState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.events, _this.events)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.lastUpdated, _this.lastUpdated) || other.lastUpdated == _this.lastUpdated)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.busyId, _this.busyId) || other.busyId == _this.busyId));
}


@override
int get hashCode {
  final _this = this as AgendaState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.events),_this.filter,_this.lastUpdated,_this.failure,_this.busyId);
}

@override
String toString() {
  final _this = this as AgendaState;
  return 'AgendaState(status: ${_this.status}, events: ${_this.events}, filter: ${_this.filter}, lastUpdated: ${_this.lastUpdated}, failure: ${_this.failure}, busyId: ${_this.busyId})';
}


}

/// @nodoc
abstract mixin class $AgendaStateCopyWith<$Res>  {
  factory $AgendaStateCopyWith(AgendaState value, $Res Function(AgendaState) _then) = _$AgendaStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, List<MtEvent> events, EventCategory? filter, DateTime? lastUpdated, Failure? failure, String? busyId
});




}
/// @nodoc
class _$AgendaStateCopyWithImpl<$Res>
    implements $AgendaStateCopyWith<$Res> {
  _$AgendaStateCopyWithImpl(this._self, this._then);

  final AgendaState _self;
  final $Res Function(AgendaState) _then;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? events = null,Object? filter = freezed,Object? lastUpdated = freezed,Object? failure = freezed,Object? busyId = freezed,}) {
  return _then(AgendaState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<MtEvent>,filter: freezed == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as EventCategory?,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,busyId: freezed == busyId ? _self.busyId : busyId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgendaState].
extension AgendaStatePatterns on AgendaState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgendaState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgendaState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgendaState value)  $default,){
final _that = this;
switch (_that) {
case _AgendaState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgendaState value)?  $default,){
final _that = this;
switch (_that) {
case _AgendaState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  List<MtEvent> events,  EventCategory? filter,  DateTime? lastUpdated,  Failure? failure,  String? busyId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgendaState() when $default != null:
return $default(_that.status,_that.events,_that.filter,_that.lastUpdated,_that.failure,_that.busyId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  List<MtEvent> events,  EventCategory? filter,  DateTime? lastUpdated,  Failure? failure,  String? busyId)  $default,) {final _that = this;
switch (_that) {
case _AgendaState():
return $default(_that.status,_that.events,_that.filter,_that.lastUpdated,_that.failure,_that.busyId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  List<MtEvent> events,  EventCategory? filter,  DateTime? lastUpdated,  Failure? failure,  String? busyId)?  $default,) {final _that = this;
switch (_that) {
case _AgendaState() when $default != null:
return $default(_that.status,_that.events,_that.filter,_that.lastUpdated,_that.failure,_that.busyId);case _:
  return null;

}
}

}

/// @nodoc


class _AgendaState extends AgendaState {
  const _AgendaState({this.status = RequestStatus.initial,  List<MtEvent> events = const <MtEvent>[], this.filter, this.lastUpdated, this.failure, this.busyId}): _events = events,super._();
  

@override@JsonKey() final  RequestStatus status;
 final  List<MtEvent> _events;
@override@JsonKey() List<MtEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// Null shows every category.
@override final  EventCategory? filter;
@override final  DateTime? lastUpdated;
@override final  Failure? failure;
/// Event whose RSVP is being saved.
@override final  String? busyId;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgendaStateCopyWith<_AgendaState> get copyWith => __$AgendaStateCopyWithImpl<_AgendaState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgendaState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.lastUpdated, lastUpdated) || other.lastUpdated == lastUpdated)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.busyId, busyId) || other.busyId == busyId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_events),filter,lastUpdated,failure,busyId);
}

@override
String toString() {
    return 'AgendaState(status: $status, events: $events, filter: $filter, lastUpdated: $lastUpdated, failure: $failure, busyId: $busyId)';
}


}

/// @nodoc
abstract mixin class _$AgendaStateCopyWith<$Res> implements $AgendaStateCopyWith<$Res> {
  factory _$AgendaStateCopyWith(_AgendaState value, $Res Function(_AgendaState) _then) = __$AgendaStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, List<MtEvent> events, EventCategory? filter, DateTime? lastUpdated, Failure? failure, String? busyId
});




}
/// @nodoc
class __$AgendaStateCopyWithImpl<$Res>
    implements _$AgendaStateCopyWith<$Res> {
  __$AgendaStateCopyWithImpl(this._self, this._then);

  final _AgendaState _self;
  final $Res Function(_AgendaState) _then;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? events = null,Object? filter = freezed,Object? lastUpdated = freezed,Object? failure = freezed,Object? busyId = freezed,}) {
  return _then(_AgendaState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<MtEvent>,filter: freezed == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as EventCategory?,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,busyId: freezed == busyId ? _self.busyId : busyId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
