// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'junta_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JuntaState {

 RequestStatus get status; JuntaSummary? get summary; List<PendingApproval> get approvals; List<ServiceHealth> get health;/// The board's own links.
 List<QuickLink> get links; DateTime? get lastUpdated; Failure? get failure;
/// Create a copy of JuntaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JuntaStateCopyWith<JuntaState> get copyWith => _$JuntaStateCopyWithImpl<JuntaState>(this as JuntaState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JuntaState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JuntaState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.approvals, _this.approvals)&&const DeepCollectionEquality().equals(other.health, _this.health)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.lastUpdated, _this.lastUpdated) || other.lastUpdated == _this.lastUpdated)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as JuntaState;
  return Object.hash(runtimeType,_this.status,_this.summary,const DeepCollectionEquality().hash(_this.approvals),const DeepCollectionEquality().hash(_this.health),const DeepCollectionEquality().hash(_this.links),_this.lastUpdated,_this.failure);
}

@override
String toString() {
  final _this = this as JuntaState;
  return 'JuntaState(status: ${_this.status}, summary: ${_this.summary}, approvals: ${_this.approvals}, health: ${_this.health}, links: ${_this.links}, lastUpdated: ${_this.lastUpdated}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $JuntaStateCopyWith<$Res>  {
  factory $JuntaStateCopyWith(JuntaState value, $Res Function(JuntaState) _then) = _$JuntaStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, JuntaSummary? summary, List<PendingApproval> approvals, List<ServiceHealth> health, List<QuickLink> links, DateTime? lastUpdated, Failure? failure
});


$JuntaSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class _$JuntaStateCopyWithImpl<$Res>
    implements $JuntaStateCopyWith<$Res> {
  _$JuntaStateCopyWithImpl(this._self, this._then);

  final JuntaState _self;
  final $Res Function(JuntaState) _then;

/// Create a copy of JuntaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? summary = freezed,Object? approvals = null,Object? health = null,Object? links = null,Object? lastUpdated = freezed,Object? failure = freezed,}) {
  return _then(JuntaState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as JuntaSummary?,approvals: null == approvals ? _self.approvals : approvals // ignore: cast_nullable_to_non_nullable
as List<PendingApproval>,health: null == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as List<ServiceHealth>,links: null == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as List<QuickLink>,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of JuntaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JuntaSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $JuntaSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [JuntaState].
extension JuntaStatePatterns on JuntaState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JuntaState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JuntaState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JuntaState value)  $default,){
final _that = this;
switch (_that) {
case _JuntaState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JuntaState value)?  $default,){
final _that = this;
switch (_that) {
case _JuntaState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  JuntaSummary? summary,  List<PendingApproval> approvals,  List<ServiceHealth> health,  List<QuickLink> links,  DateTime? lastUpdated,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JuntaState() when $default != null:
return $default(_that.status,_that.summary,_that.approvals,_that.health,_that.links,_that.lastUpdated,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  JuntaSummary? summary,  List<PendingApproval> approvals,  List<ServiceHealth> health,  List<QuickLink> links,  DateTime? lastUpdated,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _JuntaState():
return $default(_that.status,_that.summary,_that.approvals,_that.health,_that.links,_that.lastUpdated,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  JuntaSummary? summary,  List<PendingApproval> approvals,  List<ServiceHealth> health,  List<QuickLink> links,  DateTime? lastUpdated,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _JuntaState() when $default != null:
return $default(_that.status,_that.summary,_that.approvals,_that.health,_that.links,_that.lastUpdated,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _JuntaState extends JuntaState {
  const _JuntaState({this.status = RequestStatus.initial, this.summary,  List<PendingApproval> approvals = const <PendingApproval>[],  List<ServiceHealth> health = const <ServiceHealth>[],  List<QuickLink> links = const <QuickLink>[], this.lastUpdated, this.failure}): _approvals = approvals,_health = health,_links = links,super._();
  

@override@JsonKey() final  RequestStatus status;
@override final  JuntaSummary? summary;
 final  List<PendingApproval> _approvals;
@override@JsonKey() List<PendingApproval> get approvals {
  if (_approvals is EqualUnmodifiableListView) return _approvals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_approvals);
}

 final  List<ServiceHealth> _health;
@override@JsonKey() List<ServiceHealth> get health {
  if (_health is EqualUnmodifiableListView) return _health;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_health);
}

/// The board's own links.
 final  List<QuickLink> _links;
/// The board's own links.
@override@JsonKey() List<QuickLink> get links {
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_links);
}

@override final  DateTime? lastUpdated;
@override final  Failure? failure;

/// Create a copy of JuntaState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JuntaStateCopyWith<_JuntaState> get copyWith => __$JuntaStateCopyWithImpl<_JuntaState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JuntaState&&(identical(other.status, status) || other.status == status)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.approvals, _approvals)&&const DeepCollectionEquality().equals(other.health, _health)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.lastUpdated, lastUpdated) || other.lastUpdated == lastUpdated)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,summary,const DeepCollectionEquality().hash(_approvals),const DeepCollectionEquality().hash(_health),const DeepCollectionEquality().hash(_links),lastUpdated,failure);
}

@override
String toString() {
    return 'JuntaState(status: $status, summary: $summary, approvals: $approvals, health: $health, links: $links, lastUpdated: $lastUpdated, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$JuntaStateCopyWith<$Res> implements $JuntaStateCopyWith<$Res> {
  factory _$JuntaStateCopyWith(_JuntaState value, $Res Function(_JuntaState) _then) = __$JuntaStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, JuntaSummary? summary, List<PendingApproval> approvals, List<ServiceHealth> health, List<QuickLink> links, DateTime? lastUpdated, Failure? failure
});


@override $JuntaSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class __$JuntaStateCopyWithImpl<$Res>
    implements _$JuntaStateCopyWith<$Res> {
  __$JuntaStateCopyWithImpl(this._self, this._then);

  final _JuntaState _self;
  final $Res Function(_JuntaState) _then;

/// Create a copy of JuntaState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? summary = freezed,Object? approvals = null,Object? health = null,Object? links = null,Object? lastUpdated = freezed,Object? failure = freezed,}) {
  return _then(_JuntaState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as JuntaSummary?,approvals: null == approvals ? _self._approvals : approvals // ignore: cast_nullable_to_non_nullable
as List<PendingApproval>,health: null == health ? _self._health : health // ignore: cast_nullable_to_non_nullable
as List<ServiceHealth>,links: null == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<QuickLink>,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of JuntaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JuntaSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $JuntaSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
