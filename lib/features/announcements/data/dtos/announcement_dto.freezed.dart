// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'announcement_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AnnouncementDto {

 String get id; String get title;@JsonKey(name: 'published_at') DateTime get publishedAt; String get summary;@JsonKey(fromJson: readUri) Uri? get url;@JsonKey(name: 'board_only') bool get boardOnly;
/// Create a copy of AnnouncementDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementDtoCopyWith<AnnouncementDto> get copyWith => _$AnnouncementDtoCopyWithImpl<AnnouncementDto>(this as AnnouncementDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AnnouncementDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.boardOnly, _this.boardOnly) || other.boardOnly == _this.boardOnly));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AnnouncementDto;
  return Object.hash(runtimeType,_this.id,_this.title,_this.publishedAt,_this.summary,_this.url,_this.boardOnly);
}

@override
String toString() {
  final _this = this as AnnouncementDto;
  return 'AnnouncementDto(id: ${_this.id}, title: ${_this.title}, publishedAt: ${_this.publishedAt}, summary: ${_this.summary}, url: ${_this.url}, boardOnly: ${_this.boardOnly})';
}


}

/// @nodoc
abstract mixin class $AnnouncementDtoCopyWith<$Res>  {
  factory $AnnouncementDtoCopyWith(AnnouncementDto value, $Res Function(AnnouncementDto) _then) = _$AnnouncementDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title,@JsonKey(name: 'published_at') DateTime publishedAt, String summary,@JsonKey(fromJson: readUri) Uri? url,@JsonKey(name: 'board_only') bool boardOnly
});




}
/// @nodoc
class _$AnnouncementDtoCopyWithImpl<$Res>
    implements $AnnouncementDtoCopyWith<$Res> {
  _$AnnouncementDtoCopyWithImpl(this._self, this._then);

  final AnnouncementDto _self;
  final $Res Function(AnnouncementDto) _then;

/// Create a copy of AnnouncementDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? publishedAt = null,Object? summary = null,Object? url = freezed,Object? boardOnly = null,}) {
  return _then(AnnouncementDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri?,boardOnly: null == boardOnly ? _self.boardOnly : boardOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AnnouncementDto].
extension AnnouncementDtoPatterns on AnnouncementDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementDto value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementDto value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'published_at')  DateTime publishedAt,  String summary, @JsonKey(fromJson: readUri)  Uri? url, @JsonKey(name: 'board_only')  bool boardOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementDto() when $default != null:
return $default(_that.id,_that.title,_that.publishedAt,_that.summary,_that.url,_that.boardOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'published_at')  DateTime publishedAt,  String summary, @JsonKey(fromJson: readUri)  Uri? url, @JsonKey(name: 'board_only')  bool boardOnly)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementDto():
return $default(_that.id,_that.title,_that.publishedAt,_that.summary,_that.url,_that.boardOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title, @JsonKey(name: 'published_at')  DateTime publishedAt,  String summary, @JsonKey(fromJson: readUri)  Uri? url, @JsonKey(name: 'board_only')  bool boardOnly)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementDto() when $default != null:
return $default(_that.id,_that.title,_that.publishedAt,_that.summary,_that.url,_that.boardOnly);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AnnouncementDto extends AnnouncementDto {
  const _AnnouncementDto({required this.id, required this.title, @JsonKey(name: 'published_at') required this.publishedAt, this.summary = '', @JsonKey(fromJson: readUri) this.url, @JsonKey(name: 'board_only') this.boardOnly = false}): super._();
  factory _AnnouncementDto.fromJson(Map<String, dynamic> json) => _$AnnouncementDtoFromJson(json);

@override final  String id;
@override final  String title;
@override@JsonKey(name: 'published_at') final  DateTime publishedAt;
@override@JsonKey() final  String summary;
@override@JsonKey(fromJson: readUri) final  Uri? url;
@override@JsonKey(name: 'board_only') final  bool boardOnly;

/// Create a copy of AnnouncementDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementDtoCopyWith<_AnnouncementDto> get copyWith => __$AnnouncementDtoCopyWithImpl<_AnnouncementDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.url, url) || other.url == url)&&(identical(other.boardOnly, boardOnly) || other.boardOnly == boardOnly));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,publishedAt,summary,url,boardOnly);
}

@override
String toString() {
    return 'AnnouncementDto(id: $id, title: $title, publishedAt: $publishedAt, summary: $summary, url: $url, boardOnly: $boardOnly)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementDtoCopyWith<$Res> implements $AnnouncementDtoCopyWith<$Res> {
  factory _$AnnouncementDtoCopyWith(_AnnouncementDto value, $Res Function(_AnnouncementDto) _then) = __$AnnouncementDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title,@JsonKey(name: 'published_at') DateTime publishedAt, String summary,@JsonKey(fromJson: readUri) Uri? url,@JsonKey(name: 'board_only') bool boardOnly
});




}
/// @nodoc
class __$AnnouncementDtoCopyWithImpl<$Res>
    implements _$AnnouncementDtoCopyWith<$Res> {
  __$AnnouncementDtoCopyWithImpl(this._self, this._then);

  final _AnnouncementDto _self;
  final $Res Function(_AnnouncementDto) _then;

/// Create a copy of AnnouncementDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? publishedAt = null,Object? summary = null,Object? url = freezed,Object? boardOnly = null,}) {
  return _then(_AnnouncementDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri?,boardOnly: null == boardOnly ? _self.boardOnly : boardOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
