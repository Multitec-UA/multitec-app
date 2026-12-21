// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'announcements_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AnnouncementsState {

 RequestStatus get status; List<Announcement> get items; Failure? get failure;
/// Create a copy of AnnouncementsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementsStateCopyWith<AnnouncementsState> get copyWith => _$AnnouncementsStateCopyWithImpl<AnnouncementsState>(this as AnnouncementsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AnnouncementsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementsState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as AnnouncementsState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.items),_this.failure);
}

@override
String toString() {
  final _this = this as AnnouncementsState;
  return 'AnnouncementsState(status: ${_this.status}, items: ${_this.items}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $AnnouncementsStateCopyWith<$Res>  {
  factory $AnnouncementsStateCopyWith(AnnouncementsState value, $Res Function(AnnouncementsState) _then) = _$AnnouncementsStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, List<Announcement> items, Failure? failure
});




}
/// @nodoc
class _$AnnouncementsStateCopyWithImpl<$Res>
    implements $AnnouncementsStateCopyWith<$Res> {
  _$AnnouncementsStateCopyWithImpl(this._self, this._then);

  final AnnouncementsState _self;
  final $Res Function(AnnouncementsState) _then;

/// Create a copy of AnnouncementsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? items = null,Object? failure = freezed,}) {
  return _then(AnnouncementsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Announcement>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [AnnouncementsState].
extension AnnouncementsStatePatterns on AnnouncementsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementsState value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementsState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementsState value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  List<Announcement> items,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementsState() when $default != null:
return $default(_that.status,_that.items,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  List<Announcement> items,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementsState():
return $default(_that.status,_that.items,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  List<Announcement> items,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementsState() when $default != null:
return $default(_that.status,_that.items,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _AnnouncementsState extends AnnouncementsState {
  const _AnnouncementsState({this.status = RequestStatus.initial,  List<Announcement> items = const <Announcement>[], this.failure}): _items = items,super._();
  

@override@JsonKey() final  RequestStatus status;
 final  List<Announcement> _items;
@override@JsonKey() List<Announcement> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  Failure? failure;

/// Create a copy of AnnouncementsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementsStateCopyWith<_AnnouncementsState> get copyWith => __$AnnouncementsStateCopyWithImpl<_AnnouncementsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementsState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_items),failure);
}

@override
String toString() {
    return 'AnnouncementsState(status: $status, items: $items, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementsStateCopyWith<$Res> implements $AnnouncementsStateCopyWith<$Res> {
  factory _$AnnouncementsStateCopyWith(_AnnouncementsState value, $Res Function(_AnnouncementsState) _then) = __$AnnouncementsStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, List<Announcement> items, Failure? failure
});




}
/// @nodoc
class __$AnnouncementsStateCopyWithImpl<$Res>
    implements _$AnnouncementsStateCopyWith<$Res> {
  __$AnnouncementsStateCopyWithImpl(this._self, this._then);

  final _AnnouncementsState _self;
  final $Res Function(_AnnouncementsState) _then;

/// Create a copy of AnnouncementsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? items = null,Object? failure = freezed,}) {
  return _then(_AnnouncementsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Announcement>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
