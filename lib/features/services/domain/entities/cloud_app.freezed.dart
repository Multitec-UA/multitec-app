// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cloud_app.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CloudApp {

 String get name; Uri get url; CloudAppStatus get status; double get quotaUsed;
/// Create a copy of CloudApp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CloudAppCopyWith<CloudApp> get copyWith => _$CloudAppCopyWithImpl<CloudApp>(this as CloudApp, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CloudApp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CloudApp&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quotaUsed, _this.quotaUsed) || other.quotaUsed == _this.quotaUsed));
}


@override
int get hashCode {
  final _this = this as CloudApp;
  return Object.hash(runtimeType,_this.name,_this.url,_this.status,_this.quotaUsed);
}

@override
String toString() {
  final _this = this as CloudApp;
  return 'CloudApp(name: ${_this.name}, url: ${_this.url}, status: ${_this.status}, quotaUsed: ${_this.quotaUsed})';
}


}

/// @nodoc
abstract mixin class $CloudAppCopyWith<$Res>  {
  factory $CloudAppCopyWith(CloudApp value, $Res Function(CloudApp) _then) = _$CloudAppCopyWithImpl;
@useResult
$Res call({
 String name, Uri url, CloudAppStatus status, double quotaUsed
});




}
/// @nodoc
class _$CloudAppCopyWithImpl<$Res>
    implements $CloudAppCopyWith<$Res> {
  _$CloudAppCopyWithImpl(this._self, this._then);

  final CloudApp _self;
  final $Res Function(CloudApp) _then;

/// Create a copy of CloudApp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? url = null,Object? status = null,Object? quotaUsed = null,}) {
  return _then(CloudApp(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CloudAppStatus,quotaUsed: null == quotaUsed ? _self.quotaUsed : quotaUsed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CloudApp].
extension CloudAppPatterns on CloudApp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CloudApp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CloudApp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CloudApp value)  $default,){
final _that = this;
switch (_that) {
case _CloudApp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CloudApp value)?  $default,){
final _that = this;
switch (_that) {
case _CloudApp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  Uri url,  CloudAppStatus status,  double quotaUsed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CloudApp() when $default != null:
return $default(_that.name,_that.url,_that.status,_that.quotaUsed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  Uri url,  CloudAppStatus status,  double quotaUsed)  $default,) {final _that = this;
switch (_that) {
case _CloudApp():
return $default(_that.name,_that.url,_that.status,_that.quotaUsed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  Uri url,  CloudAppStatus status,  double quotaUsed)?  $default,) {final _that = this;
switch (_that) {
case _CloudApp() when $default != null:
return $default(_that.name,_that.url,_that.status,_that.quotaUsed);case _:
  return null;

}
}

}

/// @nodoc


class _CloudApp implements CloudApp {
  const _CloudApp({required this.name, required this.url, required this.status, this.quotaUsed = 0});
  

@override final  String name;
@override final  Uri url;
@override final  CloudAppStatus status;
@override@JsonKey() final  double quotaUsed;

/// Create a copy of CloudApp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CloudAppCopyWith<_CloudApp> get copyWith => __$CloudAppCopyWithImpl<_CloudApp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CloudApp&&(identical(other.name, name) || other.name == name)&&(identical(other.url, url) || other.url == url)&&(identical(other.status, status) || other.status == status)&&(identical(other.quotaUsed, quotaUsed) || other.quotaUsed == quotaUsed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,url,status,quotaUsed);
}

@override
String toString() {
    return 'CloudApp(name: $name, url: $url, status: $status, quotaUsed: $quotaUsed)';
}


}

/// @nodoc
abstract mixin class _$CloudAppCopyWith<$Res> implements $CloudAppCopyWith<$Res> {
  factory _$CloudAppCopyWith(_CloudApp value, $Res Function(_CloudApp) _then) = __$CloudAppCopyWithImpl;
@override @useResult
$Res call({
 String name, Uri url, CloudAppStatus status, double quotaUsed
});




}
/// @nodoc
class __$CloudAppCopyWithImpl<$Res>
    implements _$CloudAppCopyWith<$Res> {
  __$CloudAppCopyWithImpl(this._self, this._then);

  final _CloudApp _self;
  final $Res Function(_CloudApp) _then;

/// Create a copy of CloudApp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? url = null,Object? status = null,Object? quotaUsed = null,}) {
  return _then(_CloudApp(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CloudAppStatus,quotaUsed: null == quotaUsed ? _self.quotaUsed : quotaUsed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
