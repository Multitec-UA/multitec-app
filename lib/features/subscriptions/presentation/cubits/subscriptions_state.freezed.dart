// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscriptions_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionsState {

 RequestStatus get status; MemberProfile? get profile; MembershipSubscription? get membership; ClaudeSeat? get seat;/// When the three parts were last all loaded successfully.
 DateTime? get lastUpdated; Failure? get failure;/// The Claude seat (live Stripe) failed on the last load while the rest
/// loaded. The fee still shows; only the Claude card says it failed.
 Failure? get seatFailure;
/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionsStateCopyWith<SubscriptionsState> get copyWith => _$SubscriptionsStateCopyWithImpl<SubscriptionsState>(this as SubscriptionsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionsState&&(identical(other.status, status) || other.status == status)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.membership, membership) || other.membership == membership)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.lastUpdated, lastUpdated) || other.lastUpdated == lastUpdated)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.seatFailure, seatFailure) || other.seatFailure == seatFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,profile,membership,seat,lastUpdated,failure,seatFailure);

@override
String toString() {
  return 'SubscriptionsState(status: $status, profile: $profile, membership: $membership, seat: $seat, lastUpdated: $lastUpdated, failure: $failure, seatFailure: $seatFailure)';
}


}

/// @nodoc
abstract mixin class $SubscriptionsStateCopyWith<$Res>  {
  factory $SubscriptionsStateCopyWith(SubscriptionsState value, $Res Function(SubscriptionsState) _then) = _$SubscriptionsStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, MemberProfile? profile, MembershipSubscription? membership, ClaudeSeat? seat, DateTime? lastUpdated, Failure? failure, Failure? seatFailure
});


$MemberProfileCopyWith<$Res>? get profile;$MembershipSubscriptionCopyWith<$Res>? get membership;$ClaudeSeatCopyWith<$Res>? get seat;

}
/// @nodoc
class _$SubscriptionsStateCopyWithImpl<$Res>
    implements $SubscriptionsStateCopyWith<$Res> {
  _$SubscriptionsStateCopyWithImpl(this._self, this._then);

  final SubscriptionsState _self;
  final $Res Function(SubscriptionsState) _then;

/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? profile = freezed,Object? membership = freezed,Object? seat = freezed,Object? lastUpdated = freezed,Object? failure = freezed,Object? seatFailure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as MemberProfile?,membership: freezed == membership ? _self.membership : membership // ignore: cast_nullable_to_non_nullable
as MembershipSubscription?,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as ClaudeSeat?,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,seatFailure: freezed == seatFailure ? _self.seatFailure : seatFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $MemberProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembershipSubscriptionCopyWith<$Res>? get membership {
    if (_self.membership == null) {
    return null;
  }

  return $MembershipSubscriptionCopyWith<$Res>(_self.membership!, (value) {
    return _then(_self.copyWith(membership: value));
  });
}/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeSeatCopyWith<$Res>? get seat {
    if (_self.seat == null) {
    return null;
  }

  return $ClaudeSeatCopyWith<$Res>(_self.seat!, (value) {
    return _then(_self.copyWith(seat: value));
  });
}
}


/// Adds pattern-matching-related methods to [SubscriptionsState].
extension SubscriptionsStatePatterns on SubscriptionsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionsState value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionsState value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  MemberProfile? profile,  MembershipSubscription? membership,  ClaudeSeat? seat,  DateTime? lastUpdated,  Failure? failure,  Failure? seatFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
return $default(_that.status,_that.profile,_that.membership,_that.seat,_that.lastUpdated,_that.failure,_that.seatFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  MemberProfile? profile,  MembershipSubscription? membership,  ClaudeSeat? seat,  DateTime? lastUpdated,  Failure? failure,  Failure? seatFailure)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionsState():
return $default(_that.status,_that.profile,_that.membership,_that.seat,_that.lastUpdated,_that.failure,_that.seatFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  MemberProfile? profile,  MembershipSubscription? membership,  ClaudeSeat? seat,  DateTime? lastUpdated,  Failure? failure,  Failure? seatFailure)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
return $default(_that.status,_that.profile,_that.membership,_that.seat,_that.lastUpdated,_that.failure,_that.seatFailure);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionsState extends SubscriptionsState {
  const _SubscriptionsState({this.status = RequestStatus.initial, this.profile, this.membership, this.seat, this.lastUpdated, this.failure, this.seatFailure}): super._();
  

@override@JsonKey() final  RequestStatus status;
@override final  MemberProfile? profile;
@override final  MembershipSubscription? membership;
@override final  ClaudeSeat? seat;
/// When the three parts were last all loaded successfully.
@override final  DateTime? lastUpdated;
@override final  Failure? failure;
/// The Claude seat (live Stripe) failed on the last load while the rest
/// loaded. The fee still shows; only the Claude card says it failed.
@override final  Failure? seatFailure;

/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionsStateCopyWith<_SubscriptionsState> get copyWith => __$SubscriptionsStateCopyWithImpl<_SubscriptionsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionsState&&(identical(other.status, status) || other.status == status)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.membership, membership) || other.membership == membership)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.lastUpdated, lastUpdated) || other.lastUpdated == lastUpdated)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.seatFailure, seatFailure) || other.seatFailure == seatFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,profile,membership,seat,lastUpdated,failure,seatFailure);

@override
String toString() {
  return 'SubscriptionsState(status: $status, profile: $profile, membership: $membership, seat: $seat, lastUpdated: $lastUpdated, failure: $failure, seatFailure: $seatFailure)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionsStateCopyWith<$Res> implements $SubscriptionsStateCopyWith<$Res> {
  factory _$SubscriptionsStateCopyWith(_SubscriptionsState value, $Res Function(_SubscriptionsState) _then) = __$SubscriptionsStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, MemberProfile? profile, MembershipSubscription? membership, ClaudeSeat? seat, DateTime? lastUpdated, Failure? failure, Failure? seatFailure
});


@override $MemberProfileCopyWith<$Res>? get profile;@override $MembershipSubscriptionCopyWith<$Res>? get membership;@override $ClaudeSeatCopyWith<$Res>? get seat;

}
/// @nodoc
class __$SubscriptionsStateCopyWithImpl<$Res>
    implements _$SubscriptionsStateCopyWith<$Res> {
  __$SubscriptionsStateCopyWithImpl(this._self, this._then);

  final _SubscriptionsState _self;
  final $Res Function(_SubscriptionsState) _then;

/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? profile = freezed,Object? membership = freezed,Object? seat = freezed,Object? lastUpdated = freezed,Object? failure = freezed,Object? seatFailure = freezed,}) {
  return _then(_SubscriptionsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as MemberProfile?,membership: freezed == membership ? _self.membership : membership // ignore: cast_nullable_to_non_nullable
as MembershipSubscription?,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as ClaudeSeat?,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,seatFailure: freezed == seatFailure ? _self.seatFailure : seatFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $MemberProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembershipSubscriptionCopyWith<$Res>? get membership {
    if (_self.membership == null) {
    return null;
  }

  return $MembershipSubscriptionCopyWith<$Res>(_self.membership!, (value) {
    return _then(_self.copyWith(membership: value));
  });
}/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeSeatCopyWith<$Res>? get seat {
    if (_self.seat == null) {
    return null;
  }

  return $ClaudeSeatCopyWith<$Res>(_self.seat!, (value) {
    return _then(_self.copyWith(seat: value));
  });
}
}

// dart format on
