// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'claude_seat_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClaudeSeatViewState {

 RequestStatus get status; SeatAction get action; ClaudeTier get selectedTier; ClaudeSeat? get seat;/// Payment or portal page to open after an action.
 Uri? get redirectUrl;/// What the member is finishing in the Stripe page at [redirectUrl].
 SeatInStripe get inStripe; Failure? get failure;
/// Create a copy of ClaudeSeatViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeSeatViewStateCopyWith<ClaudeSeatViewState> get copyWith => _$ClaudeSeatViewStateCopyWithImpl<ClaudeSeatViewState>(this as ClaudeSeatViewState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeSeatViewState&&(identical(other.status, status) || other.status == status)&&(identical(other.action, action) || other.action == action)&&(identical(other.selectedTier, selectedTier) || other.selectedTier == selectedTier)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.redirectUrl, redirectUrl) || other.redirectUrl == redirectUrl)&&(identical(other.inStripe, inStripe) || other.inStripe == inStripe)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,status,action,selectedTier,seat,redirectUrl,inStripe,failure);

@override
String toString() {
  return 'ClaudeSeatViewState(status: $status, action: $action, selectedTier: $selectedTier, seat: $seat, redirectUrl: $redirectUrl, inStripe: $inStripe, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ClaudeSeatViewStateCopyWith<$Res>  {
  factory $ClaudeSeatViewStateCopyWith(ClaudeSeatViewState value, $Res Function(ClaudeSeatViewState) _then) = _$ClaudeSeatViewStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, SeatAction action, ClaudeTier selectedTier, ClaudeSeat? seat, Uri? redirectUrl, SeatInStripe inStripe, Failure? failure
});


$ClaudeSeatCopyWith<$Res>? get seat;

}
/// @nodoc
class _$ClaudeSeatViewStateCopyWithImpl<$Res>
    implements $ClaudeSeatViewStateCopyWith<$Res> {
  _$ClaudeSeatViewStateCopyWithImpl(this._self, this._then);

  final ClaudeSeatViewState _self;
  final $Res Function(ClaudeSeatViewState) _then;

/// Create a copy of ClaudeSeatViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? action = null,Object? selectedTier = null,Object? seat = freezed,Object? redirectUrl = freezed,Object? inStripe = null,Object? failure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as SeatAction,selectedTier: null == selectedTier ? _self.selectedTier : selectedTier // ignore: cast_nullable_to_non_nullable
as ClaudeTier,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as ClaudeSeat?,redirectUrl: freezed == redirectUrl ? _self.redirectUrl : redirectUrl // ignore: cast_nullable_to_non_nullable
as Uri?,inStripe: null == inStripe ? _self.inStripe : inStripe // ignore: cast_nullable_to_non_nullable
as SeatInStripe,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of ClaudeSeatViewState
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


/// Adds pattern-matching-related methods to [ClaudeSeatViewState].
extension ClaudeSeatViewStatePatterns on ClaudeSeatViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeSeatViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeSeatViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeSeatViewState value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeSeatViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeSeatViewState value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeSeatViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  SeatAction action,  ClaudeTier selectedTier,  ClaudeSeat? seat,  Uri? redirectUrl,  SeatInStripe inStripe,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeSeatViewState() when $default != null:
return $default(_that.status,_that.action,_that.selectedTier,_that.seat,_that.redirectUrl,_that.inStripe,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  SeatAction action,  ClaudeTier selectedTier,  ClaudeSeat? seat,  Uri? redirectUrl,  SeatInStripe inStripe,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ClaudeSeatViewState():
return $default(_that.status,_that.action,_that.selectedTier,_that.seat,_that.redirectUrl,_that.inStripe,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  SeatAction action,  ClaudeTier selectedTier,  ClaudeSeat? seat,  Uri? redirectUrl,  SeatInStripe inStripe,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeSeatViewState() when $default != null:
return $default(_that.status,_that.action,_that.selectedTier,_that.seat,_that.redirectUrl,_that.inStripe,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ClaudeSeatViewState implements ClaudeSeatViewState {
  const _ClaudeSeatViewState({this.status = RequestStatus.initial, this.action = SeatAction.idle, this.selectedTier = ClaudeTier.standard, this.seat, this.redirectUrl, this.inStripe = SeatInStripe.none, this.failure});
  

@override@JsonKey() final  RequestStatus status;
@override@JsonKey() final  SeatAction action;
@override@JsonKey() final  ClaudeTier selectedTier;
@override final  ClaudeSeat? seat;
/// Payment or portal page to open after an action.
@override final  Uri? redirectUrl;
/// What the member is finishing in the Stripe page at [redirectUrl].
@override@JsonKey() final  SeatInStripe inStripe;
@override final  Failure? failure;

/// Create a copy of ClaudeSeatViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeSeatViewStateCopyWith<_ClaudeSeatViewState> get copyWith => __$ClaudeSeatViewStateCopyWithImpl<_ClaudeSeatViewState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeSeatViewState&&(identical(other.status, status) || other.status == status)&&(identical(other.action, action) || other.action == action)&&(identical(other.selectedTier, selectedTier) || other.selectedTier == selectedTier)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.redirectUrl, redirectUrl) || other.redirectUrl == redirectUrl)&&(identical(other.inStripe, inStripe) || other.inStripe == inStripe)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,status,action,selectedTier,seat,redirectUrl,inStripe,failure);

@override
String toString() {
  return 'ClaudeSeatViewState(status: $status, action: $action, selectedTier: $selectedTier, seat: $seat, redirectUrl: $redirectUrl, inStripe: $inStripe, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ClaudeSeatViewStateCopyWith<$Res> implements $ClaudeSeatViewStateCopyWith<$Res> {
  factory _$ClaudeSeatViewStateCopyWith(_ClaudeSeatViewState value, $Res Function(_ClaudeSeatViewState) _then) = __$ClaudeSeatViewStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, SeatAction action, ClaudeTier selectedTier, ClaudeSeat? seat, Uri? redirectUrl, SeatInStripe inStripe, Failure? failure
});


@override $ClaudeSeatCopyWith<$Res>? get seat;

}
/// @nodoc
class __$ClaudeSeatViewStateCopyWithImpl<$Res>
    implements _$ClaudeSeatViewStateCopyWith<$Res> {
  __$ClaudeSeatViewStateCopyWithImpl(this._self, this._then);

  final _ClaudeSeatViewState _self;
  final $Res Function(_ClaudeSeatViewState) _then;

/// Create a copy of ClaudeSeatViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? action = null,Object? selectedTier = null,Object? seat = freezed,Object? redirectUrl = freezed,Object? inStripe = null,Object? failure = freezed,}) {
  return _then(_ClaudeSeatViewState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as SeatAction,selectedTier: null == selectedTier ? _self.selectedTier : selectedTier // ignore: cast_nullable_to_non_nullable
as ClaudeTier,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as ClaudeSeat?,redirectUrl: freezed == redirectUrl ? _self.redirectUrl : redirectUrl // ignore: cast_nullable_to_non_nullable
as Uri?,inStripe: null == inStripe ? _self.inStripe : inStripe // ignore: cast_nullable_to_non_nullable
as SeatInStripe,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of ClaudeSeatViewState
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
