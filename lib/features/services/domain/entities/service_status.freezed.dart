// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AllowedIp {

 String get id; String get label;/// Partly hidden address, e.g. `88.22.•••.•••`.
 String get maskedIp; DateTime get addedAt;
/// Create a copy of AllowedIp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllowedIpCopyWith<AllowedIp> get copyWith => _$AllowedIpCopyWithImpl<AllowedIp>(this as AllowedIp, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AllowedIp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllowedIp&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.maskedIp, _this.maskedIp) || other.maskedIp == _this.maskedIp)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt));
}


@override
int get hashCode {
  final _this = this as AllowedIp;
  return Object.hash(runtimeType,_this.id,_this.label,_this.maskedIp,_this.addedAt);
}

@override
String toString() {
  final _this = this as AllowedIp;
  return 'AllowedIp(id: ${_this.id}, label: ${_this.label}, maskedIp: ${_this.maskedIp}, addedAt: ${_this.addedAt})';
}


}

/// @nodoc
abstract mixin class $AllowedIpCopyWith<$Res>  {
  factory $AllowedIpCopyWith(AllowedIp value, $Res Function(AllowedIp) _then) = _$AllowedIpCopyWithImpl;
@useResult
$Res call({
 String id, String label, String maskedIp, DateTime addedAt
});




}
/// @nodoc
class _$AllowedIpCopyWithImpl<$Res>
    implements $AllowedIpCopyWith<$Res> {
  _$AllowedIpCopyWithImpl(this._self, this._then);

  final AllowedIp _self;
  final $Res Function(AllowedIp) _then;

/// Create a copy of AllowedIp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? maskedIp = null,Object? addedAt = null,}) {
  return _then(AllowedIp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,maskedIp: null == maskedIp ? _self.maskedIp : maskedIp // ignore: cast_nullable_to_non_nullable
as String,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AllowedIp].
extension AllowedIpPatterns on AllowedIp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AllowedIp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AllowedIp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AllowedIp value)  $default,){
final _that = this;
switch (_that) {
case _AllowedIp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AllowedIp value)?  $default,){
final _that = this;
switch (_that) {
case _AllowedIp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label,  String maskedIp,  DateTime addedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllowedIp() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label,  String maskedIp,  DateTime addedAt)  $default,) {final _that = this;
switch (_that) {
case _AllowedIp():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label,  String maskedIp,  DateTime addedAt)?  $default,) {final _that = this;
switch (_that) {
case _AllowedIp() when $default != null:
return $default(_that.id,_that.label,_that.maskedIp,_that.addedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AllowedIp implements AllowedIp {
  const _AllowedIp({required this.id, required this.label, required this.maskedIp, required this.addedAt});
  

@override final  String id;
@override final  String label;
/// Partly hidden address, e.g. `88.22.•••.•••`.
@override final  String maskedIp;
@override final  DateTime addedAt;

/// Create a copy of AllowedIp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllowedIpCopyWith<_AllowedIp> get copyWith => __$AllowedIpCopyWithImpl<_AllowedIp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllowedIp&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.maskedIp, maskedIp) || other.maskedIp == maskedIp)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,label,maskedIp,addedAt);
}

@override
String toString() {
    return 'AllowedIp(id: $id, label: $label, maskedIp: $maskedIp, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class _$AllowedIpCopyWith<$Res> implements $AllowedIpCopyWith<$Res> {
  factory _$AllowedIpCopyWith(_AllowedIp value, $Res Function(_AllowedIp) _then) = __$AllowedIpCopyWithImpl;
@override @useResult
$Res call({
 String id, String label, String maskedIp, DateTime addedAt
});




}
/// @nodoc
class __$AllowedIpCopyWithImpl<$Res>
    implements _$AllowedIpCopyWith<$Res> {
  __$AllowedIpCopyWithImpl(this._self, this._then);

  final _AllowedIp _self;
  final $Res Function(_AllowedIp) _then;

/// Create a copy of AllowedIp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? maskedIp = null,Object? addedAt = null,}) {
  return _then(_AllowedIp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,maskedIp: null == maskedIp ? _self.maskedIp : maskedIp // ignore: cast_nullable_to_non_nullable
as String,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$ServiceStatus {

 bool get online; int get playersOnline; int get playersMax; String get version; List<AllowedIp> get myAllowedIps;/// Until when my access lasts (365 days from the last allow).
 DateTime? get accessUntil; bool get currentIpAllowed; int get maxIps;
/// Create a copy of ServiceStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceStatusCopyWith<ServiceStatus> get copyWith => _$ServiceStatusCopyWithImpl<ServiceStatus>(this as ServiceStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceStatus&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.playersOnline, _this.playersOnline) || other.playersOnline == _this.playersOnline)&&(identical(other.playersMax, _this.playersMax) || other.playersMax == _this.playersMax)&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.myAllowedIps, _this.myAllowedIps)&&(identical(other.accessUntil, _this.accessUntil) || other.accessUntil == _this.accessUntil)&&(identical(other.currentIpAllowed, _this.currentIpAllowed) || other.currentIpAllowed == _this.currentIpAllowed)&&(identical(other.maxIps, _this.maxIps) || other.maxIps == _this.maxIps));
}


@override
int get hashCode {
  final _this = this as ServiceStatus;
  return Object.hash(runtimeType,_this.online,_this.playersOnline,_this.playersMax,_this.version,const DeepCollectionEquality().hash(_this.myAllowedIps),_this.accessUntil,_this.currentIpAllowed,_this.maxIps);
}

@override
String toString() {
  final _this = this as ServiceStatus;
  return 'ServiceStatus(online: ${_this.online}, playersOnline: ${_this.playersOnline}, playersMax: ${_this.playersMax}, version: ${_this.version}, myAllowedIps: ${_this.myAllowedIps}, accessUntil: ${_this.accessUntil}, currentIpAllowed: ${_this.currentIpAllowed}, maxIps: ${_this.maxIps})';
}


}

/// @nodoc
abstract mixin class $ServiceStatusCopyWith<$Res>  {
  factory $ServiceStatusCopyWith(ServiceStatus value, $Res Function(ServiceStatus) _then) = _$ServiceStatusCopyWithImpl;
@useResult
$Res call({
 bool online, int playersOnline, int playersMax, String version, List<AllowedIp> myAllowedIps, DateTime? accessUntil, bool currentIpAllowed, int maxIps
});




}
/// @nodoc
class _$ServiceStatusCopyWithImpl<$Res>
    implements $ServiceStatusCopyWith<$Res> {
  _$ServiceStatusCopyWithImpl(this._self, this._then);

  final ServiceStatus _self;
  final $Res Function(ServiceStatus) _then;

/// Create a copy of ServiceStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? online = null,Object? playersOnline = null,Object? playersMax = null,Object? version = null,Object? myAllowedIps = null,Object? accessUntil = freezed,Object? currentIpAllowed = null,Object? maxIps = null,}) {
  return _then(ServiceStatus(
online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,playersOnline: null == playersOnline ? _self.playersOnline : playersOnline // ignore: cast_nullable_to_non_nullable
as int,playersMax: null == playersMax ? _self.playersMax : playersMax // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,myAllowedIps: null == myAllowedIps ? _self.myAllowedIps : myAllowedIps // ignore: cast_nullable_to_non_nullable
as List<AllowedIp>,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,currentIpAllowed: null == currentIpAllowed ? _self.currentIpAllowed : currentIpAllowed // ignore: cast_nullable_to_non_nullable
as bool,maxIps: null == maxIps ? _self.maxIps : maxIps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceStatus].
extension ServiceStatusPatterns on ServiceStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceStatus value)  $default,){
final _that = this;
switch (_that) {
case _ServiceStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceStatus value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool online,  int playersOnline,  int playersMax,  String version,  List<AllowedIp> myAllowedIps,  DateTime? accessUntil,  bool currentIpAllowed,  int maxIps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceStatus() when $default != null:
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.myAllowedIps,_that.accessUntil,_that.currentIpAllowed,_that.maxIps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool online,  int playersOnline,  int playersMax,  String version,  List<AllowedIp> myAllowedIps,  DateTime? accessUntil,  bool currentIpAllowed,  int maxIps)  $default,) {final _that = this;
switch (_that) {
case _ServiceStatus():
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.myAllowedIps,_that.accessUntil,_that.currentIpAllowed,_that.maxIps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool online,  int playersOnline,  int playersMax,  String version,  List<AllowedIp> myAllowedIps,  DateTime? accessUntil,  bool currentIpAllowed,  int maxIps)?  $default,) {final _that = this;
switch (_that) {
case _ServiceStatus() when $default != null:
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.myAllowedIps,_that.accessUntil,_that.currentIpAllowed,_that.maxIps);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceStatus implements ServiceStatus {
  const _ServiceStatus({required this.online, required this.playersOnline, required this.playersMax, required this.version,  List<AllowedIp> myAllowedIps = const <AllowedIp>[], this.accessUntil, this.currentIpAllowed = true, this.maxIps = 10}): _myAllowedIps = myAllowedIps;
  

@override final  bool online;
@override final  int playersOnline;
@override final  int playersMax;
@override final  String version;
 final  List<AllowedIp> _myAllowedIps;
@override@JsonKey() List<AllowedIp> get myAllowedIps {
  if (_myAllowedIps is EqualUnmodifiableListView) return _myAllowedIps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_myAllowedIps);
}

/// Until when my access lasts (365 days from the last allow).
@override final  DateTime? accessUntil;
@override@JsonKey() final  bool currentIpAllowed;
@override@JsonKey() final  int maxIps;

/// Create a copy of ServiceStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceStatusCopyWith<_ServiceStatus> get copyWith => __$ServiceStatusCopyWithImpl<_ServiceStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceStatus&&(identical(other.online, online) || other.online == online)&&(identical(other.playersOnline, playersOnline) || other.playersOnline == playersOnline)&&(identical(other.playersMax, playersMax) || other.playersMax == playersMax)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.myAllowedIps, _myAllowedIps)&&(identical(other.accessUntil, accessUntil) || other.accessUntil == accessUntil)&&(identical(other.currentIpAllowed, currentIpAllowed) || other.currentIpAllowed == currentIpAllowed)&&(identical(other.maxIps, maxIps) || other.maxIps == maxIps));
}


@override
int get hashCode {
    return Object.hash(runtimeType,online,playersOnline,playersMax,version,const DeepCollectionEquality().hash(_myAllowedIps),accessUntil,currentIpAllowed,maxIps);
}

@override
String toString() {
    return 'ServiceStatus(online: $online, playersOnline: $playersOnline, playersMax: $playersMax, version: $version, myAllowedIps: $myAllowedIps, accessUntil: $accessUntil, currentIpAllowed: $currentIpAllowed, maxIps: $maxIps)';
}


}

/// @nodoc
abstract mixin class _$ServiceStatusCopyWith<$Res> implements $ServiceStatusCopyWith<$Res> {
  factory _$ServiceStatusCopyWith(_ServiceStatus value, $Res Function(_ServiceStatus) _then) = __$ServiceStatusCopyWithImpl;
@override @useResult
$Res call({
 bool online, int playersOnline, int playersMax, String version, List<AllowedIp> myAllowedIps, DateTime? accessUntil, bool currentIpAllowed, int maxIps
});




}
/// @nodoc
class __$ServiceStatusCopyWithImpl<$Res>
    implements _$ServiceStatusCopyWith<$Res> {
  __$ServiceStatusCopyWithImpl(this._self, this._then);

  final _ServiceStatus _self;
  final $Res Function(_ServiceStatus) _then;

/// Create a copy of ServiceStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? online = null,Object? playersOnline = null,Object? playersMax = null,Object? version = null,Object? myAllowedIps = null,Object? accessUntil = freezed,Object? currentIpAllowed = null,Object? maxIps = null,}) {
  return _then(_ServiceStatus(
online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,playersOnline: null == playersOnline ? _self.playersOnline : playersOnline // ignore: cast_nullable_to_non_nullable
as int,playersMax: null == playersMax ? _self.playersMax : playersMax // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,myAllowedIps: null == myAllowedIps ? _self._myAllowedIps : myAllowedIps // ignore: cast_nullable_to_non_nullable
as List<AllowedIp>,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,currentIpAllowed: null == currentIpAllowed ? _self.currentIpAllowed : currentIpAllowed // ignore: cast_nullable_to_non_nullable
as bool,maxIps: null == maxIps ? _self.maxIps : maxIps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
