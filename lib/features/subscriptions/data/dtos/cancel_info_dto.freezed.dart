// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancel_info_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CancelInfoDto {

@JsonKey(name: 'access_until', fromJson: _parseAccessUntil) DateTime? get accessUntil;@JsonKey(fromJson: _parseNames) List<String> get kept;@JsonKey(fromJson: _parseNames) List<String> get lost;@JsonKey(fromJson: _parseNames) List<String> get unaffected;
/// Create a copy of CancelInfoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelInfoDtoCopyWith<CancelInfoDto> get copyWith => _$CancelInfoDtoCopyWithImpl<CancelInfoDto>(this as CancelInfoDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CancelInfoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelInfoDto&&(identical(other.accessUntil, _this.accessUntil) || other.accessUntil == _this.accessUntil)&&const DeepCollectionEquality().equals(other.kept, _this.kept)&&const DeepCollectionEquality().equals(other.lost, _this.lost)&&const DeepCollectionEquality().equals(other.unaffected, _this.unaffected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CancelInfoDto;
  return Object.hash(runtimeType,_this.accessUntil,const DeepCollectionEquality().hash(_this.kept),const DeepCollectionEquality().hash(_this.lost),const DeepCollectionEquality().hash(_this.unaffected));
}

@override
String toString() {
  final _this = this as CancelInfoDto;
  return 'CancelInfoDto(accessUntil: ${_this.accessUntil}, kept: ${_this.kept}, lost: ${_this.lost}, unaffected: ${_this.unaffected})';
}


}

/// @nodoc
abstract mixin class $CancelInfoDtoCopyWith<$Res>  {
  factory $CancelInfoDtoCopyWith(CancelInfoDto value, $Res Function(CancelInfoDto) _then) = _$CancelInfoDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'access_until', fromJson: _parseAccessUntil) DateTime? accessUntil,@JsonKey(fromJson: _parseNames) List<String> kept,@JsonKey(fromJson: _parseNames) List<String> lost,@JsonKey(fromJson: _parseNames) List<String> unaffected
});




}
/// @nodoc
class _$CancelInfoDtoCopyWithImpl<$Res>
    implements $CancelInfoDtoCopyWith<$Res> {
  _$CancelInfoDtoCopyWithImpl(this._self, this._then);

  final CancelInfoDto _self;
  final $Res Function(CancelInfoDto) _then;

/// Create a copy of CancelInfoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessUntil = freezed,Object? kept = null,Object? lost = null,Object? unaffected = null,}) {
  return _then(CancelInfoDto(
accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,kept: null == kept ? _self.kept : kept // ignore: cast_nullable_to_non_nullable
as List<String>,lost: null == lost ? _self.lost : lost // ignore: cast_nullable_to_non_nullable
as List<String>,unaffected: null == unaffected ? _self.unaffected : unaffected // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [CancelInfoDto].
extension CancelInfoDtoPatterns on CancelInfoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CancelInfoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CancelInfoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CancelInfoDto value)  $default,){
final _that = this;
switch (_that) {
case _CancelInfoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CancelInfoDto value)?  $default,){
final _that = this;
switch (_that) {
case _CancelInfoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'access_until', fromJson: _parseAccessUntil)  DateTime? accessUntil, @JsonKey(fromJson: _parseNames)  List<String> kept, @JsonKey(fromJson: _parseNames)  List<String> lost, @JsonKey(fromJson: _parseNames)  List<String> unaffected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CancelInfoDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'access_until', fromJson: _parseAccessUntil)  DateTime? accessUntil, @JsonKey(fromJson: _parseNames)  List<String> kept, @JsonKey(fromJson: _parseNames)  List<String> lost, @JsonKey(fromJson: _parseNames)  List<String> unaffected)  $default,) {final _that = this;
switch (_that) {
case _CancelInfoDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'access_until', fromJson: _parseAccessUntil)  DateTime? accessUntil, @JsonKey(fromJson: _parseNames)  List<String> kept, @JsonKey(fromJson: _parseNames)  List<String> lost, @JsonKey(fromJson: _parseNames)  List<String> unaffected)?  $default,) {final _that = this;
switch (_that) {
case _CancelInfoDto() when $default != null:
return $default(_that.accessUntil,_that.kept,_that.lost,_that.unaffected);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CancelInfoDto extends CancelInfoDto {
  const _CancelInfoDto({@JsonKey(name: 'access_until', fromJson: _parseAccessUntil) this.accessUntil, @JsonKey(fromJson: _parseNames)  List<String> kept = const <String>[], @JsonKey(fromJson: _parseNames)  List<String> lost = const <String>[], @JsonKey(fromJson: _parseNames)  List<String> unaffected = const <String>[]}): _kept = kept,_lost = lost,_unaffected = unaffected,super._();
  factory _CancelInfoDto.fromJson(Map<String, dynamic> json) => _$CancelInfoDtoFromJson(json);

@override@JsonKey(name: 'access_until', fromJson: _parseAccessUntil) final  DateTime? accessUntil;
 final  List<String> _kept;
@override@JsonKey(fromJson: _parseNames) List<String> get kept {
  if (_kept is EqualUnmodifiableListView) return _kept;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_kept);
}

 final  List<String> _lost;
@override@JsonKey(fromJson: _parseNames) List<String> get lost {
  if (_lost is EqualUnmodifiableListView) return _lost;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lost);
}

 final  List<String> _unaffected;
@override@JsonKey(fromJson: _parseNames) List<String> get unaffected {
  if (_unaffected is EqualUnmodifiableListView) return _unaffected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unaffected);
}


/// Create a copy of CancelInfoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelInfoDtoCopyWith<_CancelInfoDto> get copyWith => __$CancelInfoDtoCopyWithImpl<_CancelInfoDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelInfoDto&&(identical(other.accessUntil, accessUntil) || other.accessUntil == accessUntil)&&const DeepCollectionEquality().equals(other.kept, _kept)&&const DeepCollectionEquality().equals(other.lost, _lost)&&const DeepCollectionEquality().equals(other.unaffected, _unaffected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessUntil,const DeepCollectionEquality().hash(_kept),const DeepCollectionEquality().hash(_lost),const DeepCollectionEquality().hash(_unaffected));
}

@override
String toString() {
    return 'CancelInfoDto(accessUntil: $accessUntil, kept: $kept, lost: $lost, unaffected: $unaffected)';
}


}

/// @nodoc
abstract mixin class _$CancelInfoDtoCopyWith<$Res> implements $CancelInfoDtoCopyWith<$Res> {
  factory _$CancelInfoDtoCopyWith(_CancelInfoDto value, $Res Function(_CancelInfoDto) _then) = __$CancelInfoDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'access_until', fromJson: _parseAccessUntil) DateTime? accessUntil,@JsonKey(fromJson: _parseNames) List<String> kept,@JsonKey(fromJson: _parseNames) List<String> lost,@JsonKey(fromJson: _parseNames) List<String> unaffected
});




}
/// @nodoc
class __$CancelInfoDtoCopyWithImpl<$Res>
    implements _$CancelInfoDtoCopyWith<$Res> {
  __$CancelInfoDtoCopyWithImpl(this._self, this._then);

  final _CancelInfoDto _self;
  final $Res Function(_CancelInfoDto) _then;

/// Create a copy of CancelInfoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessUntil = freezed,Object? kept = null,Object? lost = null,Object? unaffected = null,}) {
  return _then(_CancelInfoDto(
accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,kept: null == kept ? _self._kept : kept // ignore: cast_nullable_to_non_nullable
as List<String>,lost: null == lost ? _self._lost : lost // ignore: cast_nullable_to_non_nullable
as List<String>,unaffected: null == unaffected ? _self._unaffected : unaffected // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
