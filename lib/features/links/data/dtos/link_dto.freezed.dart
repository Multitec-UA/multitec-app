// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LinkDto {

 String get id; String get title; Uri get url; String? get description;@JsonKey(fromJson: readString) String? get category;
/// Create a copy of LinkDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkDtoCopyWith<LinkDto> get copyWith => _$LinkDtoCopyWithImpl<LinkDto>(this as LinkDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LinkDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LinkDto;
  return Object.hash(runtimeType,_this.id,_this.title,_this.url,_this.description,_this.category);
}

@override
String toString() {
  final _this = this as LinkDto;
  return 'LinkDto(id: ${_this.id}, title: ${_this.title}, url: ${_this.url}, description: ${_this.description}, category: ${_this.category})';
}


}

/// @nodoc
abstract mixin class $LinkDtoCopyWith<$Res>  {
  factory $LinkDtoCopyWith(LinkDto value, $Res Function(LinkDto) _then) = _$LinkDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title, Uri url, String? description,@JsonKey(fromJson: readString) String? category
});




}
/// @nodoc
class _$LinkDtoCopyWithImpl<$Res>
    implements $LinkDtoCopyWith<$Res> {
  _$LinkDtoCopyWithImpl(this._self, this._then);

  final LinkDto _self;
  final $Res Function(LinkDto) _then;

/// Create a copy of LinkDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? url = null,Object? description = freezed,Object? category = freezed,}) {
  return _then(LinkDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkDto].
extension LinkDtoPatterns on LinkDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkDto value)  $default,){
final _that = this;
switch (_that) {
case _LinkDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkDto value)?  $default,){
final _that = this;
switch (_that) {
case _LinkDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  Uri url,  String? description, @JsonKey(fromJson: readString)  String? category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkDto() when $default != null:
return $default(_that.id,_that.title,_that.url,_that.description,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  Uri url,  String? description, @JsonKey(fromJson: readString)  String? category)  $default,) {final _that = this;
switch (_that) {
case _LinkDto():
return $default(_that.id,_that.title,_that.url,_that.description,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  Uri url,  String? description, @JsonKey(fromJson: readString)  String? category)?  $default,) {final _that = this;
switch (_that) {
case _LinkDto() when $default != null:
return $default(_that.id,_that.title,_that.url,_that.description,_that.category);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _LinkDto extends LinkDto {
  const _LinkDto({required this.id, required this.title, required this.url, this.description, @JsonKey(fromJson: readString) this.category}): super._();
  factory _LinkDto.fromJson(Map<String, dynamic> json) => _$LinkDtoFromJson(json);

@override final  String id;
@override final  String title;
@override final  Uri url;
@override final  String? description;
@override@JsonKey(fromJson: readString) final  String? category;

/// Create a copy of LinkDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkDtoCopyWith<_LinkDto> get copyWith => __$LinkDtoCopyWithImpl<_LinkDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,url,description,category);
}

@override
String toString() {
    return 'LinkDto(id: $id, title: $title, url: $url, description: $description, category: $category)';
}


}

/// @nodoc
abstract mixin class _$LinkDtoCopyWith<$Res> implements $LinkDtoCopyWith<$Res> {
  factory _$LinkDtoCopyWith(_LinkDto value, $Res Function(_LinkDto) _then) = __$LinkDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, Uri url, String? description,@JsonKey(fromJson: readString) String? category
});




}
/// @nodoc
class __$LinkDtoCopyWithImpl<$Res>
    implements _$LinkDtoCopyWith<$Res> {
  __$LinkDtoCopyWithImpl(this._self, this._then);

  final _LinkDto _self;
  final $Res Function(_LinkDto) _then;

/// Create a copy of LinkDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? url = null,Object? description = freezed,Object? category = freezed,}) {
  return _then(_LinkDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
