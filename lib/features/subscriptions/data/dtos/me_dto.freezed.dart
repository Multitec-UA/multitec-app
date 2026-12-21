// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'me_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MeDto {

@JsonKey(readValue: _readRole, fromJson: _parseRole) MemberRole get role; int? get number;@JsonKey(name: 'first_name') String? get firstName;@JsonKey(name: 'member_until', fromJson: readDate) DateTime? get memberUntil;@JsonKey(name: 'account_active') bool get accountActive;@JsonKey(name: 'email_domain', readValue: _readEmailDomain) String? get emailDomain; String? get name;/// The server's same-origin photo path, when the member has a photo.
@JsonKey(name: 'photo', fromJson: _parsePhoto) String? get photoUrl;@JsonKey(name: 'change_photo_url', fromJson: _parseHttps) String? get changePhotoUrl;
/// Create a copy of MeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeDtoCopyWith<MeDto> get copyWith => _$MeDtoCopyWithImpl<MeDto>(this as MeDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.memberUntil, _this.memberUntil) || other.memberUntil == _this.memberUntil)&&(identical(other.accountActive, _this.accountActive) || other.accountActive == _this.accountActive)&&(identical(other.emailDomain, _this.emailDomain) || other.emailDomain == _this.emailDomain)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.changePhotoUrl, _this.changePhotoUrl) || other.changePhotoUrl == _this.changePhotoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MeDto;
  return Object.hash(runtimeType,_this.role,_this.number,_this.firstName,_this.memberUntil,_this.accountActive,_this.emailDomain,_this.name,_this.photoUrl,_this.changePhotoUrl);
}

@override
String toString() {
  final _this = this as MeDto;
  return 'MeDto(role: ${_this.role}, number: ${_this.number}, firstName: ${_this.firstName}, memberUntil: ${_this.memberUntil}, accountActive: ${_this.accountActive}, emailDomain: ${_this.emailDomain}, name: ${_this.name}, photoUrl: ${_this.photoUrl}, changePhotoUrl: ${_this.changePhotoUrl})';
}


}

/// @nodoc
abstract mixin class $MeDtoCopyWith<$Res>  {
  factory $MeDtoCopyWith(MeDto value, $Res Function(MeDto) _then) = _$MeDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _readRole, fromJson: _parseRole) MemberRole role, int? number,@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'member_until', fromJson: readDate) DateTime? memberUntil,@JsonKey(name: 'account_active') bool accountActive,@JsonKey(name: 'email_domain', readValue: _readEmailDomain) String? emailDomain, String? name,@JsonKey(name: 'photo', fromJson: _parsePhoto) String? photoUrl,@JsonKey(name: 'change_photo_url', fromJson: _parseHttps) String? changePhotoUrl
});




}
/// @nodoc
class _$MeDtoCopyWithImpl<$Res>
    implements $MeDtoCopyWith<$Res> {
  _$MeDtoCopyWithImpl(this._self, this._then);

  final MeDto _self;
  final $Res Function(MeDto) _then;

/// Create a copy of MeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? number = freezed,Object? firstName = freezed,Object? memberUntil = freezed,Object? accountActive = null,Object? emailDomain = freezed,Object? name = freezed,Object? photoUrl = freezed,Object? changePhotoUrl = freezed,}) {
  return _then(MeDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,memberUntil: freezed == memberUntil ? _self.memberUntil : memberUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,accountActive: null == accountActive ? _self.accountActive : accountActive // ignore: cast_nullable_to_non_nullable
as bool,emailDomain: freezed == emailDomain ? _self.emailDomain : emailDomain // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,changePhotoUrl: freezed == changePhotoUrl ? _self.changePhotoUrl : changePhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MeDto].
extension MeDtoPatterns on MeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeDto value)  $default,){
final _that = this;
switch (_that) {
case _MeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeDto value)?  $default,){
final _that = this;
switch (_that) {
case _MeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readRole, fromJson: _parseRole)  MemberRole role,  int? number, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'member_until', fromJson: readDate)  DateTime? memberUntil, @JsonKey(name: 'account_active')  bool accountActive, @JsonKey(name: 'email_domain', readValue: _readEmailDomain)  String? emailDomain,  String? name, @JsonKey(name: 'photo', fromJson: _parsePhoto)  String? photoUrl, @JsonKey(name: 'change_photo_url', fromJson: _parseHttps)  String? changePhotoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeDto() when $default != null:
return $default(_that.role,_that.number,_that.firstName,_that.memberUntil,_that.accountActive,_that.emailDomain,_that.name,_that.photoUrl,_that.changePhotoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readRole, fromJson: _parseRole)  MemberRole role,  int? number, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'member_until', fromJson: readDate)  DateTime? memberUntil, @JsonKey(name: 'account_active')  bool accountActive, @JsonKey(name: 'email_domain', readValue: _readEmailDomain)  String? emailDomain,  String? name, @JsonKey(name: 'photo', fromJson: _parsePhoto)  String? photoUrl, @JsonKey(name: 'change_photo_url', fromJson: _parseHttps)  String? changePhotoUrl)  $default,) {final _that = this;
switch (_that) {
case _MeDto():
return $default(_that.role,_that.number,_that.firstName,_that.memberUntil,_that.accountActive,_that.emailDomain,_that.name,_that.photoUrl,_that.changePhotoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _readRole, fromJson: _parseRole)  MemberRole role,  int? number, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'member_until', fromJson: readDate)  DateTime? memberUntil, @JsonKey(name: 'account_active')  bool accountActive, @JsonKey(name: 'email_domain', readValue: _readEmailDomain)  String? emailDomain,  String? name, @JsonKey(name: 'photo', fromJson: _parsePhoto)  String? photoUrl, @JsonKey(name: 'change_photo_url', fromJson: _parseHttps)  String? changePhotoUrl)?  $default,) {final _that = this;
switch (_that) {
case _MeDto() when $default != null:
return $default(_that.role,_that.number,_that.firstName,_that.memberUntil,_that.accountActive,_that.emailDomain,_that.name,_that.photoUrl,_that.changePhotoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MeDto extends MeDto {
  const _MeDto({@JsonKey(readValue: _readRole, fromJson: _parseRole) required this.role, this.number, @JsonKey(name: 'first_name') this.firstName, @JsonKey(name: 'member_until', fromJson: readDate) this.memberUntil, @JsonKey(name: 'account_active') this.accountActive = true, @JsonKey(name: 'email_domain', readValue: _readEmailDomain) this.emailDomain, this.name, @JsonKey(name: 'photo', fromJson: _parsePhoto) this.photoUrl, @JsonKey(name: 'change_photo_url', fromJson: _parseHttps) this.changePhotoUrl}): super._();
  factory _MeDto.fromJson(Map<String, dynamic> json) => _$MeDtoFromJson(json);

@override@JsonKey(readValue: _readRole, fromJson: _parseRole) final  MemberRole role;
@override final  int? number;
@override@JsonKey(name: 'first_name') final  String? firstName;
@override@JsonKey(name: 'member_until', fromJson: readDate) final  DateTime? memberUntil;
@override@JsonKey(name: 'account_active') final  bool accountActive;
@override@JsonKey(name: 'email_domain', readValue: _readEmailDomain) final  String? emailDomain;
@override final  String? name;
/// The server's same-origin photo path, when the member has a photo.
@override@JsonKey(name: 'photo', fromJson: _parsePhoto) final  String? photoUrl;
@override@JsonKey(name: 'change_photo_url', fromJson: _parseHttps) final  String? changePhotoUrl;

/// Create a copy of MeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeDtoCopyWith<_MeDto> get copyWith => __$MeDtoCopyWithImpl<_MeDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeDto&&(identical(other.role, role) || other.role == role)&&(identical(other.number, number) || other.number == number)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.memberUntil, memberUntil) || other.memberUntil == memberUntil)&&(identical(other.accountActive, accountActive) || other.accountActive == accountActive)&&(identical(other.emailDomain, emailDomain) || other.emailDomain == emailDomain)&&(identical(other.name, name) || other.name == name)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.changePhotoUrl, changePhotoUrl) || other.changePhotoUrl == changePhotoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,number,firstName,memberUntil,accountActive,emailDomain,name,photoUrl,changePhotoUrl);
}

@override
String toString() {
    return 'MeDto(role: $role, number: $number, firstName: $firstName, memberUntil: $memberUntil, accountActive: $accountActive, emailDomain: $emailDomain, name: $name, photoUrl: $photoUrl, changePhotoUrl: $changePhotoUrl)';
}


}

/// @nodoc
abstract mixin class _$MeDtoCopyWith<$Res> implements $MeDtoCopyWith<$Res> {
  factory _$MeDtoCopyWith(_MeDto value, $Res Function(_MeDto) _then) = __$MeDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _readRole, fromJson: _parseRole) MemberRole role, int? number,@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'member_until', fromJson: readDate) DateTime? memberUntil,@JsonKey(name: 'account_active') bool accountActive,@JsonKey(name: 'email_domain', readValue: _readEmailDomain) String? emailDomain, String? name,@JsonKey(name: 'photo', fromJson: _parsePhoto) String? photoUrl,@JsonKey(name: 'change_photo_url', fromJson: _parseHttps) String? changePhotoUrl
});




}
/// @nodoc
class __$MeDtoCopyWithImpl<$Res>
    implements _$MeDtoCopyWith<$Res> {
  __$MeDtoCopyWithImpl(this._self, this._then);

  final _MeDto _self;
  final $Res Function(_MeDto) _then;

/// Create a copy of MeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? number = freezed,Object? firstName = freezed,Object? memberUntil = freezed,Object? accountActive = null,Object? emailDomain = freezed,Object? name = freezed,Object? photoUrl = freezed,Object? changePhotoUrl = freezed,}) {
  return _then(_MeDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,memberUntil: freezed == memberUntil ? _self.memberUntil : memberUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,accountActive: null == accountActive ? _self.accountActive : accountActive // ignore: cast_nullable_to_non_nullable
as bool,emailDomain: freezed == emailDomain ? _self.emailDomain : emailDomain // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,changePhotoUrl: freezed == changePhotoUrl ? _self.changePhotoUrl : changePhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
