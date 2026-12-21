// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'services_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MinecraftDto {

 bool get online;@JsonKey(name: 'players_online', fromJson: readIntOrZero) int get playersOnline;@JsonKey(name: 'players_max', fromJson: readIntOrZero) int get playersMax; String get version;@JsonKey(name: 'access_until', fromJson: readDate) DateTime? get accessUntil;@JsonKey(name: 'max_ips', fromJson: _readMaxIps) int get maxIps;@JsonKey(fromJson: _readAddresses) List<AllowedIpDto> get addresses;/// Not sent by the server (the screen then assumes it is); only the demo
/// knows.
@JsonKey(includeFromJson: false) bool get currentIpAllowed;
/// Create a copy of MinecraftDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MinecraftDtoCopyWith<MinecraftDto> get copyWith => _$MinecraftDtoCopyWithImpl<MinecraftDto>(this as MinecraftDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MinecraftDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MinecraftDto&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.playersOnline, _this.playersOnline) || other.playersOnline == _this.playersOnline)&&(identical(other.playersMax, _this.playersMax) || other.playersMax == _this.playersMax)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.accessUntil, _this.accessUntil) || other.accessUntil == _this.accessUntil)&&(identical(other.maxIps, _this.maxIps) || other.maxIps == _this.maxIps)&&const DeepCollectionEquality().equals(other.addresses, _this.addresses)&&(identical(other.currentIpAllowed, _this.currentIpAllowed) || other.currentIpAllowed == _this.currentIpAllowed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MinecraftDto;
  return Object.hash(runtimeType,_this.online,_this.playersOnline,_this.playersMax,_this.version,_this.accessUntil,_this.maxIps,const DeepCollectionEquality().hash(_this.addresses),_this.currentIpAllowed);
}

@override
String toString() {
  final _this = this as MinecraftDto;
  return 'MinecraftDto(online: ${_this.online}, playersOnline: ${_this.playersOnline}, playersMax: ${_this.playersMax}, version: ${_this.version}, accessUntil: ${_this.accessUntil}, maxIps: ${_this.maxIps}, addresses: ${_this.addresses}, currentIpAllowed: ${_this.currentIpAllowed})';
}


}

/// @nodoc
abstract mixin class $MinecraftDtoCopyWith<$Res>  {
  factory $MinecraftDtoCopyWith(MinecraftDto value, $Res Function(MinecraftDto) _then) = _$MinecraftDtoCopyWithImpl;
@useResult
$Res call({
 bool online,@JsonKey(name: 'players_online', fromJson: readIntOrZero) int playersOnline,@JsonKey(name: 'players_max', fromJson: readIntOrZero) int playersMax, String version,@JsonKey(name: 'access_until', fromJson: readDate) DateTime? accessUntil,@JsonKey(name: 'max_ips', fromJson: _readMaxIps) int maxIps,@JsonKey(fromJson: _readAddresses) List<AllowedIpDto> addresses,@JsonKey(includeFromJson: false) bool currentIpAllowed
});




}
/// @nodoc
class _$MinecraftDtoCopyWithImpl<$Res>
    implements $MinecraftDtoCopyWith<$Res> {
  _$MinecraftDtoCopyWithImpl(this._self, this._then);

  final MinecraftDto _self;
  final $Res Function(MinecraftDto) _then;

/// Create a copy of MinecraftDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? online = null,Object? playersOnline = null,Object? playersMax = null,Object? version = null,Object? accessUntil = freezed,Object? maxIps = null,Object? addresses = null,Object? currentIpAllowed = null,}) {
  return _then(MinecraftDto(
online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,playersOnline: null == playersOnline ? _self.playersOnline : playersOnline // ignore: cast_nullable_to_non_nullable
as int,playersMax: null == playersMax ? _self.playersMax : playersMax // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,maxIps: null == maxIps ? _self.maxIps : maxIps // ignore: cast_nullable_to_non_nullable
as int,addresses: null == addresses ? _self.addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<AllowedIpDto>,currentIpAllowed: null == currentIpAllowed ? _self.currentIpAllowed : currentIpAllowed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MinecraftDto].
extension MinecraftDtoPatterns on MinecraftDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MinecraftDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MinecraftDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MinecraftDto value)  $default,){
final _that = this;
switch (_that) {
case _MinecraftDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MinecraftDto value)?  $default,){
final _that = this;
switch (_that) {
case _MinecraftDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool online, @JsonKey(name: 'players_online', fromJson: readIntOrZero)  int playersOnline, @JsonKey(name: 'players_max', fromJson: readIntOrZero)  int playersMax,  String version, @JsonKey(name: 'access_until', fromJson: readDate)  DateTime? accessUntil, @JsonKey(name: 'max_ips', fromJson: _readMaxIps)  int maxIps, @JsonKey(fromJson: _readAddresses)  List<AllowedIpDto> addresses, @JsonKey(includeFromJson: false)  bool currentIpAllowed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MinecraftDto() when $default != null:
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.accessUntil,_that.maxIps,_that.addresses,_that.currentIpAllowed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool online, @JsonKey(name: 'players_online', fromJson: readIntOrZero)  int playersOnline, @JsonKey(name: 'players_max', fromJson: readIntOrZero)  int playersMax,  String version, @JsonKey(name: 'access_until', fromJson: readDate)  DateTime? accessUntil, @JsonKey(name: 'max_ips', fromJson: _readMaxIps)  int maxIps, @JsonKey(fromJson: _readAddresses)  List<AllowedIpDto> addresses, @JsonKey(includeFromJson: false)  bool currentIpAllowed)  $default,) {final _that = this;
switch (_that) {
case _MinecraftDto():
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.accessUntil,_that.maxIps,_that.addresses,_that.currentIpAllowed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool online, @JsonKey(name: 'players_online', fromJson: readIntOrZero)  int playersOnline, @JsonKey(name: 'players_max', fromJson: readIntOrZero)  int playersMax,  String version, @JsonKey(name: 'access_until', fromJson: readDate)  DateTime? accessUntil, @JsonKey(name: 'max_ips', fromJson: _readMaxIps)  int maxIps, @JsonKey(fromJson: _readAddresses)  List<AllowedIpDto> addresses, @JsonKey(includeFromJson: false)  bool currentIpAllowed)?  $default,) {final _that = this;
switch (_that) {
case _MinecraftDto() when $default != null:
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.accessUntil,_that.maxIps,_that.addresses,_that.currentIpAllowed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MinecraftDto extends MinecraftDto {
  const _MinecraftDto({this.online = false, @JsonKey(name: 'players_online', fromJson: readIntOrZero) this.playersOnline = 0, @JsonKey(name: 'players_max', fromJson: readIntOrZero) this.playersMax = 0, this.version = '', @JsonKey(name: 'access_until', fromJson: readDate) this.accessUntil, @JsonKey(name: 'max_ips', fromJson: _readMaxIps) this.maxIps = 10, @JsonKey(fromJson: _readAddresses)  List<AllowedIpDto> addresses = const <AllowedIpDto>[], @JsonKey(includeFromJson: false) this.currentIpAllowed = true}): _addresses = addresses,super._();
  factory _MinecraftDto.fromJson(Map<String, dynamic> json) => _$MinecraftDtoFromJson(json);

@override@JsonKey() final  bool online;
@override@JsonKey(name: 'players_online', fromJson: readIntOrZero) final  int playersOnline;
@override@JsonKey(name: 'players_max', fromJson: readIntOrZero) final  int playersMax;
@override@JsonKey() final  String version;
@override@JsonKey(name: 'access_until', fromJson: readDate) final  DateTime? accessUntil;
@override@JsonKey(name: 'max_ips', fromJson: _readMaxIps) final  int maxIps;
 final  List<AllowedIpDto> _addresses;
@override@JsonKey(fromJson: _readAddresses) List<AllowedIpDto> get addresses {
  if (_addresses is EqualUnmodifiableListView) return _addresses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addresses);
}

/// Not sent by the server (the screen then assumes it is); only the demo
/// knows.
@override@JsonKey(includeFromJson: false) final  bool currentIpAllowed;

/// Create a copy of MinecraftDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MinecraftDtoCopyWith<_MinecraftDto> get copyWith => __$MinecraftDtoCopyWithImpl<_MinecraftDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MinecraftDto&&(identical(other.online, online) || other.online == online)&&(identical(other.playersOnline, playersOnline) || other.playersOnline == playersOnline)&&(identical(other.playersMax, playersMax) || other.playersMax == playersMax)&&(identical(other.version, version) || other.version == version)&&(identical(other.accessUntil, accessUntil) || other.accessUntil == accessUntil)&&(identical(other.maxIps, maxIps) || other.maxIps == maxIps)&&const DeepCollectionEquality().equals(other.addresses, _addresses)&&(identical(other.currentIpAllowed, currentIpAllowed) || other.currentIpAllowed == currentIpAllowed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,online,playersOnline,playersMax,version,accessUntil,maxIps,const DeepCollectionEquality().hash(_addresses),currentIpAllowed);
}

@override
String toString() {
    return 'MinecraftDto(online: $online, playersOnline: $playersOnline, playersMax: $playersMax, version: $version, accessUntil: $accessUntil, maxIps: $maxIps, addresses: $addresses, currentIpAllowed: $currentIpAllowed)';
}


}

/// @nodoc
abstract mixin class _$MinecraftDtoCopyWith<$Res> implements $MinecraftDtoCopyWith<$Res> {
  factory _$MinecraftDtoCopyWith(_MinecraftDto value, $Res Function(_MinecraftDto) _then) = __$MinecraftDtoCopyWithImpl;
@override @useResult
$Res call({
 bool online,@JsonKey(name: 'players_online', fromJson: readIntOrZero) int playersOnline,@JsonKey(name: 'players_max', fromJson: readIntOrZero) int playersMax, String version,@JsonKey(name: 'access_until', fromJson: readDate) DateTime? accessUntil,@JsonKey(name: 'max_ips', fromJson: _readMaxIps) int maxIps,@JsonKey(fromJson: _readAddresses) List<AllowedIpDto> addresses,@JsonKey(includeFromJson: false) bool currentIpAllowed
});




}
/// @nodoc
class __$MinecraftDtoCopyWithImpl<$Res>
    implements _$MinecraftDtoCopyWith<$Res> {
  __$MinecraftDtoCopyWithImpl(this._self, this._then);

  final _MinecraftDto _self;
  final $Res Function(_MinecraftDto) _then;

/// Create a copy of MinecraftDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? online = null,Object? playersOnline = null,Object? playersMax = null,Object? version = null,Object? accessUntil = freezed,Object? maxIps = null,Object? addresses = null,Object? currentIpAllowed = null,}) {
  return _then(_MinecraftDto(
online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,playersOnline: null == playersOnline ? _self.playersOnline : playersOnline // ignore: cast_nullable_to_non_nullable
as int,playersMax: null == playersMax ? _self.playersMax : playersMax // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,maxIps: null == maxIps ? _self.maxIps : maxIps // ignore: cast_nullable_to_non_nullable
as int,addresses: null == addresses ? _self._addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<AllowedIpDto>,currentIpAllowed: null == currentIpAllowed ? _self.currentIpAllowed : currentIpAllowed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AllowedIpDto {

 String get id; String get label;@JsonKey(name: 'masked_ip') String get maskedIp;@JsonKey(name: 'added_at', fromJson: readDate) DateTime? get addedAt;
/// Create a copy of AllowedIpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllowedIpDtoCopyWith<AllowedIpDto> get copyWith => _$AllowedIpDtoCopyWithImpl<AllowedIpDto>(this as AllowedIpDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AllowedIpDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllowedIpDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.maskedIp, _this.maskedIp) || other.maskedIp == _this.maskedIp)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AllowedIpDto;
  return Object.hash(runtimeType,_this.id,_this.label,_this.maskedIp,_this.addedAt);
}

@override
String toString() {
  final _this = this as AllowedIpDto;
  return 'AllowedIpDto(id: ${_this.id}, label: ${_this.label}, maskedIp: ${_this.maskedIp}, addedAt: ${_this.addedAt})';
}


}

/// @nodoc
abstract mixin class $AllowedIpDtoCopyWith<$Res>  {
  factory $AllowedIpDtoCopyWith(AllowedIpDto value, $Res Function(AllowedIpDto) _then) = _$AllowedIpDtoCopyWithImpl;
@useResult
$Res call({
 String id, String label,@JsonKey(name: 'masked_ip') String maskedIp,@JsonKey(name: 'added_at', fromJson: readDate) DateTime? addedAt
});




}
/// @nodoc
class _$AllowedIpDtoCopyWithImpl<$Res>
    implements $AllowedIpDtoCopyWith<$Res> {
  _$AllowedIpDtoCopyWithImpl(this._self, this._then);

  final AllowedIpDto _self;
  final $Res Function(AllowedIpDto) _then;

/// Create a copy of AllowedIpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? maskedIp = null,Object? addedAt = freezed,}) {
  return _then(AllowedIpDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,maskedIp: null == maskedIp ? _self.maskedIp : maskedIp // ignore: cast_nullable_to_non_nullable
as String,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AllowedIpDto].
extension AllowedIpDtoPatterns on AllowedIpDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AllowedIpDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AllowedIpDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AllowedIpDto value)  $default,){
final _that = this;
switch (_that) {
case _AllowedIpDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AllowedIpDto value)?  $default,){
final _that = this;
switch (_that) {
case _AllowedIpDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label, @JsonKey(name: 'masked_ip')  String maskedIp, @JsonKey(name: 'added_at', fromJson: readDate)  DateTime? addedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllowedIpDto() when $default != null:
return $default(_that.id,_that.label,_that.maskedIp,_that.addedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label, @JsonKey(name: 'masked_ip')  String maskedIp, @JsonKey(name: 'added_at', fromJson: readDate)  DateTime? addedAt)  $default,) {final _that = this;
switch (_that) {
case _AllowedIpDto():
return $default(_that.id,_that.label,_that.maskedIp,_that.addedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label, @JsonKey(name: 'masked_ip')  String maskedIp, @JsonKey(name: 'added_at', fromJson: readDate)  DateTime? addedAt)?  $default,) {final _that = this;
switch (_that) {
case _AllowedIpDto() when $default != null:
return $default(_that.id,_that.label,_that.maskedIp,_that.addedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AllowedIpDto extends AllowedIpDto {
  const _AllowedIpDto({this.id = '', this.label = '', @JsonKey(name: 'masked_ip') this.maskedIp = '', @JsonKey(name: 'added_at', fromJson: readDate) this.addedAt}): super._();
  factory _AllowedIpDto.fromJson(Map<String, dynamic> json) => _$AllowedIpDtoFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String label;
@override@JsonKey(name: 'masked_ip') final  String maskedIp;
@override@JsonKey(name: 'added_at', fromJson: readDate) final  DateTime? addedAt;

/// Create a copy of AllowedIpDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllowedIpDtoCopyWith<_AllowedIpDto> get copyWith => __$AllowedIpDtoCopyWithImpl<_AllowedIpDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllowedIpDto&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.maskedIp, maskedIp) || other.maskedIp == maskedIp)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,label,maskedIp,addedAt);
}

@override
String toString() {
    return 'AllowedIpDto(id: $id, label: $label, maskedIp: $maskedIp, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class _$AllowedIpDtoCopyWith<$Res> implements $AllowedIpDtoCopyWith<$Res> {
  factory _$AllowedIpDtoCopyWith(_AllowedIpDto value, $Res Function(_AllowedIpDto) _then) = __$AllowedIpDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String label,@JsonKey(name: 'masked_ip') String maskedIp,@JsonKey(name: 'added_at', fromJson: readDate) DateTime? addedAt
});




}
/// @nodoc
class __$AllowedIpDtoCopyWithImpl<$Res>
    implements _$AllowedIpDtoCopyWith<$Res> {
  __$AllowedIpDtoCopyWithImpl(this._self, this._then);

  final _AllowedIpDto _self;
  final $Res Function(_AllowedIpDto) _then;

/// Create a copy of AllowedIpDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? maskedIp = null,Object? addedAt = freezed,}) {
  return _then(_AllowedIpDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,maskedIp: null == maskedIp ? _self.maskedIp : maskedIp // ignore: cast_nullable_to_non_nullable
as String,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CloudAppDto {

 String get name; String get url;@JsonKey(fromJson: readString) String? get status;@JsonKey(name: 'quota_used', fromJson: _readQuota) double get quotaUsed;
/// Create a copy of CloudAppDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CloudAppDtoCopyWith<CloudAppDto> get copyWith => _$CloudAppDtoCopyWithImpl<CloudAppDto>(this as CloudAppDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CloudAppDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CloudAppDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quotaUsed, _this.quotaUsed) || other.quotaUsed == _this.quotaUsed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CloudAppDto;
  return Object.hash(runtimeType,_this.name,_this.url,_this.status,_this.quotaUsed);
}

@override
String toString() {
  final _this = this as CloudAppDto;
  return 'CloudAppDto(name: ${_this.name}, url: ${_this.url}, status: ${_this.status}, quotaUsed: ${_this.quotaUsed})';
}


}

/// @nodoc
abstract mixin class $CloudAppDtoCopyWith<$Res>  {
  factory $CloudAppDtoCopyWith(CloudAppDto value, $Res Function(CloudAppDto) _then) = _$CloudAppDtoCopyWithImpl;
@useResult
$Res call({
 String name, String url,@JsonKey(fromJson: readString) String? status,@JsonKey(name: 'quota_used', fromJson: _readQuota) double quotaUsed
});




}
/// @nodoc
class _$CloudAppDtoCopyWithImpl<$Res>
    implements $CloudAppDtoCopyWith<$Res> {
  _$CloudAppDtoCopyWithImpl(this._self, this._then);

  final CloudAppDto _self;
  final $Res Function(CloudAppDto) _then;

/// Create a copy of CloudAppDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? url = null,Object? status = freezed,Object? quotaUsed = null,}) {
  return _then(CloudAppDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,quotaUsed: null == quotaUsed ? _self.quotaUsed : quotaUsed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CloudAppDto].
extension CloudAppDtoPatterns on CloudAppDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CloudAppDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CloudAppDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CloudAppDto value)  $default,){
final _that = this;
switch (_that) {
case _CloudAppDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CloudAppDto value)?  $default,){
final _that = this;
switch (_that) {
case _CloudAppDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String url, @JsonKey(fromJson: readString)  String? status, @JsonKey(name: 'quota_used', fromJson: _readQuota)  double quotaUsed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CloudAppDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String url, @JsonKey(fromJson: readString)  String? status, @JsonKey(name: 'quota_used', fromJson: _readQuota)  double quotaUsed)  $default,) {final _that = this;
switch (_that) {
case _CloudAppDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String url, @JsonKey(fromJson: readString)  String? status, @JsonKey(name: 'quota_used', fromJson: _readQuota)  double quotaUsed)?  $default,) {final _that = this;
switch (_that) {
case _CloudAppDto() when $default != null:
return $default(_that.name,_that.url,_that.status,_that.quotaUsed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CloudAppDto extends CloudAppDto {
  const _CloudAppDto({this.name = '', this.url = '', @JsonKey(fromJson: readString) this.status, @JsonKey(name: 'quota_used', fromJson: _readQuota) this.quotaUsed = 0}): super._();
  factory _CloudAppDto.fromJson(Map<String, dynamic> json) => _$CloudAppDtoFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String url;
@override@JsonKey(fromJson: readString) final  String? status;
@override@JsonKey(name: 'quota_used', fromJson: _readQuota) final  double quotaUsed;

/// Create a copy of CloudAppDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CloudAppDtoCopyWith<_CloudAppDto> get copyWith => __$CloudAppDtoCopyWithImpl<_CloudAppDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CloudAppDto&&(identical(other.name, name) || other.name == name)&&(identical(other.url, url) || other.url == url)&&(identical(other.status, status) || other.status == status)&&(identical(other.quotaUsed, quotaUsed) || other.quotaUsed == quotaUsed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,url,status,quotaUsed);
}

@override
String toString() {
    return 'CloudAppDto(name: $name, url: $url, status: $status, quotaUsed: $quotaUsed)';
}


}

/// @nodoc
abstract mixin class _$CloudAppDtoCopyWith<$Res> implements $CloudAppDtoCopyWith<$Res> {
  factory _$CloudAppDtoCopyWith(_CloudAppDto value, $Res Function(_CloudAppDto) _then) = __$CloudAppDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String url,@JsonKey(fromJson: readString) String? status,@JsonKey(name: 'quota_used', fromJson: _readQuota) double quotaUsed
});




}
/// @nodoc
class __$CloudAppDtoCopyWithImpl<$Res>
    implements _$CloudAppDtoCopyWith<$Res> {
  __$CloudAppDtoCopyWithImpl(this._self, this._then);

  final _CloudAppDto _self;
  final $Res Function(_CloudAppDto) _then;

/// Create a copy of CloudAppDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? url = null,Object? status = freezed,Object? quotaUsed = null,}) {
  return _then(_CloudAppDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,quotaUsed: null == quotaUsed ? _self.quotaUsed : quotaUsed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$ServiceHighlightsDto {

@JsonKey(name: 'library_books', fromJson: readIntOrZero) int get libraryBooks;@JsonKey(name: 'discord_online', fromJson: readIntOrZero) int get discordOnline;@JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero) int get driveNewDocs;
/// Create a copy of ServiceHighlightsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceHighlightsDtoCopyWith<ServiceHighlightsDto> get copyWith => _$ServiceHighlightsDtoCopyWithImpl<ServiceHighlightsDto>(this as ServiceHighlightsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceHighlightsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceHighlightsDto&&(identical(other.libraryBooks, _this.libraryBooks) || other.libraryBooks == _this.libraryBooks)&&(identical(other.discordOnline, _this.discordOnline) || other.discordOnline == _this.discordOnline)&&(identical(other.driveNewDocs, _this.driveNewDocs) || other.driveNewDocs == _this.driveNewDocs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceHighlightsDto;
  return Object.hash(runtimeType,_this.libraryBooks,_this.discordOnline,_this.driveNewDocs);
}

@override
String toString() {
  final _this = this as ServiceHighlightsDto;
  return 'ServiceHighlightsDto(libraryBooks: ${_this.libraryBooks}, discordOnline: ${_this.discordOnline}, driveNewDocs: ${_this.driveNewDocs})';
}


}

/// @nodoc
abstract mixin class $ServiceHighlightsDtoCopyWith<$Res>  {
  factory $ServiceHighlightsDtoCopyWith(ServiceHighlightsDto value, $Res Function(ServiceHighlightsDto) _then) = _$ServiceHighlightsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'library_books', fromJson: readIntOrZero) int libraryBooks,@JsonKey(name: 'discord_online', fromJson: readIntOrZero) int discordOnline,@JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero) int driveNewDocs
});




}
/// @nodoc
class _$ServiceHighlightsDtoCopyWithImpl<$Res>
    implements $ServiceHighlightsDtoCopyWith<$Res> {
  _$ServiceHighlightsDtoCopyWithImpl(this._self, this._then);

  final ServiceHighlightsDto _self;
  final $Res Function(ServiceHighlightsDto) _then;

/// Create a copy of ServiceHighlightsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? libraryBooks = null,Object? discordOnline = null,Object? driveNewDocs = null,}) {
  return _then(ServiceHighlightsDto(
libraryBooks: null == libraryBooks ? _self.libraryBooks : libraryBooks // ignore: cast_nullable_to_non_nullable
as int,discordOnline: null == discordOnline ? _self.discordOnline : discordOnline // ignore: cast_nullable_to_non_nullable
as int,driveNewDocs: null == driveNewDocs ? _self.driveNewDocs : driveNewDocs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceHighlightsDto].
extension ServiceHighlightsDtoPatterns on ServiceHighlightsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceHighlightsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceHighlightsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceHighlightsDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceHighlightsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceHighlightsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceHighlightsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'library_books', fromJson: readIntOrZero)  int libraryBooks, @JsonKey(name: 'discord_online', fromJson: readIntOrZero)  int discordOnline, @JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero)  int driveNewDocs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceHighlightsDto() when $default != null:
return $default(_that.libraryBooks,_that.discordOnline,_that.driveNewDocs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'library_books', fromJson: readIntOrZero)  int libraryBooks, @JsonKey(name: 'discord_online', fromJson: readIntOrZero)  int discordOnline, @JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero)  int driveNewDocs)  $default,) {final _that = this;
switch (_that) {
case _ServiceHighlightsDto():
return $default(_that.libraryBooks,_that.discordOnline,_that.driveNewDocs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'library_books', fromJson: readIntOrZero)  int libraryBooks, @JsonKey(name: 'discord_online', fromJson: readIntOrZero)  int discordOnline, @JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero)  int driveNewDocs)?  $default,) {final _that = this;
switch (_that) {
case _ServiceHighlightsDto() when $default != null:
return $default(_that.libraryBooks,_that.discordOnline,_that.driveNewDocs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ServiceHighlightsDto extends ServiceHighlightsDto {
  const _ServiceHighlightsDto({@JsonKey(name: 'library_books', fromJson: readIntOrZero) this.libraryBooks = 0, @JsonKey(name: 'discord_online', fromJson: readIntOrZero) this.discordOnline = 0, @JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero) this.driveNewDocs = 0}): super._();
  factory _ServiceHighlightsDto.fromJson(Map<String, dynamic> json) => _$ServiceHighlightsDtoFromJson(json);

@override@JsonKey(name: 'library_books', fromJson: readIntOrZero) final  int libraryBooks;
@override@JsonKey(name: 'discord_online', fromJson: readIntOrZero) final  int discordOnline;
@override@JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero) final  int driveNewDocs;

/// Create a copy of ServiceHighlightsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceHighlightsDtoCopyWith<_ServiceHighlightsDto> get copyWith => __$ServiceHighlightsDtoCopyWithImpl<_ServiceHighlightsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceHighlightsDto&&(identical(other.libraryBooks, libraryBooks) || other.libraryBooks == libraryBooks)&&(identical(other.discordOnline, discordOnline) || other.discordOnline == discordOnline)&&(identical(other.driveNewDocs, driveNewDocs) || other.driveNewDocs == driveNewDocs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,libraryBooks,discordOnline,driveNewDocs);
}

@override
String toString() {
    return 'ServiceHighlightsDto(libraryBooks: $libraryBooks, discordOnline: $discordOnline, driveNewDocs: $driveNewDocs)';
}


}

/// @nodoc
abstract mixin class _$ServiceHighlightsDtoCopyWith<$Res> implements $ServiceHighlightsDtoCopyWith<$Res> {
  factory _$ServiceHighlightsDtoCopyWith(_ServiceHighlightsDto value, $Res Function(_ServiceHighlightsDto) _then) = __$ServiceHighlightsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'library_books', fromJson: readIntOrZero) int libraryBooks,@JsonKey(name: 'discord_online', fromJson: readIntOrZero) int discordOnline,@JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero) int driveNewDocs
});




}
/// @nodoc
class __$ServiceHighlightsDtoCopyWithImpl<$Res>
    implements _$ServiceHighlightsDtoCopyWith<$Res> {
  __$ServiceHighlightsDtoCopyWithImpl(this._self, this._then);

  final _ServiceHighlightsDto _self;
  final $Res Function(_ServiceHighlightsDto) _then;

/// Create a copy of ServiceHighlightsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? libraryBooks = null,Object? discordOnline = null,Object? driveNewDocs = null,}) {
  return _then(_ServiceHighlightsDto(
libraryBooks: null == libraryBooks ? _self.libraryBooks : libraryBooks // ignore: cast_nullable_to_non_nullable
as int,discordOnline: null == discordOnline ? _self.discordOnline : discordOnline // ignore: cast_nullable_to_non_nullable
as int,driveNewDocs: null == driveNewDocs ? _self.driveNewDocs : driveNewDocs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
