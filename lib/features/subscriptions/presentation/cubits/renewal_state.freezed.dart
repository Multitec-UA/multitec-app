// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'renewal_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RenewalState {

 RenewalPhase get phase; RenewalQuote? get quote;/// Payment page to open once [phase] is `redirect`.
 Uri? get checkoutUrl; Failure? get failure;
/// Create a copy of RenewalState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenewalStateCopyWith<RenewalState> get copyWith => _$RenewalStateCopyWithImpl<RenewalState>(this as RenewalState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RenewalState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenewalState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.quote, _this.quote) || other.quote == _this.quote)&&(identical(other.checkoutUrl, _this.checkoutUrl) || other.checkoutUrl == _this.checkoutUrl)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as RenewalState;
  return Object.hash(runtimeType,_this.phase,_this.quote,_this.checkoutUrl,_this.failure);
}

@override
String toString() {
  final _this = this as RenewalState;
  return 'RenewalState(phase: ${_this.phase}, quote: ${_this.quote}, checkoutUrl: ${_this.checkoutUrl}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $RenewalStateCopyWith<$Res>  {
  factory $RenewalStateCopyWith(RenewalState value, $Res Function(RenewalState) _then) = _$RenewalStateCopyWithImpl;
@useResult
$Res call({
 RenewalPhase phase, RenewalQuote? quote, Uri? checkoutUrl, Failure? failure
});


$RenewalQuoteCopyWith<$Res>? get quote;

}
/// @nodoc
class _$RenewalStateCopyWithImpl<$Res>
    implements $RenewalStateCopyWith<$Res> {
  _$RenewalStateCopyWithImpl(this._self, this._then);

  final RenewalState _self;
  final $Res Function(RenewalState) _then;

/// Create a copy of RenewalState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? quote = freezed,Object? checkoutUrl = freezed,Object? failure = freezed,}) {
  return _then(RenewalState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as RenewalPhase,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as RenewalQuote?,checkoutUrl: freezed == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as Uri?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of RenewalState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RenewalQuoteCopyWith<$Res>? get quote {
    if (_self.quote == null) {
    return null;
  }

  return $RenewalQuoteCopyWith<$Res>(_self.quote!, (value) {
    return _then(_self.copyWith(quote: value));
  });
}
}


/// Adds pattern-matching-related methods to [RenewalState].
extension RenewalStatePatterns on RenewalState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenewalState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenewalState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenewalState value)  $default,){
final _that = this;
switch (_that) {
case _RenewalState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenewalState value)?  $default,){
final _that = this;
switch (_that) {
case _RenewalState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RenewalPhase phase,  RenewalQuote? quote,  Uri? checkoutUrl,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenewalState() when $default != null:
return $default(_that.phase,_that.quote,_that.checkoutUrl,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RenewalPhase phase,  RenewalQuote? quote,  Uri? checkoutUrl,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _RenewalState():
return $default(_that.phase,_that.quote,_that.checkoutUrl,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RenewalPhase phase,  RenewalQuote? quote,  Uri? checkoutUrl,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _RenewalState() when $default != null:
return $default(_that.phase,_that.quote,_that.checkoutUrl,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _RenewalState implements RenewalState {
  const _RenewalState({this.phase = RenewalPhase.initial, this.quote, this.checkoutUrl, this.failure});
  

@override@JsonKey() final  RenewalPhase phase;
@override final  RenewalQuote? quote;
/// Payment page to open once [phase] is `redirect`.
@override final  Uri? checkoutUrl;
@override final  Failure? failure;

/// Create a copy of RenewalState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenewalStateCopyWith<_RenewalState> get copyWith => __$RenewalStateCopyWithImpl<_RenewalState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenewalState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.quote, quote) || other.quote == quote)&&(identical(other.checkoutUrl, checkoutUrl) || other.checkoutUrl == checkoutUrl)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,quote,checkoutUrl,failure);
}

@override
String toString() {
    return 'RenewalState(phase: $phase, quote: $quote, checkoutUrl: $checkoutUrl, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$RenewalStateCopyWith<$Res> implements $RenewalStateCopyWith<$Res> {
  factory _$RenewalStateCopyWith(_RenewalState value, $Res Function(_RenewalState) _then) = __$RenewalStateCopyWithImpl;
@override @useResult
$Res call({
 RenewalPhase phase, RenewalQuote? quote, Uri? checkoutUrl, Failure? failure
});


@override $RenewalQuoteCopyWith<$Res>? get quote;

}
/// @nodoc
class __$RenewalStateCopyWithImpl<$Res>
    implements _$RenewalStateCopyWith<$Res> {
  __$RenewalStateCopyWithImpl(this._self, this._then);

  final _RenewalState _self;
  final $Res Function(_RenewalState) _then;

/// Create a copy of RenewalState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? quote = freezed,Object? checkoutUrl = freezed,Object? failure = freezed,}) {
  return _then(_RenewalState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as RenewalPhase,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as RenewalQuote?,checkoutUrl: freezed == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as Uri?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of RenewalState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RenewalQuoteCopyWith<$Res>? get quote {
    if (_self.quote == null) {
    return null;
  }

  return $RenewalQuoteCopyWith<$Res>(_self.quote!, (value) {
    return _then(_self.copyWith(quote: value));
  });
}
}

// dart format on
