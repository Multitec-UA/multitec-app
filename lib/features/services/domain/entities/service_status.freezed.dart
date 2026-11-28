// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AllowedIp {

 String get id; String get label;
/// Create a copy of AllowedIp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllowedIpCopyWith<AllowedIp> get copyWith => _$AllowedIpCopyWithImpl<AllowedIp>(this as AllowedIp, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllowedIp&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,id,label);

@override
String toString() {
  return 'AllowedIp(id: $id, label: $label)';
}


}

/// @nodoc
abstract mixin class $AllowedIpCopyWith<$Res>  {
  factory $AllowedIpCopyWith(AllowedIp value, $Res Function(AllowedIp) _then) = _$AllowedIpCopyWithImpl;
@useResult
$Res call({
 String id, String label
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllowedIp() when $default != null:
return $default(_that.id,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label)  $default,) {final _that = this;
switch (_that) {
case _AllowedIp():
return $default(_that.id,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label)?  $default,) {final _that = this;
switch (_that) {
case _AllowedIp() when $default != null:
return $default(_that.id,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _AllowedIp implements AllowedIp {
  const _AllowedIp({required this.id, required this.label});
  

@override final  String id;
@override final  String label;

/// Create a copy of AllowedIp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllowedIpCopyWith<_AllowedIp> get copyWith => __$AllowedIpCopyWithImpl<_AllowedIp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllowedIp&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,id,label);

@override
String toString() {
  return 'AllowedIp(id: $id, label: $label)';
}


}

/// @nodoc
abstract mixin class _$AllowedIpCopyWith<$Res> implements $AllowedIpCopyWith<$Res> {
  factory _$AllowedIpCopyWith(_AllowedIp value, $Res Function(_AllowedIp) _then) = __$AllowedIpCopyWithImpl;
@override @useResult
$Res call({
 String id, String label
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,}) {
  return _then(_AllowedIp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ServiceStatus {

 bool get online; int get playersOnline; int get playersMax; String get version; List<AllowedIp> get myAllowedIps;
/// Create a copy of ServiceStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceStatusCopyWith<ServiceStatus> get copyWith => _$ServiceStatusCopyWithImpl<ServiceStatus>(this as ServiceStatus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceStatus&&(identical(other.online, online) || other.online == online)&&(identical(other.playersOnline, playersOnline) || other.playersOnline == playersOnline)&&(identical(other.playersMax, playersMax) || other.playersMax == playersMax)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.myAllowedIps, myAllowedIps));
}


@override
int get hashCode => Object.hash(runtimeType,online,playersOnline,playersMax,version,const DeepCollectionEquality().hash(myAllowedIps));

@override
String toString() {
  return 'ServiceStatus(online: $online, playersOnline: $playersOnline, playersMax: $playersMax, version: $version, myAllowedIps: $myAllowedIps)';
}


}

/// @nodoc
abstract mixin class $ServiceStatusCopyWith<$Res>  {
  factory $ServiceStatusCopyWith(ServiceStatus value, $Res Function(ServiceStatus) _then) = _$ServiceStatusCopyWithImpl;
@useResult
$Res call({
 bool online, int playersOnline, int playersMax, String version, List<AllowedIp> myAllowedIps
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
@pragma('vm:prefer-inline') @override $Res call({Object? online = null,Object? playersOnline = null,Object? playersMax = null,Object? version = null,Object? myAllowedIps = null,}) {
  return _then(_self.copyWith(
online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,playersOnline: null == playersOnline ? _self.playersOnline : playersOnline // ignore: cast_nullable_to_non_nullable
as int,playersMax: null == playersMax ? _self.playersMax : playersMax // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,myAllowedIps: null == myAllowedIps ? _self.myAllowedIps : myAllowedIps // ignore: cast_nullable_to_non_nullable
as List<AllowedIp>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool online,  int playersOnline,  int playersMax,  String version,  List<AllowedIp> myAllowedIps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceStatus() when $default != null:
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.myAllowedIps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool online,  int playersOnline,  int playersMax,  String version,  List<AllowedIp> myAllowedIps)  $default,) {final _that = this;
switch (_that) {
case _ServiceStatus():
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.myAllowedIps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool online,  int playersOnline,  int playersMax,  String version,  List<AllowedIp> myAllowedIps)?  $default,) {final _that = this;
switch (_that) {
case _ServiceStatus() when $default != null:
return $default(_that.online,_that.playersOnline,_that.playersMax,_that.version,_that.myAllowedIps);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceStatus implements ServiceStatus {
  const _ServiceStatus({required this.online, required this.playersOnline, required this.playersMax, required this.version, final  List<AllowedIp> myAllowedIps = const <AllowedIp>[]}): _myAllowedIps = myAllowedIps;
  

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


/// Create a copy of ServiceStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceStatusCopyWith<_ServiceStatus> get copyWith => __$ServiceStatusCopyWithImpl<_ServiceStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceStatus&&(identical(other.online, online) || other.online == online)&&(identical(other.playersOnline, playersOnline) || other.playersOnline == playersOnline)&&(identical(other.playersMax, playersMax) || other.playersMax == playersMax)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other._myAllowedIps, _myAllowedIps));
}


@override
int get hashCode => Object.hash(runtimeType,online,playersOnline,playersMax,version,const DeepCollectionEquality().hash(_myAllowedIps));

@override
String toString() {
  return 'ServiceStatus(online: $online, playersOnline: $playersOnline, playersMax: $playersMax, version: $version, myAllowedIps: $myAllowedIps)';
}


}

/// @nodoc
abstract mixin class _$ServiceStatusCopyWith<$Res> implements $ServiceStatusCopyWith<$Res> {
  factory _$ServiceStatusCopyWith(_ServiceStatus value, $Res Function(_ServiceStatus) _then) = __$ServiceStatusCopyWithImpl;
@override @useResult
$Res call({
 bool online, int playersOnline, int playersMax, String version, List<AllowedIp> myAllowedIps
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
@override @pragma('vm:prefer-inline') $Res call({Object? online = null,Object? playersOnline = null,Object? playersMax = null,Object? version = null,Object? myAllowedIps = null,}) {
  return _then(_ServiceStatus(
online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,playersOnline: null == playersOnline ? _self.playersOnline : playersOnline // ignore: cast_nullable_to_non_nullable
as int,playersMax: null == playersMax ? _self.playersMax : playersMax // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,myAllowedIps: null == myAllowedIps ? _self._myAllowedIps : myAllowedIps // ignore: cast_nullable_to_non_nullable
as List<AllowedIp>,
  ));
}


}

// dart format on
