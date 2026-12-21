// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mt_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MtEvent {

 String get id; String get title; DateTime get startsAt; EventCategory get category;/// Last moment of the event. For an all-day event, the last day
/// (inclusive); its time does not matter.
 DateTime? get endsAt;/// The source gives only dates, no time: show no "00:00".
 bool get allDay; String? get location; String? get summary; Uri? get imageUrl;/// Where to sign up when the event is not signed up in the app
/// (Eventbrite, a form). Null means the RSVP is native.
 Uri? get signupUrl; bool get free; bool get attending;/// Null when nobody knows (sign-up happens outside the app).
 int? get attendeesCount;/// The organisers have not confirmed the date yet ("por confirmar" on
/// multitecua.com).
 bool get tentative;/// The source gives only a month (`2027-01`): [startsAt] is its first
/// day, which must never be shown as the day.
 bool get monthOnly;
/// Create a copy of MtEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MtEventCopyWith<MtEvent> get copyWith => _$MtEventCopyWithImpl<MtEvent>(this as MtEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MtEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MtEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.allDay, _this.allDay) || other.allDay == _this.allDay)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.signupUrl, _this.signupUrl) || other.signupUrl == _this.signupUrl)&&(identical(other.free, _this.free) || other.free == _this.free)&&(identical(other.attending, _this.attending) || other.attending == _this.attending)&&(identical(other.attendeesCount, _this.attendeesCount) || other.attendeesCount == _this.attendeesCount)&&(identical(other.tentative, _this.tentative) || other.tentative == _this.tentative)&&(identical(other.monthOnly, _this.monthOnly) || other.monthOnly == _this.monthOnly));
}


@override
int get hashCode {
  final _this = this as MtEvent;
  return Object.hash(runtimeType,_this.id,_this.title,_this.startsAt,_this.category,_this.endsAt,_this.allDay,_this.location,_this.summary,_this.imageUrl,_this.signupUrl,_this.free,_this.attending,_this.attendeesCount,_this.tentative,_this.monthOnly);
}

@override
String toString() {
  final _this = this as MtEvent;
  return 'MtEvent(id: ${_this.id}, title: ${_this.title}, startsAt: ${_this.startsAt}, category: ${_this.category}, endsAt: ${_this.endsAt}, allDay: ${_this.allDay}, location: ${_this.location}, summary: ${_this.summary}, imageUrl: ${_this.imageUrl}, signupUrl: ${_this.signupUrl}, free: ${_this.free}, attending: ${_this.attending}, attendeesCount: ${_this.attendeesCount}, tentative: ${_this.tentative}, monthOnly: ${_this.monthOnly})';
}


}

/// @nodoc
abstract mixin class $MtEventCopyWith<$Res>  {
  factory $MtEventCopyWith(MtEvent value, $Res Function(MtEvent) _then) = _$MtEventCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime startsAt, EventCategory category, DateTime? endsAt, bool allDay, String? location, String? summary, Uri? imageUrl, Uri? signupUrl, bool free, bool attending, int? attendeesCount, bool tentative, bool monthOnly
});




}
/// @nodoc
class _$MtEventCopyWithImpl<$Res>
    implements $MtEventCopyWith<$Res> {
  _$MtEventCopyWithImpl(this._self, this._then);

  final MtEvent _self;
  final $Res Function(MtEvent) _then;

/// Create a copy of MtEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? category = null,Object? endsAt = freezed,Object? allDay = null,Object? location = freezed,Object? summary = freezed,Object? imageUrl = freezed,Object? signupUrl = freezed,Object? free = null,Object? attending = null,Object? attendeesCount = freezed,Object? tentative = null,Object? monthOnly = null,}) {
  return _then(MtEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as EventCategory,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,signupUrl: freezed == signupUrl ? _self.signupUrl : signupUrl // ignore: cast_nullable_to_non_nullable
as Uri?,free: null == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as bool,attending: null == attending ? _self.attending : attending // ignore: cast_nullable_to_non_nullable
as bool,attendeesCount: freezed == attendeesCount ? _self.attendeesCount : attendeesCount // ignore: cast_nullable_to_non_nullable
as int?,tentative: null == tentative ? _self.tentative : tentative // ignore: cast_nullable_to_non_nullable
as bool,monthOnly: null == monthOnly ? _self.monthOnly : monthOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MtEvent].
extension MtEventPatterns on MtEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MtEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MtEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MtEvent value)  $default,){
final _that = this;
switch (_that) {
case _MtEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MtEvent value)?  $default,){
final _that = this;
switch (_that) {
case _MtEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt,  EventCategory category,  DateTime? endsAt,  bool allDay,  String? location,  String? summary,  Uri? imageUrl,  Uri? signupUrl,  bool free,  bool attending,  int? attendeesCount,  bool tentative,  bool monthOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MtEvent() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.category,_that.endsAt,_that.allDay,_that.location,_that.summary,_that.imageUrl,_that.signupUrl,_that.free,_that.attending,_that.attendeesCount,_that.tentative,_that.monthOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt,  EventCategory category,  DateTime? endsAt,  bool allDay,  String? location,  String? summary,  Uri? imageUrl,  Uri? signupUrl,  bool free,  bool attending,  int? attendeesCount,  bool tentative,  bool monthOnly)  $default,) {final _that = this;
switch (_that) {
case _MtEvent():
return $default(_that.id,_that.title,_that.startsAt,_that.category,_that.endsAt,_that.allDay,_that.location,_that.summary,_that.imageUrl,_that.signupUrl,_that.free,_that.attending,_that.attendeesCount,_that.tentative,_that.monthOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime startsAt,  EventCategory category,  DateTime? endsAt,  bool allDay,  String? location,  String? summary,  Uri? imageUrl,  Uri? signupUrl,  bool free,  bool attending,  int? attendeesCount,  bool tentative,  bool monthOnly)?  $default,) {final _that = this;
switch (_that) {
case _MtEvent() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.category,_that.endsAt,_that.allDay,_that.location,_that.summary,_that.imageUrl,_that.signupUrl,_that.free,_that.attending,_that.attendeesCount,_that.tentative,_that.monthOnly);case _:
  return null;

}
}

}

/// @nodoc


class _MtEvent extends MtEvent {
  const _MtEvent({required this.id, required this.title, required this.startsAt, required this.category, this.endsAt, this.allDay = false, this.location, this.summary, this.imageUrl, this.signupUrl, this.free = false, this.attending = false, this.attendeesCount, this.tentative = false, this.monthOnly = false}): super._();
  

@override final  String id;
@override final  String title;
@override final  DateTime startsAt;
@override final  EventCategory category;
/// Last moment of the event. For an all-day event, the last day
/// (inclusive); its time does not matter.
@override final  DateTime? endsAt;
/// The source gives only dates, no time: show no "00:00".
@override@JsonKey() final  bool allDay;
@override final  String? location;
@override final  String? summary;
@override final  Uri? imageUrl;
/// Where to sign up when the event is not signed up in the app
/// (Eventbrite, a form). Null means the RSVP is native.
@override final  Uri? signupUrl;
@override@JsonKey() final  bool free;
@override@JsonKey() final  bool attending;
/// Null when nobody knows (sign-up happens outside the app).
@override final  int? attendeesCount;
/// The organisers have not confirmed the date yet ("por confirmar" on
/// multitecua.com).
@override@JsonKey() final  bool tentative;
/// The source gives only a month (`2027-01`): [startsAt] is its first
/// day, which must never be shown as the day.
@override@JsonKey() final  bool monthOnly;

/// Create a copy of MtEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MtEventCopyWith<_MtEvent> get copyWith => __$MtEventCopyWithImpl<_MtEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MtEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.category, category) || other.category == category)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.allDay, allDay) || other.allDay == allDay)&&(identical(other.location, location) || other.location == location)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.signupUrl, signupUrl) || other.signupUrl == signupUrl)&&(identical(other.free, free) || other.free == free)&&(identical(other.attending, attending) || other.attending == attending)&&(identical(other.attendeesCount, attendeesCount) || other.attendeesCount == attendeesCount)&&(identical(other.tentative, tentative) || other.tentative == tentative)&&(identical(other.monthOnly, monthOnly) || other.monthOnly == monthOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,startsAt,category,endsAt,allDay,location,summary,imageUrl,signupUrl,free,attending,attendeesCount,tentative,monthOnly);
}

@override
String toString() {
    return 'MtEvent(id: $id, title: $title, startsAt: $startsAt, category: $category, endsAt: $endsAt, allDay: $allDay, location: $location, summary: $summary, imageUrl: $imageUrl, signupUrl: $signupUrl, free: $free, attending: $attending, attendeesCount: $attendeesCount, tentative: $tentative, monthOnly: $monthOnly)';
}


}

/// @nodoc
abstract mixin class _$MtEventCopyWith<$Res> implements $MtEventCopyWith<$Res> {
  factory _$MtEventCopyWith(_MtEvent value, $Res Function(_MtEvent) _then) = __$MtEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime startsAt, EventCategory category, DateTime? endsAt, bool allDay, String? location, String? summary, Uri? imageUrl, Uri? signupUrl, bool free, bool attending, int? attendeesCount, bool tentative, bool monthOnly
});




}
/// @nodoc
class __$MtEventCopyWithImpl<$Res>
    implements _$MtEventCopyWith<$Res> {
  __$MtEventCopyWithImpl(this._self, this._then);

  final _MtEvent _self;
  final $Res Function(_MtEvent) _then;

/// Create a copy of MtEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? category = null,Object? endsAt = freezed,Object? allDay = null,Object? location = freezed,Object? summary = freezed,Object? imageUrl = freezed,Object? signupUrl = freezed,Object? free = null,Object? attending = null,Object? attendeesCount = freezed,Object? tentative = null,Object? monthOnly = null,}) {
  return _then(_MtEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as EventCategory,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,signupUrl: freezed == signupUrl ? _self.signupUrl : signupUrl // ignore: cast_nullable_to_non_nullable
as Uri?,free: null == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as bool,attending: null == attending ? _self.attending : attending // ignore: cast_nullable_to_non_nullable
as bool,attendeesCount: freezed == attendeesCount ? _self.attendeesCount : attendeesCount // ignore: cast_nullable_to_non_nullable
as int?,tentative: null == tentative ? _self.tentative : tentative // ignore: cast_nullable_to_non_nullable
as bool,monthOnly: null == monthOnly ? _self.monthOnly : monthOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
