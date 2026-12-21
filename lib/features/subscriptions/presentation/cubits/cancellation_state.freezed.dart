// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancellation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CancellationState {

 CancellationPhase get phase; CancellationPreview? get preview; Uri? get portalUrl; Failure? get failure;/// Optional reason, sent with the cancellation and stored without a name.
 CancelReason? get reason;
/// Create a copy of CancellationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancellationStateCopyWith<CancellationState> get copyWith => _$CancellationStateCopyWithImpl<CancellationState>(this as CancellationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CancellationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancellationState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.portalUrl, _this.portalUrl) || other.portalUrl == _this.portalUrl)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as CancellationState;
  return Object.hash(runtimeType,_this.phase,_this.preview,_this.portalUrl,_this.failure,_this.reason);
}

@override
String toString() {
  final _this = this as CancellationState;
  return 'CancellationState(phase: ${_this.phase}, preview: ${_this.preview}, portalUrl: ${_this.portalUrl}, failure: ${_this.failure}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $CancellationStateCopyWith<$Res>  {
  factory $CancellationStateCopyWith(CancellationState value, $Res Function(CancellationState) _then) = _$CancellationStateCopyWithImpl;
@useResult
$Res call({
 CancellationPhase phase, CancellationPreview? preview, Uri? portalUrl, Failure? failure, CancelReason? reason
});


$CancellationPreviewCopyWith<$Res>? get preview;

}
/// @nodoc
class _$CancellationStateCopyWithImpl<$Res>
    implements $CancellationStateCopyWith<$Res> {
  _$CancellationStateCopyWithImpl(this._self, this._then);

  final CancellationState _self;
  final $Res Function(CancellationState) _then;

/// Create a copy of CancellationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? preview = freezed,Object? portalUrl = freezed,Object? failure = freezed,Object? reason = freezed,}) {
  return _then(CancellationState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CancellationPhase,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as CancellationPreview?,portalUrl: freezed == portalUrl ? _self.portalUrl : portalUrl // ignore: cast_nullable_to_non_nullable
as Uri?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CancelReason?,
  ));
}
/// Create a copy of CancellationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CancellationPreviewCopyWith<$Res>? get preview {
    if (_self.preview == null) {
    return null;
  }

  return $CancellationPreviewCopyWith<$Res>(_self.preview!, (value) {
    return _then(_self.copyWith(preview: value));
  });
}
}


/// Adds pattern-matching-related methods to [CancellationState].
extension CancellationStatePatterns on CancellationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CancellationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CancellationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CancellationState value)  $default,){
final _that = this;
switch (_that) {
case _CancellationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CancellationState value)?  $default,){
final _that = this;
switch (_that) {
case _CancellationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CancellationPhase phase,  CancellationPreview? preview,  Uri? portalUrl,  Failure? failure,  CancelReason? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CancellationState() when $default != null:
return $default(_that.phase,_that.preview,_that.portalUrl,_that.failure,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CancellationPhase phase,  CancellationPreview? preview,  Uri? portalUrl,  Failure? failure,  CancelReason? reason)  $default,) {final _that = this;
switch (_that) {
case _CancellationState():
return $default(_that.phase,_that.preview,_that.portalUrl,_that.failure,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CancellationPhase phase,  CancellationPreview? preview,  Uri? portalUrl,  Failure? failure,  CancelReason? reason)?  $default,) {final _that = this;
switch (_that) {
case _CancellationState() when $default != null:
return $default(_that.phase,_that.preview,_that.portalUrl,_that.failure,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _CancellationState implements CancellationState {
  const _CancellationState({this.phase = CancellationPhase.initial, this.preview, this.portalUrl, this.failure, this.reason});
  

@override@JsonKey() final  CancellationPhase phase;
@override final  CancellationPreview? preview;
@override final  Uri? portalUrl;
@override final  Failure? failure;
/// Optional reason, sent with the cancellation and stored without a name.
@override final  CancelReason? reason;

/// Create a copy of CancellationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancellationStateCopyWith<_CancellationState> get copyWith => __$CancellationStateCopyWithImpl<_CancellationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancellationState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.portalUrl, portalUrl) || other.portalUrl == portalUrl)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,preview,portalUrl,failure,reason);
}

@override
String toString() {
    return 'CancellationState(phase: $phase, preview: $preview, portalUrl: $portalUrl, failure: $failure, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$CancellationStateCopyWith<$Res> implements $CancellationStateCopyWith<$Res> {
  factory _$CancellationStateCopyWith(_CancellationState value, $Res Function(_CancellationState) _then) = __$CancellationStateCopyWithImpl;
@override @useResult
$Res call({
 CancellationPhase phase, CancellationPreview? preview, Uri? portalUrl, Failure? failure, CancelReason? reason
});


@override $CancellationPreviewCopyWith<$Res>? get preview;

}
/// @nodoc
class __$CancellationStateCopyWithImpl<$Res>
    implements _$CancellationStateCopyWith<$Res> {
  __$CancellationStateCopyWithImpl(this._self, this._then);

  final _CancellationState _self;
  final $Res Function(_CancellationState) _then;

/// Create a copy of CancellationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? preview = freezed,Object? portalUrl = freezed,Object? failure = freezed,Object? reason = freezed,}) {
  return _then(_CancellationState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CancellationPhase,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as CancellationPreview?,portalUrl: freezed == portalUrl ? _self.portalUrl : portalUrl // ignore: cast_nullable_to_non_nullable
as Uri?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CancelReason?,
  ));
}

/// Create a copy of CancellationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CancellationPreviewCopyWith<$Res>? get preview {
    if (_self.preview == null) {
    return null;
  }

  return $CancellationPreviewCopyWith<$Res>(_self.preview!, (value) {
    return _then(_self.copyWith(preview: value));
  });
}
}

// dart format on
