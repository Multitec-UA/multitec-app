// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quick_link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QuickLink {

 String get id; String get title; Uri get url; QuickLinkCategory get category; String? get description;
/// Create a copy of QuickLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuickLinkCopyWith<QuickLink> get copyWith => _$QuickLinkCopyWithImpl<QuickLink>(this as QuickLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QuickLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickLink&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.description, _this.description) || other.description == _this.description));
}


@override
int get hashCode {
  final _this = this as QuickLink;
  return Object.hash(runtimeType,_this.id,_this.title,_this.url,_this.category,_this.description);
}

@override
String toString() {
  final _this = this as QuickLink;
  return 'QuickLink(id: ${_this.id}, title: ${_this.title}, url: ${_this.url}, category: ${_this.category}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $QuickLinkCopyWith<$Res>  {
  factory $QuickLinkCopyWith(QuickLink value, $Res Function(QuickLink) _then) = _$QuickLinkCopyWithImpl;
@useResult
$Res call({
 String id, String title, Uri url, QuickLinkCategory category, String? description
});




}
/// @nodoc
class _$QuickLinkCopyWithImpl<$Res>
    implements $QuickLinkCopyWith<$Res> {
  _$QuickLinkCopyWithImpl(this._self, this._then);

  final QuickLink _self;
  final $Res Function(QuickLink) _then;

/// Create a copy of QuickLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? url = null,Object? category = null,Object? description = freezed,}) {
  return _then(QuickLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as QuickLinkCategory,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [QuickLink].
extension QuickLinkPatterns on QuickLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuickLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuickLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuickLink value)  $default,){
final _that = this;
switch (_that) {
case _QuickLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuickLink value)?  $default,){
final _that = this;
switch (_that) {
case _QuickLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  Uri url,  QuickLinkCategory category,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuickLink() when $default != null:
return $default(_that.id,_that.title,_that.url,_that.category,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  Uri url,  QuickLinkCategory category,  String? description)  $default,) {final _that = this;
switch (_that) {
case _QuickLink():
return $default(_that.id,_that.title,_that.url,_that.category,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  Uri url,  QuickLinkCategory category,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _QuickLink() when $default != null:
return $default(_that.id,_that.title,_that.url,_that.category,_that.description);case _:
  return null;

}
}

}

/// @nodoc


class _QuickLink implements QuickLink {
  const _QuickLink({required this.id, required this.title, required this.url, required this.category, this.description});
  

@override final  String id;
@override final  String title;
@override final  Uri url;
@override final  QuickLinkCategory category;
@override final  String? description;

/// Create a copy of QuickLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuickLinkCopyWith<_QuickLink> get copyWith => __$QuickLinkCopyWithImpl<_QuickLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuickLink&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.category, category) || other.category == category)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,url,category,description);
}

@override
String toString() {
    return 'QuickLink(id: $id, title: $title, url: $url, category: $category, description: $description)';
}


}

/// @nodoc
abstract mixin class _$QuickLinkCopyWith<$Res> implements $QuickLinkCopyWith<$Res> {
  factory _$QuickLinkCopyWith(_QuickLink value, $Res Function(_QuickLink) _then) = __$QuickLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, Uri url, QuickLinkCategory category, String? description
});




}
/// @nodoc
class __$QuickLinkCopyWithImpl<$Res>
    implements _$QuickLinkCopyWith<$Res> {
  __$QuickLinkCopyWithImpl(this._self, this._then);

  final _QuickLink _self;
  final $Res Function(_QuickLink) _then;

/// Create a copy of QuickLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? url = null,Object? category = null,Object? description = freezed,}) {
  return _then(_QuickLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as QuickLinkCategory,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
