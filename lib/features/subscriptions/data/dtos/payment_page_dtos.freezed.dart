// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_page_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PageUrlDto {

@JsonKey(fromJson: readString) String? get url;
/// Create a copy of PageUrlDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PageUrlDtoCopyWith<PageUrlDto> get copyWith => _$PageUrlDtoCopyWithImpl<PageUrlDto>(this as PageUrlDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PageUrlDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PageUrlDto&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PageUrlDto;
  return Object.hash(runtimeType,_this.url);
}

@override
String toString() {
  final _this = this as PageUrlDto;
  return 'PageUrlDto(url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $PageUrlDtoCopyWith<$Res>  {
  factory $PageUrlDtoCopyWith(PageUrlDto value, $Res Function(PageUrlDto) _then) = _$PageUrlDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: readString) String? url
});




}
/// @nodoc
class _$PageUrlDtoCopyWithImpl<$Res>
    implements $PageUrlDtoCopyWith<$Res> {
  _$PageUrlDtoCopyWithImpl(this._self, this._then);

  final PageUrlDto _self;
  final $Res Function(PageUrlDto) _then;

/// Create a copy of PageUrlDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = freezed,}) {
  return _then(PageUrlDto(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PageUrlDto].
extension PageUrlDtoPatterns on PageUrlDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PageUrlDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PageUrlDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PageUrlDto value)  $default,){
final _that = this;
switch (_that) {
case _PageUrlDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PageUrlDto value)?  $default,){
final _that = this;
switch (_that) {
case _PageUrlDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PageUrlDto() when $default != null:
return $default(_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? url)  $default,) {final _that = this;
switch (_that) {
case _PageUrlDto():
return $default(_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: readString)  String? url)?  $default,) {final _that = this;
switch (_that) {
case _PageUrlDto() when $default != null:
return $default(_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PageUrlDto extends PageUrlDto {
  const _PageUrlDto({@JsonKey(fromJson: readString) this.url}): super._();
  factory _PageUrlDto.fromJson(Map<String, dynamic> json) => _$PageUrlDtoFromJson(json);

@override@JsonKey(fromJson: readString) final  String? url;

/// Create a copy of PageUrlDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PageUrlDtoCopyWith<_PageUrlDto> get copyWith => __$PageUrlDtoCopyWithImpl<_PageUrlDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PageUrlDto&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url);
}

@override
String toString() {
    return 'PageUrlDto(url: $url)';
}


}

/// @nodoc
abstract mixin class _$PageUrlDtoCopyWith<$Res> implements $PageUrlDtoCopyWith<$Res> {
  factory _$PageUrlDtoCopyWith(_PageUrlDto value, $Res Function(_PageUrlDto) _then) = __$PageUrlDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: readString) String? url
});




}
/// @nodoc
class __$PageUrlDtoCopyWithImpl<$Res>
    implements _$PageUrlDtoCopyWith<$Res> {
  __$PageUrlDtoCopyWithImpl(this._self, this._then);

  final _PageUrlDto _self;
  final $Res Function(_PageUrlDto) _then;

/// Create a copy of PageUrlDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = freezed,}) {
  return _then(_PageUrlDto(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RedirectDto {

@JsonKey(fromJson: readString) String? get action;@JsonKey(fromJson: readString) String? get url;
/// Create a copy of RedirectDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedirectDtoCopyWith<RedirectDto> get copyWith => _$RedirectDtoCopyWithImpl<RedirectDto>(this as RedirectDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RedirectDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RedirectDto&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RedirectDto;
  return Object.hash(runtimeType,_this.action,_this.url);
}

@override
String toString() {
  final _this = this as RedirectDto;
  return 'RedirectDto(action: ${_this.action}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $RedirectDtoCopyWith<$Res>  {
  factory $RedirectDtoCopyWith(RedirectDto value, $Res Function(RedirectDto) _then) = _$RedirectDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: readString) String? action,@JsonKey(fromJson: readString) String? url
});




}
/// @nodoc
class _$RedirectDtoCopyWithImpl<$Res>
    implements $RedirectDtoCopyWith<$Res> {
  _$RedirectDtoCopyWithImpl(this._self, this._then);

  final RedirectDto _self;
  final $Res Function(RedirectDto) _then;

/// Create a copy of RedirectDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? action = freezed,Object? url = freezed,}) {
  return _then(RedirectDto(
action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RedirectDto].
extension RedirectDtoPatterns on RedirectDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RedirectDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RedirectDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RedirectDto value)  $default,){
final _that = this;
switch (_that) {
case _RedirectDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RedirectDto value)?  $default,){
final _that = this;
switch (_that) {
case _RedirectDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? action, @JsonKey(fromJson: readString)  String? url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RedirectDto() when $default != null:
return $default(_that.action,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? action, @JsonKey(fromJson: readString)  String? url)  $default,) {final _that = this;
switch (_that) {
case _RedirectDto():
return $default(_that.action,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: readString)  String? action, @JsonKey(fromJson: readString)  String? url)?  $default,) {final _that = this;
switch (_that) {
case _RedirectDto() when $default != null:
return $default(_that.action,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _RedirectDto extends RedirectDto {
  const _RedirectDto({@JsonKey(fromJson: readString) this.action, @JsonKey(fromJson: readString) this.url}): super._();
  factory _RedirectDto.fromJson(Map<String, dynamic> json) => _$RedirectDtoFromJson(json);

@override@JsonKey(fromJson: readString) final  String? action;
@override@JsonKey(fromJson: readString) final  String? url;

/// Create a copy of RedirectDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedirectDtoCopyWith<_RedirectDto> get copyWith => __$RedirectDtoCopyWithImpl<_RedirectDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RedirectDto&&(identical(other.action, action) || other.action == action)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,action,url);
}

@override
String toString() {
    return 'RedirectDto(action: $action, url: $url)';
}


}

/// @nodoc
abstract mixin class _$RedirectDtoCopyWith<$Res> implements $RedirectDtoCopyWith<$Res> {
  factory _$RedirectDtoCopyWith(_RedirectDto value, $Res Function(_RedirectDto) _then) = __$RedirectDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: readString) String? action,@JsonKey(fromJson: readString) String? url
});




}
/// @nodoc
class __$RedirectDtoCopyWithImpl<$Res>
    implements _$RedirectDtoCopyWith<$Res> {
  __$RedirectDtoCopyWithImpl(this._self, this._then);

  final _RedirectDto _self;
  final $Res Function(_RedirectDto) _then;

/// Create a copy of RedirectDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? action = freezed,Object? url = freezed,}) {
  return _then(_RedirectDto(
action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CheckoutDto {

@JsonKey(name: 'checkout_url', fromJson: readString) String? get checkoutUrl;
/// Create a copy of CheckoutDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutDtoCopyWith<CheckoutDto> get copyWith => _$CheckoutDtoCopyWithImpl<CheckoutDto>(this as CheckoutDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckoutDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutDto&&(identical(other.checkoutUrl, _this.checkoutUrl) || other.checkoutUrl == _this.checkoutUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckoutDto;
  return Object.hash(runtimeType,_this.checkoutUrl);
}

@override
String toString() {
  final _this = this as CheckoutDto;
  return 'CheckoutDto(checkoutUrl: ${_this.checkoutUrl})';
}


}

/// @nodoc
abstract mixin class $CheckoutDtoCopyWith<$Res>  {
  factory $CheckoutDtoCopyWith(CheckoutDto value, $Res Function(CheckoutDto) _then) = _$CheckoutDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'checkout_url', fromJson: readString) String? checkoutUrl
});




}
/// @nodoc
class _$CheckoutDtoCopyWithImpl<$Res>
    implements $CheckoutDtoCopyWith<$Res> {
  _$CheckoutDtoCopyWithImpl(this._self, this._then);

  final CheckoutDto _self;
  final $Res Function(CheckoutDto) _then;

/// Create a copy of CheckoutDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? checkoutUrl = freezed,}) {
  return _then(CheckoutDto(
checkoutUrl: freezed == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutDto].
extension CheckoutDtoPatterns on CheckoutDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'checkout_url', fromJson: readString)  String? checkoutUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutDto() when $default != null:
return $default(_that.checkoutUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'checkout_url', fromJson: readString)  String? checkoutUrl)  $default,) {final _that = this;
switch (_that) {
case _CheckoutDto():
return $default(_that.checkoutUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'checkout_url', fromJson: readString)  String? checkoutUrl)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutDto() when $default != null:
return $default(_that.checkoutUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CheckoutDto extends CheckoutDto {
  const _CheckoutDto({@JsonKey(name: 'checkout_url', fromJson: readString) this.checkoutUrl}): super._();
  factory _CheckoutDto.fromJson(Map<String, dynamic> json) => _$CheckoutDtoFromJson(json);

@override@JsonKey(name: 'checkout_url', fromJson: readString) final  String? checkoutUrl;

/// Create a copy of CheckoutDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutDtoCopyWith<_CheckoutDto> get copyWith => __$CheckoutDtoCopyWithImpl<_CheckoutDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutDto&&(identical(other.checkoutUrl, checkoutUrl) || other.checkoutUrl == checkoutUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,checkoutUrl);
}

@override
String toString() {
    return 'CheckoutDto(checkoutUrl: $checkoutUrl)';
}


}

/// @nodoc
abstract mixin class _$CheckoutDtoCopyWith<$Res> implements $CheckoutDtoCopyWith<$Res> {
  factory _$CheckoutDtoCopyWith(_CheckoutDto value, $Res Function(_CheckoutDto) _then) = __$CheckoutDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'checkout_url', fromJson: readString) String? checkoutUrl
});




}
/// @nodoc
class __$CheckoutDtoCopyWithImpl<$Res>
    implements _$CheckoutDtoCopyWith<$Res> {
  __$CheckoutDtoCopyWithImpl(this._self, this._then);

  final _CheckoutDto _self;
  final $Res Function(_CheckoutDto) _then;

/// Create a copy of CheckoutDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? checkoutUrl = freezed,}) {
  return _then(_CheckoutDto(
checkoutUrl: freezed == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
