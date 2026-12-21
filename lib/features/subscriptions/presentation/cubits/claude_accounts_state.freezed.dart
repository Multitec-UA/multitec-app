// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'claude_accounts_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClaudeAccountsState {

 RequestStatus get status; ClaudeAccountAction? get action;/// The account the last action is about (none for add and waitlist).
 String? get accountId;/// A page to open in the browser: a checkout, a portal, or a
/// cancellation to finish in Stripe.
 Uri? get redirect; Failure? get failure;
/// Create a copy of ClaudeAccountsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeAccountsStateCopyWith<ClaudeAccountsState> get copyWith => _$ClaudeAccountsStateCopyWithImpl<ClaudeAccountsState>(this as ClaudeAccountsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeAccountsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeAccountsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.redirect, _this.redirect) || other.redirect == _this.redirect)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ClaudeAccountsState;
  return Object.hash(runtimeType,_this.status,_this.action,_this.accountId,_this.redirect,_this.failure);
}

@override
String toString() {
  final _this = this as ClaudeAccountsState;
  return 'ClaudeAccountsState(status: ${_this.status}, action: ${_this.action}, accountId: ${_this.accountId}, redirect: ${_this.redirect}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ClaudeAccountsStateCopyWith<$Res>  {
  factory $ClaudeAccountsStateCopyWith(ClaudeAccountsState value, $Res Function(ClaudeAccountsState) _then) = _$ClaudeAccountsStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, ClaudeAccountAction? action, String? accountId, Uri? redirect, Failure? failure
});




}
/// @nodoc
class _$ClaudeAccountsStateCopyWithImpl<$Res>
    implements $ClaudeAccountsStateCopyWith<$Res> {
  _$ClaudeAccountsStateCopyWithImpl(this._self, this._then);

  final ClaudeAccountsState _self;
  final $Res Function(ClaudeAccountsState) _then;

/// Create a copy of ClaudeAccountsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? action = freezed,Object? accountId = freezed,Object? redirect = freezed,Object? failure = freezed,}) {
  return _then(ClaudeAccountsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ClaudeAccountAction?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,redirect: freezed == redirect ? _self.redirect : redirect // ignore: cast_nullable_to_non_nullable
as Uri?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeAccountsState].
extension ClaudeAccountsStatePatterns on ClaudeAccountsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeAccountsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeAccountsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeAccountsState value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeAccountsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeAccountsState value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeAccountsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  ClaudeAccountAction? action,  String? accountId,  Uri? redirect,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeAccountsState() when $default != null:
return $default(_that.status,_that.action,_that.accountId,_that.redirect,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  ClaudeAccountAction? action,  String? accountId,  Uri? redirect,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ClaudeAccountsState():
return $default(_that.status,_that.action,_that.accountId,_that.redirect,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  ClaudeAccountAction? action,  String? accountId,  Uri? redirect,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeAccountsState() when $default != null:
return $default(_that.status,_that.action,_that.accountId,_that.redirect,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ClaudeAccountsState extends ClaudeAccountsState {
  const _ClaudeAccountsState({this.status = RequestStatus.initial, this.action, this.accountId, this.redirect, this.failure}): super._();
  

@override@JsonKey() final  RequestStatus status;
@override final  ClaudeAccountAction? action;
/// The account the last action is about (none for add and waitlist).
@override final  String? accountId;
/// A page to open in the browser: a checkout, a portal, or a
/// cancellation to finish in Stripe.
@override final  Uri? redirect;
@override final  Failure? failure;

/// Create a copy of ClaudeAccountsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeAccountsStateCopyWith<_ClaudeAccountsState> get copyWith => __$ClaudeAccountsStateCopyWithImpl<_ClaudeAccountsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeAccountsState&&(identical(other.status, status) || other.status == status)&&(identical(other.action, action) || other.action == action)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.redirect, redirect) || other.redirect == redirect)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,action,accountId,redirect,failure);
}

@override
String toString() {
    return 'ClaudeAccountsState(status: $status, action: $action, accountId: $accountId, redirect: $redirect, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ClaudeAccountsStateCopyWith<$Res> implements $ClaudeAccountsStateCopyWith<$Res> {
  factory _$ClaudeAccountsStateCopyWith(_ClaudeAccountsState value, $Res Function(_ClaudeAccountsState) _then) = __$ClaudeAccountsStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, ClaudeAccountAction? action, String? accountId, Uri? redirect, Failure? failure
});




}
/// @nodoc
class __$ClaudeAccountsStateCopyWithImpl<$Res>
    implements _$ClaudeAccountsStateCopyWith<$Res> {
  __$ClaudeAccountsStateCopyWithImpl(this._self, this._then);

  final _ClaudeAccountsState _self;
  final $Res Function(_ClaudeAccountsState) _then;

/// Create a copy of ClaudeAccountsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? action = freezed,Object? accountId = freezed,Object? redirect = freezed,Object? failure = freezed,}) {
  return _then(_ClaudeAccountsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ClaudeAccountAction?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,redirect: freezed == redirect ? _self.redirect : redirect // ignore: cast_nullable_to_non_nullable
as Uri?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
