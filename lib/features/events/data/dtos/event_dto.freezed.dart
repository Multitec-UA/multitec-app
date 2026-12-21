// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventDto {

 String get id; String get title;@JsonKey(name: 'starts_at') String get startsAt;@JsonKey(name: 'ends_at', fromJson: readDate) DateTime? get endsAt;@JsonKey(name: 'all_day', fromJson: _readBool) bool? get allDay;@JsonKey(name: 'date_precision', fromJson: readString) String? get datePrecision; bool get tentative;@JsonKey(fromJson: readString) String? get category; String? get location; String? get summary;@JsonKey(name: 'image_url', fromJson: readUri) Uri? get imageUrl;@JsonKey(name: 'signup_url', fromJson: readUri) Uri? get signupUrl; bool get free; bool get attending;@JsonKey(name: 'attendees_count', fromJson: _readCount) int? get attendeesCount;
/// Create a copy of EventDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDtoCopyWith<EventDto> get copyWith => _$EventDtoCopyWithImpl<EventDto>(this as EventDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.allDay, _this.allDay) || other.allDay == _this.allDay)&&(identical(other.datePrecision, _this.datePrecision) || other.datePrecision == _this.datePrecision)&&(identical(other.tentative, _this.tentative) || other.tentative == _this.tentative)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.signupUrl, _this.signupUrl) || other.signupUrl == _this.signupUrl)&&(identical(other.free, _this.free) || other.free == _this.free)&&(identical(other.attending, _this.attending) || other.attending == _this.attending)&&(identical(other.attendeesCount, _this.attendeesCount) || other.attendeesCount == _this.attendeesCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EventDto;
  return Object.hash(runtimeType,_this.id,_this.title,_this.startsAt,_this.endsAt,_this.allDay,_this.datePrecision,_this.tentative,_this.category,_this.location,_this.summary,_this.imageUrl,_this.signupUrl,_this.free,_this.attending,_this.attendeesCount);
}

@override
String toString() {
  final _this = this as EventDto;
  return 'EventDto(id: ${_this.id}, title: ${_this.title}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, allDay: ${_this.allDay}, datePrecision: ${_this.datePrecision}, tentative: ${_this.tentative}, category: ${_this.category}, location: ${_this.location}, summary: ${_this.summary}, imageUrl: ${_this.imageUrl}, signupUrl: ${_this.signupUrl}, free: ${_this.free}, attending: ${_this.attending}, attendeesCount: ${_this.attendeesCount})';
}


}

/// @nodoc
abstract mixin class $EventDtoCopyWith<$Res>  {
  factory $EventDtoCopyWith(EventDto value, $Res Function(EventDto) _then) = _$EventDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title,@JsonKey(name: 'starts_at') String startsAt,@JsonKey(name: 'ends_at', fromJson: readDate) DateTime? endsAt,@JsonKey(name: 'all_day', fromJson: _readBool) bool? allDay,@JsonKey(name: 'date_precision', fromJson: readString) String? datePrecision, bool tentative,@JsonKey(fromJson: readString) String? category, String? location, String? summary,@JsonKey(name: 'image_url', fromJson: readUri) Uri? imageUrl,@JsonKey(name: 'signup_url', fromJson: readUri) Uri? signupUrl, bool free, bool attending,@JsonKey(name: 'attendees_count', fromJson: _readCount) int? attendeesCount
});




}
/// @nodoc
class _$EventDtoCopyWithImpl<$Res>
    implements $EventDtoCopyWith<$Res> {
  _$EventDtoCopyWithImpl(this._self, this._then);

  final EventDto _self;
  final $Res Function(EventDto) _then;

/// Create a copy of EventDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? endsAt = freezed,Object? allDay = freezed,Object? datePrecision = freezed,Object? tentative = null,Object? category = freezed,Object? location = freezed,Object? summary = freezed,Object? imageUrl = freezed,Object? signupUrl = freezed,Object? free = null,Object? attending = null,Object? attendeesCount = freezed,}) {
  return _then(EventDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: freezed == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool?,datePrecision: freezed == datePrecision ? _self.datePrecision : datePrecision // ignore: cast_nullable_to_non_nullable
as String?,tentative: null == tentative ? _self.tentative : tentative // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,signupUrl: freezed == signupUrl ? _self.signupUrl : signupUrl // ignore: cast_nullable_to_non_nullable
as Uri?,free: null == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as bool,attending: null == attending ? _self.attending : attending // ignore: cast_nullable_to_non_nullable
as bool,attendeesCount: freezed == attendeesCount ? _self.attendeesCount : attendeesCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventDto].
extension EventDtoPatterns on EventDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventDto value)  $default,){
final _that = this;
switch (_that) {
case _EventDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventDto value)?  $default,){
final _that = this;
switch (_that) {
case _EventDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'starts_at')  String startsAt, @JsonKey(name: 'ends_at', fromJson: readDate)  DateTime? endsAt, @JsonKey(name: 'all_day', fromJson: _readBool)  bool? allDay, @JsonKey(name: 'date_precision', fromJson: readString)  String? datePrecision,  bool tentative, @JsonKey(fromJson: readString)  String? category,  String? location,  String? summary, @JsonKey(name: 'image_url', fromJson: readUri)  Uri? imageUrl, @JsonKey(name: 'signup_url', fromJson: readUri)  Uri? signupUrl,  bool free,  bool attending, @JsonKey(name: 'attendees_count', fromJson: _readCount)  int? attendeesCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventDto() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.allDay,_that.datePrecision,_that.tentative,_that.category,_that.location,_that.summary,_that.imageUrl,_that.signupUrl,_that.free,_that.attending,_that.attendeesCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'starts_at')  String startsAt, @JsonKey(name: 'ends_at', fromJson: readDate)  DateTime? endsAt, @JsonKey(name: 'all_day', fromJson: _readBool)  bool? allDay, @JsonKey(name: 'date_precision', fromJson: readString)  String? datePrecision,  bool tentative, @JsonKey(fromJson: readString)  String? category,  String? location,  String? summary, @JsonKey(name: 'image_url', fromJson: readUri)  Uri? imageUrl, @JsonKey(name: 'signup_url', fromJson: readUri)  Uri? signupUrl,  bool free,  bool attending, @JsonKey(name: 'attendees_count', fromJson: _readCount)  int? attendeesCount)  $default,) {final _that = this;
switch (_that) {
case _EventDto():
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.allDay,_that.datePrecision,_that.tentative,_that.category,_that.location,_that.summary,_that.imageUrl,_that.signupUrl,_that.free,_that.attending,_that.attendeesCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title, @JsonKey(name: 'starts_at')  String startsAt, @JsonKey(name: 'ends_at', fromJson: readDate)  DateTime? endsAt, @JsonKey(name: 'all_day', fromJson: _readBool)  bool? allDay, @JsonKey(name: 'date_precision', fromJson: readString)  String? datePrecision,  bool tentative, @JsonKey(fromJson: readString)  String? category,  String? location,  String? summary, @JsonKey(name: 'image_url', fromJson: readUri)  Uri? imageUrl, @JsonKey(name: 'signup_url', fromJson: readUri)  Uri? signupUrl,  bool free,  bool attending, @JsonKey(name: 'attendees_count', fromJson: _readCount)  int? attendeesCount)?  $default,) {final _that = this;
switch (_that) {
case _EventDto() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.allDay,_that.datePrecision,_that.tentative,_that.category,_that.location,_that.summary,_that.imageUrl,_that.signupUrl,_that.free,_that.attending,_that.attendeesCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _EventDto extends EventDto {
  const _EventDto({required this.id, required this.title, @JsonKey(name: 'starts_at') required this.startsAt, @JsonKey(name: 'ends_at', fromJson: readDate) this.endsAt, @JsonKey(name: 'all_day', fromJson: _readBool) this.allDay, @JsonKey(name: 'date_precision', fromJson: readString) this.datePrecision, this.tentative = false, @JsonKey(fromJson: readString) this.category, this.location, this.summary, @JsonKey(name: 'image_url', fromJson: readUri) this.imageUrl, @JsonKey(name: 'signup_url', fromJson: readUri) this.signupUrl, this.free = false, this.attending = false, @JsonKey(name: 'attendees_count', fromJson: _readCount) this.attendeesCount}): super._();
  factory _EventDto.fromJson(Map<String, dynamic> json) => _$EventDtoFromJson(json);

@override final  String id;
@override final  String title;
@override@JsonKey(name: 'starts_at') final  String startsAt;
@override@JsonKey(name: 'ends_at', fromJson: readDate) final  DateTime? endsAt;
@override@JsonKey(name: 'all_day', fromJson: _readBool) final  bool? allDay;
@override@JsonKey(name: 'date_precision', fromJson: readString) final  String? datePrecision;
@override@JsonKey() final  bool tentative;
@override@JsonKey(fromJson: readString) final  String? category;
@override final  String? location;
@override final  String? summary;
@override@JsonKey(name: 'image_url', fromJson: readUri) final  Uri? imageUrl;
@override@JsonKey(name: 'signup_url', fromJson: readUri) final  Uri? signupUrl;
@override@JsonKey() final  bool free;
@override@JsonKey() final  bool attending;
@override@JsonKey(name: 'attendees_count', fromJson: _readCount) final  int? attendeesCount;

/// Create a copy of EventDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventDtoCopyWith<_EventDto> get copyWith => __$EventDtoCopyWithImpl<_EventDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.allDay, allDay) || other.allDay == allDay)&&(identical(other.datePrecision, datePrecision) || other.datePrecision == datePrecision)&&(identical(other.tentative, tentative) || other.tentative == tentative)&&(identical(other.category, category) || other.category == category)&&(identical(other.location, location) || other.location == location)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.signupUrl, signupUrl) || other.signupUrl == signupUrl)&&(identical(other.free, free) || other.free == free)&&(identical(other.attending, attending) || other.attending == attending)&&(identical(other.attendeesCount, attendeesCount) || other.attendeesCount == attendeesCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,startsAt,endsAt,allDay,datePrecision,tentative,category,location,summary,imageUrl,signupUrl,free,attending,attendeesCount);
}

@override
String toString() {
    return 'EventDto(id: $id, title: $title, startsAt: $startsAt, endsAt: $endsAt, allDay: $allDay, datePrecision: $datePrecision, tentative: $tentative, category: $category, location: $location, summary: $summary, imageUrl: $imageUrl, signupUrl: $signupUrl, free: $free, attending: $attending, attendeesCount: $attendeesCount)';
}


}

/// @nodoc
abstract mixin class _$EventDtoCopyWith<$Res> implements $EventDtoCopyWith<$Res> {
  factory _$EventDtoCopyWith(_EventDto value, $Res Function(_EventDto) _then) = __$EventDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title,@JsonKey(name: 'starts_at') String startsAt,@JsonKey(name: 'ends_at', fromJson: readDate) DateTime? endsAt,@JsonKey(name: 'all_day', fromJson: _readBool) bool? allDay,@JsonKey(name: 'date_precision', fromJson: readString) String? datePrecision, bool tentative,@JsonKey(fromJson: readString) String? category, String? location, String? summary,@JsonKey(name: 'image_url', fromJson: readUri) Uri? imageUrl,@JsonKey(name: 'signup_url', fromJson: readUri) Uri? signupUrl, bool free, bool attending,@JsonKey(name: 'attendees_count', fromJson: _readCount) int? attendeesCount
});




}
/// @nodoc
class __$EventDtoCopyWithImpl<$Res>
    implements _$EventDtoCopyWith<$Res> {
  __$EventDtoCopyWithImpl(this._self, this._then);

  final _EventDto _self;
  final $Res Function(_EventDto) _then;

/// Create a copy of EventDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? endsAt = freezed,Object? allDay = freezed,Object? datePrecision = freezed,Object? tentative = null,Object? category = freezed,Object? location = freezed,Object? summary = freezed,Object? imageUrl = freezed,Object? signupUrl = freezed,Object? free = null,Object? attending = null,Object? attendeesCount = freezed,}) {
  return _then(_EventDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: freezed == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool?,datePrecision: freezed == datePrecision ? _self.datePrecision : datePrecision // ignore: cast_nullable_to_non_nullable
as String?,tentative: null == tentative ? _self.tentative : tentative // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,signupUrl: freezed == signupUrl ? _self.signupUrl : signupUrl // ignore: cast_nullable_to_non_nullable
as Uri?,free: null == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as bool,attending: null == attending ? _self.attending : attending // ignore: cast_nullable_to_non_nullable
as bool,attendeesCount: freezed == attendeesCount ? _self.attendeesCount : attendeesCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
