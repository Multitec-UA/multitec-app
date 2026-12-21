// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'services_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServicesState {

 RequestStatus get status; ServiceStatus? get minecraft; List<CloudApp> get apps; ServiceHighlights? get highlights; List<QuickLink> get links;/// What the member typed in the search field.
 String get query; DateTime? get lastUpdated; Failure? get failure;
/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicesStateCopyWith<ServicesState> get copyWith => _$ServicesStateCopyWithImpl<ServicesState>(this as ServicesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServicesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.minecraft, _this.minecraft) || other.minecraft == _this.minecraft)&&const DeepCollectionEquality().equals(other.apps, _this.apps)&&(identical(other.highlights, _this.highlights) || other.highlights == _this.highlights)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.lastUpdated, _this.lastUpdated) || other.lastUpdated == _this.lastUpdated)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ServicesState;
  return Object.hash(runtimeType,_this.status,_this.minecraft,const DeepCollectionEquality().hash(_this.apps),_this.highlights,const DeepCollectionEquality().hash(_this.links),_this.query,_this.lastUpdated,_this.failure);
}

@override
String toString() {
  final _this = this as ServicesState;
  return 'ServicesState(status: ${_this.status}, minecraft: ${_this.minecraft}, apps: ${_this.apps}, highlights: ${_this.highlights}, links: ${_this.links}, query: ${_this.query}, lastUpdated: ${_this.lastUpdated}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ServicesStateCopyWith<$Res>  {
  factory $ServicesStateCopyWith(ServicesState value, $Res Function(ServicesState) _then) = _$ServicesStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, ServiceStatus? minecraft, List<CloudApp> apps, ServiceHighlights? highlights, List<QuickLink> links, String query, DateTime? lastUpdated, Failure? failure
});


$ServiceStatusCopyWith<$Res>? get minecraft;

}
/// @nodoc
class _$ServicesStateCopyWithImpl<$Res>
    implements $ServicesStateCopyWith<$Res> {
  _$ServicesStateCopyWithImpl(this._self, this._then);

  final ServicesState _self;
  final $Res Function(ServicesState) _then;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? minecraft = freezed,Object? apps = null,Object? highlights = freezed,Object? links = null,Object? query = null,Object? lastUpdated = freezed,Object? failure = freezed,}) {
  return _then(ServicesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,minecraft: freezed == minecraft ? _self.minecraft : minecraft // ignore: cast_nullable_to_non_nullable
as ServiceStatus?,apps: null == apps ? _self.apps : apps // ignore: cast_nullable_to_non_nullable
as List<CloudApp>,highlights: freezed == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as ServiceHighlights?,links: null == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as List<QuickLink>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceStatusCopyWith<$Res>? get minecraft {
    if (_self.minecraft == null) {
    return null;
  }

  return $ServiceStatusCopyWith<$Res>(_self.minecraft!, (value) {
    return _then(_self.copyWith(minecraft: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServicesState].
extension ServicesStatePatterns on ServicesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServicesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServicesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServicesState value)  $default,){
final _that = this;
switch (_that) {
case _ServicesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServicesState value)?  $default,){
final _that = this;
switch (_that) {
case _ServicesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus status,  ServiceStatus? minecraft,  List<CloudApp> apps,  ServiceHighlights? highlights,  List<QuickLink> links,  String query,  DateTime? lastUpdated,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServicesState() when $default != null:
return $default(_that.status,_that.minecraft,_that.apps,_that.highlights,_that.links,_that.query,_that.lastUpdated,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus status,  ServiceStatus? minecraft,  List<CloudApp> apps,  ServiceHighlights? highlights,  List<QuickLink> links,  String query,  DateTime? lastUpdated,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ServicesState():
return $default(_that.status,_that.minecraft,_that.apps,_that.highlights,_that.links,_that.query,_that.lastUpdated,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus status,  ServiceStatus? minecraft,  List<CloudApp> apps,  ServiceHighlights? highlights,  List<QuickLink> links,  String query,  DateTime? lastUpdated,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ServicesState() when $default != null:
return $default(_that.status,_that.minecraft,_that.apps,_that.highlights,_that.links,_that.query,_that.lastUpdated,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ServicesState extends ServicesState {
  const _ServicesState({this.status = RequestStatus.initial, this.minecraft,  List<CloudApp> apps = const <CloudApp>[], this.highlights,  List<QuickLink> links = const <QuickLink>[], this.query = '', this.lastUpdated, this.failure}): _apps = apps,_links = links,super._();
  

@override@JsonKey() final  RequestStatus status;
@override final  ServiceStatus? minecraft;
 final  List<CloudApp> _apps;
@override@JsonKey() List<CloudApp> get apps {
  if (_apps is EqualUnmodifiableListView) return _apps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_apps);
}

@override final  ServiceHighlights? highlights;
 final  List<QuickLink> _links;
@override@JsonKey() List<QuickLink> get links {
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_links);
}

/// What the member typed in the search field.
@override@JsonKey() final  String query;
@override final  DateTime? lastUpdated;
@override final  Failure? failure;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServicesStateCopyWith<_ServicesState> get copyWith => __$ServicesStateCopyWithImpl<_ServicesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServicesState&&(identical(other.status, status) || other.status == status)&&(identical(other.minecraft, minecraft) || other.minecraft == minecraft)&&const DeepCollectionEquality().equals(other.apps, _apps)&&(identical(other.highlights, highlights) || other.highlights == highlights)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.query, query) || other.query == query)&&(identical(other.lastUpdated, lastUpdated) || other.lastUpdated == lastUpdated)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,minecraft,const DeepCollectionEquality().hash(_apps),highlights,const DeepCollectionEquality().hash(_links),query,lastUpdated,failure);
}

@override
String toString() {
    return 'ServicesState(status: $status, minecraft: $minecraft, apps: $apps, highlights: $highlights, links: $links, query: $query, lastUpdated: $lastUpdated, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ServicesStateCopyWith<$Res> implements $ServicesStateCopyWith<$Res> {
  factory _$ServicesStateCopyWith(_ServicesState value, $Res Function(_ServicesState) _then) = __$ServicesStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, ServiceStatus? minecraft, List<CloudApp> apps, ServiceHighlights? highlights, List<QuickLink> links, String query, DateTime? lastUpdated, Failure? failure
});


@override $ServiceStatusCopyWith<$Res>? get minecraft;

}
/// @nodoc
class __$ServicesStateCopyWithImpl<$Res>
    implements _$ServicesStateCopyWith<$Res> {
  __$ServicesStateCopyWithImpl(this._self, this._then);

  final _ServicesState _self;
  final $Res Function(_ServicesState) _then;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? minecraft = freezed,Object? apps = null,Object? highlights = freezed,Object? links = null,Object? query = null,Object? lastUpdated = freezed,Object? failure = freezed,}) {
  return _then(_ServicesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,minecraft: freezed == minecraft ? _self.minecraft : minecraft // ignore: cast_nullable_to_non_nullable
as ServiceStatus?,apps: null == apps ? _self._apps : apps // ignore: cast_nullable_to_non_nullable
as List<CloudApp>,highlights: freezed == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as ServiceHighlights?,links: null == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<QuickLink>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,lastUpdated: freezed == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceStatusCopyWith<$Res>? get minecraft {
    if (_self.minecraft == null) {
    return null;
  }

  return $ServiceStatusCopyWith<$Res>(_self.minecraft!, (value) {
    return _then(_self.copyWith(minecraft: value));
  });
}
}

// dart format on
