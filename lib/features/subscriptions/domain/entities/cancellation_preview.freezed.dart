// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancellation_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CancellationPreview {

 DateTime get accessUntil;/// Kept until [accessUntil].
 List<MembershipBenefit> get kept;/// Gone after [accessUntil].
 List<MembershipBenefit> get lost;/// Not touched by this cancellation (the Claude seat is a separate
/// subscription).
 List<MembershipBenefit> get unaffected;
/// Create a copy of CancellationPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancellationPreviewCopyWith<CancellationPreview> get copyWith => _$CancellationPreviewCopyWithImpl<CancellationPreview>(this as CancellationPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CancellationPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancellationPreview&&(identical(other.accessUntil, _this.accessUntil) || other.accessUntil == _this.accessUntil)&&const DeepCollectionEquality().equals(other.kept, _this.kept)&&const DeepCollectionEquality().equals(other.lost, _this.lost)&&const DeepCollectionEquality().equals(other.unaffected, _this.unaffected));
}


@override
int get hashCode {
  final _this = this as CancellationPreview;
  return Object.hash(runtimeType,_this.accessUntil,const DeepCollectionEquality().hash(_this.kept),const DeepCollectionEquality().hash(_this.lost),const DeepCollectionEquality().hash(_this.unaffected));
}

@override
String toString() {
  final _this = this as CancellationPreview;
  return 'CancellationPreview(accessUntil: ${_this.accessUntil}, kept: ${_this.kept}, lost: ${_this.lost}, unaffected: ${_this.unaffected})';
}


}

/// @nodoc
abstract mixin class $CancellationPreviewCopyWith<$Res>  {
  factory $CancellationPreviewCopyWith(CancellationPreview value, $Res Function(CancellationPreview) _then) = _$CancellationPreviewCopyWithImpl;
@useResult
$Res call({
 DateTime accessUntil, List<MembershipBenefit> kept, List<MembershipBenefit> lost, List<MembershipBenefit> unaffected
});




}
/// @nodoc
class _$CancellationPreviewCopyWithImpl<$Res>
    implements $CancellationPreviewCopyWith<$Res> {
  _$CancellationPreviewCopyWithImpl(this._self, this._then);

  final CancellationPreview _self;
  final $Res Function(CancellationPreview) _then;

/// Create a copy of CancellationPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessUntil = null,Object? kept = null,Object? lost = null,Object? unaffected = null,}) {
  return _then(CancellationPreview(
accessUntil: null == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime,kept: null == kept ? _self.kept : kept // ignore: cast_nullable_to_non_nullable
as List<MembershipBenefit>,lost: null == lost ? _self.lost : lost // ignore: cast_nullable_to_non_nullable
as List<MembershipBenefit>,unaffected: null == unaffected ? _self.unaffected : unaffected // ignore: cast_nullable_to_non_nullable
as List<MembershipBenefit>,
  ));
}

}


/// Adds pattern-matching-related methods to [CancellationPreview].
extension CancellationPreviewPatterns on CancellationPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CancellationPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CancellationPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CancellationPreview value)  $default,){
final _that = this;
switch (_that) {
case _CancellationPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CancellationPreview value)?  $default,){
final _that = this;
switch (_that) {
case _CancellationPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime accessUntil,  List<MembershipBenefit> kept,  List<MembershipBenefit> lost,  List<MembershipBenefit> unaffected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CancellationPreview() when $default != null:
return $default(_that.accessUntil,_that.kept,_that.lost,_that.unaffected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime accessUntil,  List<MembershipBenefit> kept,  List<MembershipBenefit> lost,  List<MembershipBenefit> unaffected)  $default,) {final _that = this;
switch (_that) {
case _CancellationPreview():
return $default(_that.accessUntil,_that.kept,_that.lost,_that.unaffected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime accessUntil,  List<MembershipBenefit> kept,  List<MembershipBenefit> lost,  List<MembershipBenefit> unaffected)?  $default,) {final _that = this;
switch (_that) {
case _CancellationPreview() when $default != null:
return $default(_that.accessUntil,_that.kept,_that.lost,_that.unaffected);case _:
  return null;

}
}

}

/// @nodoc


class _CancellationPreview implements CancellationPreview {
  const _CancellationPreview({required this.accessUntil, required  List<MembershipBenefit> kept, required  List<MembershipBenefit> lost,  List<MembershipBenefit> unaffected = const <MembershipBenefit>[]}): _kept = kept,_lost = lost,_unaffected = unaffected;
  

@override final  DateTime accessUntil;
/// Kept until [accessUntil].
 final  List<MembershipBenefit> _kept;
/// Kept until [accessUntil].
@override List<MembershipBenefit> get kept {
  if (_kept is EqualUnmodifiableListView) return _kept;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_kept);
}

/// Gone after [accessUntil].
 final  List<MembershipBenefit> _lost;
/// Gone after [accessUntil].
@override List<MembershipBenefit> get lost {
  if (_lost is EqualUnmodifiableListView) return _lost;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lost);
}

/// Not touched by this cancellation (the Claude seat is a separate
/// subscription).
 final  List<MembershipBenefit> _unaffected;
/// Not touched by this cancellation (the Claude seat is a separate
/// subscription).
@override@JsonKey() List<MembershipBenefit> get unaffected {
  if (_unaffected is EqualUnmodifiableListView) return _unaffected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unaffected);
}


/// Create a copy of CancellationPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancellationPreviewCopyWith<_CancellationPreview> get copyWith => __$CancellationPreviewCopyWithImpl<_CancellationPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancellationPreview&&(identical(other.accessUntil, accessUntil) || other.accessUntil == accessUntil)&&const DeepCollectionEquality().equals(other.kept, _kept)&&const DeepCollectionEquality().equals(other.lost, _lost)&&const DeepCollectionEquality().equals(other.unaffected, _unaffected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accessUntil,const DeepCollectionEquality().hash(_kept),const DeepCollectionEquality().hash(_lost),const DeepCollectionEquality().hash(_unaffected));
}

@override
String toString() {
    return 'CancellationPreview(accessUntil: $accessUntil, kept: $kept, lost: $lost, unaffected: $unaffected)';
}


}

/// @nodoc
abstract mixin class _$CancellationPreviewCopyWith<$Res> implements $CancellationPreviewCopyWith<$Res> {
  factory _$CancellationPreviewCopyWith(_CancellationPreview value, $Res Function(_CancellationPreview) _then) = __$CancellationPreviewCopyWithImpl;
@override @useResult
$Res call({
 DateTime accessUntil, List<MembershipBenefit> kept, List<MembershipBenefit> lost, List<MembershipBenefit> unaffected
});




}
/// @nodoc
class __$CancellationPreviewCopyWithImpl<$Res>
    implements _$CancellationPreviewCopyWith<$Res> {
  __$CancellationPreviewCopyWithImpl(this._self, this._then);

  final _CancellationPreview _self;
  final $Res Function(_CancellationPreview) _then;

/// Create a copy of CancellationPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessUntil = null,Object? kept = null,Object? lost = null,Object? unaffected = null,}) {
  return _then(_CancellationPreview(
accessUntil: null == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime,kept: null == kept ? _self._kept : kept // ignore: cast_nullable_to_non_nullable
as List<MembershipBenefit>,lost: null == lost ? _self._lost : lost // ignore: cast_nullable_to_non_nullable
as List<MembershipBenefit>,unaffected: null == unaffected ? _self._unaffected : unaffected // ignore: cast_nullable_to_non_nullable
as List<MembershipBenefit>,
  ));
}


}

// dart format on
