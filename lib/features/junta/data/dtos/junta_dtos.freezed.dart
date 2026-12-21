// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'junta_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JuntaSummaryDto {

@JsonKey(name: 'members_count', fromJson: readIntOrZero) int get membersCount;@JsonKey(name: 'pending_approvals', fromJson: readIntOrZero) int get pendingApprovals;@JsonKey(name: 'renewals_due', fromJson: readIntOrZero) int get renewalsDue;@JsonKey(name: 'seats_used', fromJson: readIntOrZero) int get seatsUsed;@JsonKey(name: 'seats_total', fromJson: readIntOrZero) int get seatsTotal;
/// Create a copy of JuntaSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JuntaSummaryDtoCopyWith<JuntaSummaryDto> get copyWith => _$JuntaSummaryDtoCopyWithImpl<JuntaSummaryDto>(this as JuntaSummaryDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JuntaSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JuntaSummaryDto&&(identical(other.membersCount, _this.membersCount) || other.membersCount == _this.membersCount)&&(identical(other.pendingApprovals, _this.pendingApprovals) || other.pendingApprovals == _this.pendingApprovals)&&(identical(other.renewalsDue, _this.renewalsDue) || other.renewalsDue == _this.renewalsDue)&&(identical(other.seatsUsed, _this.seatsUsed) || other.seatsUsed == _this.seatsUsed)&&(identical(other.seatsTotal, _this.seatsTotal) || other.seatsTotal == _this.seatsTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JuntaSummaryDto;
  return Object.hash(runtimeType,_this.membersCount,_this.pendingApprovals,_this.renewalsDue,_this.seatsUsed,_this.seatsTotal);
}

@override
String toString() {
  final _this = this as JuntaSummaryDto;
  return 'JuntaSummaryDto(membersCount: ${_this.membersCount}, pendingApprovals: ${_this.pendingApprovals}, renewalsDue: ${_this.renewalsDue}, seatsUsed: ${_this.seatsUsed}, seatsTotal: ${_this.seatsTotal})';
}


}

/// @nodoc
abstract mixin class $JuntaSummaryDtoCopyWith<$Res>  {
  factory $JuntaSummaryDtoCopyWith(JuntaSummaryDto value, $Res Function(JuntaSummaryDto) _then) = _$JuntaSummaryDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'members_count', fromJson: readIntOrZero) int membersCount,@JsonKey(name: 'pending_approvals', fromJson: readIntOrZero) int pendingApprovals,@JsonKey(name: 'renewals_due', fromJson: readIntOrZero) int renewalsDue,@JsonKey(name: 'seats_used', fromJson: readIntOrZero) int seatsUsed,@JsonKey(name: 'seats_total', fromJson: readIntOrZero) int seatsTotal
});




}
/// @nodoc
class _$JuntaSummaryDtoCopyWithImpl<$Res>
    implements $JuntaSummaryDtoCopyWith<$Res> {
  _$JuntaSummaryDtoCopyWithImpl(this._self, this._then);

  final JuntaSummaryDto _self;
  final $Res Function(JuntaSummaryDto) _then;

/// Create a copy of JuntaSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? membersCount = null,Object? pendingApprovals = null,Object? renewalsDue = null,Object? seatsUsed = null,Object? seatsTotal = null,}) {
  return _then(JuntaSummaryDto(
membersCount: null == membersCount ? _self.membersCount : membersCount // ignore: cast_nullable_to_non_nullable
as int,pendingApprovals: null == pendingApprovals ? _self.pendingApprovals : pendingApprovals // ignore: cast_nullable_to_non_nullable
as int,renewalsDue: null == renewalsDue ? _self.renewalsDue : renewalsDue // ignore: cast_nullable_to_non_nullable
as int,seatsUsed: null == seatsUsed ? _self.seatsUsed : seatsUsed // ignore: cast_nullable_to_non_nullable
as int,seatsTotal: null == seatsTotal ? _self.seatsTotal : seatsTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [JuntaSummaryDto].
extension JuntaSummaryDtoPatterns on JuntaSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JuntaSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JuntaSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JuntaSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _JuntaSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JuntaSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _JuntaSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'members_count', fromJson: readIntOrZero)  int membersCount, @JsonKey(name: 'pending_approvals', fromJson: readIntOrZero)  int pendingApprovals, @JsonKey(name: 'renewals_due', fromJson: readIntOrZero)  int renewalsDue, @JsonKey(name: 'seats_used', fromJson: readIntOrZero)  int seatsUsed, @JsonKey(name: 'seats_total', fromJson: readIntOrZero)  int seatsTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JuntaSummaryDto() when $default != null:
return $default(_that.membersCount,_that.pendingApprovals,_that.renewalsDue,_that.seatsUsed,_that.seatsTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'members_count', fromJson: readIntOrZero)  int membersCount, @JsonKey(name: 'pending_approvals', fromJson: readIntOrZero)  int pendingApprovals, @JsonKey(name: 'renewals_due', fromJson: readIntOrZero)  int renewalsDue, @JsonKey(name: 'seats_used', fromJson: readIntOrZero)  int seatsUsed, @JsonKey(name: 'seats_total', fromJson: readIntOrZero)  int seatsTotal)  $default,) {final _that = this;
switch (_that) {
case _JuntaSummaryDto():
return $default(_that.membersCount,_that.pendingApprovals,_that.renewalsDue,_that.seatsUsed,_that.seatsTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'members_count', fromJson: readIntOrZero)  int membersCount, @JsonKey(name: 'pending_approvals', fromJson: readIntOrZero)  int pendingApprovals, @JsonKey(name: 'renewals_due', fromJson: readIntOrZero)  int renewalsDue, @JsonKey(name: 'seats_used', fromJson: readIntOrZero)  int seatsUsed, @JsonKey(name: 'seats_total', fromJson: readIntOrZero)  int seatsTotal)?  $default,) {final _that = this;
switch (_that) {
case _JuntaSummaryDto() when $default != null:
return $default(_that.membersCount,_that.pendingApprovals,_that.renewalsDue,_that.seatsUsed,_that.seatsTotal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JuntaSummaryDto extends JuntaSummaryDto {
  const _JuntaSummaryDto({@JsonKey(name: 'members_count', fromJson: readIntOrZero) this.membersCount = 0, @JsonKey(name: 'pending_approvals', fromJson: readIntOrZero) this.pendingApprovals = 0, @JsonKey(name: 'renewals_due', fromJson: readIntOrZero) this.renewalsDue = 0, @JsonKey(name: 'seats_used', fromJson: readIntOrZero) this.seatsUsed = 0, @JsonKey(name: 'seats_total', fromJson: readIntOrZero) this.seatsTotal = 0}): super._();
  factory _JuntaSummaryDto.fromJson(Map<String, dynamic> json) => _$JuntaSummaryDtoFromJson(json);

@override@JsonKey(name: 'members_count', fromJson: readIntOrZero) final  int membersCount;
@override@JsonKey(name: 'pending_approvals', fromJson: readIntOrZero) final  int pendingApprovals;
@override@JsonKey(name: 'renewals_due', fromJson: readIntOrZero) final  int renewalsDue;
@override@JsonKey(name: 'seats_used', fromJson: readIntOrZero) final  int seatsUsed;
@override@JsonKey(name: 'seats_total', fromJson: readIntOrZero) final  int seatsTotal;

/// Create a copy of JuntaSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JuntaSummaryDtoCopyWith<_JuntaSummaryDto> get copyWith => __$JuntaSummaryDtoCopyWithImpl<_JuntaSummaryDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JuntaSummaryDto&&(identical(other.membersCount, membersCount) || other.membersCount == membersCount)&&(identical(other.pendingApprovals, pendingApprovals) || other.pendingApprovals == pendingApprovals)&&(identical(other.renewalsDue, renewalsDue) || other.renewalsDue == renewalsDue)&&(identical(other.seatsUsed, seatsUsed) || other.seatsUsed == seatsUsed)&&(identical(other.seatsTotal, seatsTotal) || other.seatsTotal == seatsTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,membersCount,pendingApprovals,renewalsDue,seatsUsed,seatsTotal);
}

@override
String toString() {
    return 'JuntaSummaryDto(membersCount: $membersCount, pendingApprovals: $pendingApprovals, renewalsDue: $renewalsDue, seatsUsed: $seatsUsed, seatsTotal: $seatsTotal)';
}


}

/// @nodoc
abstract mixin class _$JuntaSummaryDtoCopyWith<$Res> implements $JuntaSummaryDtoCopyWith<$Res> {
  factory _$JuntaSummaryDtoCopyWith(_JuntaSummaryDto value, $Res Function(_JuntaSummaryDto) _then) = __$JuntaSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'members_count', fromJson: readIntOrZero) int membersCount,@JsonKey(name: 'pending_approvals', fromJson: readIntOrZero) int pendingApprovals,@JsonKey(name: 'renewals_due', fromJson: readIntOrZero) int renewalsDue,@JsonKey(name: 'seats_used', fromJson: readIntOrZero) int seatsUsed,@JsonKey(name: 'seats_total', fromJson: readIntOrZero) int seatsTotal
});




}
/// @nodoc
class __$JuntaSummaryDtoCopyWithImpl<$Res>
    implements _$JuntaSummaryDtoCopyWith<$Res> {
  __$JuntaSummaryDtoCopyWithImpl(this._self, this._then);

  final _JuntaSummaryDto _self;
  final $Res Function(_JuntaSummaryDto) _then;

/// Create a copy of JuntaSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? membersCount = null,Object? pendingApprovals = null,Object? renewalsDue = null,Object? seatsUsed = null,Object? seatsTotal = null,}) {
  return _then(_JuntaSummaryDto(
membersCount: null == membersCount ? _self.membersCount : membersCount // ignore: cast_nullable_to_non_nullable
as int,pendingApprovals: null == pendingApprovals ? _self.pendingApprovals : pendingApprovals // ignore: cast_nullable_to_non_nullable
as int,renewalsDue: null == renewalsDue ? _self.renewalsDue : renewalsDue // ignore: cast_nullable_to_non_nullable
as int,seatsUsed: null == seatsUsed ? _self.seatsUsed : seatsUsed // ignore: cast_nullable_to_non_nullable
as int,seatsTotal: null == seatsTotal ? _self.seatsTotal : seatsTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PendingApprovalDto {

 String get id;@JsonKey(name: 'first_name') String get firstName;@JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero) int get paidHoursAgo;@JsonKey(name: 'hours_left', fromJson: readIntOrZero) int get hoursLeft;
/// Create a copy of PendingApprovalDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingApprovalDtoCopyWith<PendingApprovalDto> get copyWith => _$PendingApprovalDtoCopyWithImpl<PendingApprovalDto>(this as PendingApprovalDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingApprovalDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingApprovalDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.paidHoursAgo, _this.paidHoursAgo) || other.paidHoursAgo == _this.paidHoursAgo)&&(identical(other.hoursLeft, _this.hoursLeft) || other.hoursLeft == _this.hoursLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PendingApprovalDto;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.paidHoursAgo,_this.hoursLeft);
}

@override
String toString() {
  final _this = this as PendingApprovalDto;
  return 'PendingApprovalDto(id: ${_this.id}, firstName: ${_this.firstName}, paidHoursAgo: ${_this.paidHoursAgo}, hoursLeft: ${_this.hoursLeft})';
}


}

/// @nodoc
abstract mixin class $PendingApprovalDtoCopyWith<$Res>  {
  factory $PendingApprovalDtoCopyWith(PendingApprovalDto value, $Res Function(PendingApprovalDto) _then) = _$PendingApprovalDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'first_name') String firstName,@JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero) int paidHoursAgo,@JsonKey(name: 'hours_left', fromJson: readIntOrZero) int hoursLeft
});




}
/// @nodoc
class _$PendingApprovalDtoCopyWithImpl<$Res>
    implements $PendingApprovalDtoCopyWith<$Res> {
  _$PendingApprovalDtoCopyWithImpl(this._self, this._then);

  final PendingApprovalDto _self;
  final $Res Function(PendingApprovalDto) _then;

/// Create a copy of PendingApprovalDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? paidHoursAgo = null,Object? hoursLeft = null,}) {
  return _then(PendingApprovalDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,paidHoursAgo: null == paidHoursAgo ? _self.paidHoursAgo : paidHoursAgo // ignore: cast_nullable_to_non_nullable
as int,hoursLeft: null == hoursLeft ? _self.hoursLeft : hoursLeft // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingApprovalDto].
extension PendingApprovalDtoPatterns on PendingApprovalDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingApprovalDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingApprovalDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingApprovalDto value)  $default,){
final _that = this;
switch (_that) {
case _PendingApprovalDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingApprovalDto value)?  $default,){
final _that = this;
switch (_that) {
case _PendingApprovalDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'first_name')  String firstName, @JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero)  int paidHoursAgo, @JsonKey(name: 'hours_left', fromJson: readIntOrZero)  int hoursLeft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingApprovalDto() when $default != null:
return $default(_that.id,_that.firstName,_that.paidHoursAgo,_that.hoursLeft);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'first_name')  String firstName, @JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero)  int paidHoursAgo, @JsonKey(name: 'hours_left', fromJson: readIntOrZero)  int hoursLeft)  $default,) {final _that = this;
switch (_that) {
case _PendingApprovalDto():
return $default(_that.id,_that.firstName,_that.paidHoursAgo,_that.hoursLeft);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'first_name')  String firstName, @JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero)  int paidHoursAgo, @JsonKey(name: 'hours_left', fromJson: readIntOrZero)  int hoursLeft)?  $default,) {final _that = this;
switch (_that) {
case _PendingApprovalDto() when $default != null:
return $default(_that.id,_that.firstName,_that.paidHoursAgo,_that.hoursLeft);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PendingApprovalDto extends PendingApprovalDto {
  const _PendingApprovalDto({this.id = '', @JsonKey(name: 'first_name') this.firstName = '', @JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero) this.paidHoursAgo = 0, @JsonKey(name: 'hours_left', fromJson: readIntOrZero) this.hoursLeft = 0}): super._();
  factory _PendingApprovalDto.fromJson(Map<String, dynamic> json) => _$PendingApprovalDtoFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey(name: 'first_name') final  String firstName;
@override@JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero) final  int paidHoursAgo;
@override@JsonKey(name: 'hours_left', fromJson: readIntOrZero) final  int hoursLeft;

/// Create a copy of PendingApprovalDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingApprovalDtoCopyWith<_PendingApprovalDto> get copyWith => __$PendingApprovalDtoCopyWithImpl<_PendingApprovalDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingApprovalDto&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.paidHoursAgo, paidHoursAgo) || other.paidHoursAgo == paidHoursAgo)&&(identical(other.hoursLeft, hoursLeft) || other.hoursLeft == hoursLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,paidHoursAgo,hoursLeft);
}

@override
String toString() {
    return 'PendingApprovalDto(id: $id, firstName: $firstName, paidHoursAgo: $paidHoursAgo, hoursLeft: $hoursLeft)';
}


}

/// @nodoc
abstract mixin class _$PendingApprovalDtoCopyWith<$Res> implements $PendingApprovalDtoCopyWith<$Res> {
  factory _$PendingApprovalDtoCopyWith(_PendingApprovalDto value, $Res Function(_PendingApprovalDto) _then) = __$PendingApprovalDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'first_name') String firstName,@JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero) int paidHoursAgo,@JsonKey(name: 'hours_left', fromJson: readIntOrZero) int hoursLeft
});




}
/// @nodoc
class __$PendingApprovalDtoCopyWithImpl<$Res>
    implements _$PendingApprovalDtoCopyWith<$Res> {
  __$PendingApprovalDtoCopyWithImpl(this._self, this._then);

  final _PendingApprovalDto _self;
  final $Res Function(_PendingApprovalDto) _then;

/// Create a copy of PendingApprovalDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? paidHoursAgo = null,Object? hoursLeft = null,}) {
  return _then(_PendingApprovalDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,paidHoursAgo: null == paidHoursAgo ? _self.paidHoursAgo : paidHoursAgo // ignore: cast_nullable_to_non_nullable
as int,hoursLeft: null == hoursLeft ? _self.hoursLeft : hoursLeft // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ServiceHealthDto {

 String get name; bool get ok;
/// Create a copy of ServiceHealthDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceHealthDtoCopyWith<ServiceHealthDto> get copyWith => _$ServiceHealthDtoCopyWithImpl<ServiceHealthDto>(this as ServiceHealthDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceHealthDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceHealthDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ok, _this.ok) || other.ok == _this.ok));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceHealthDto;
  return Object.hash(runtimeType,_this.name,_this.ok);
}

@override
String toString() {
  final _this = this as ServiceHealthDto;
  return 'ServiceHealthDto(name: ${_this.name}, ok: ${_this.ok})';
}


}

/// @nodoc
abstract mixin class $ServiceHealthDtoCopyWith<$Res>  {
  factory $ServiceHealthDtoCopyWith(ServiceHealthDto value, $Res Function(ServiceHealthDto) _then) = _$ServiceHealthDtoCopyWithImpl;
@useResult
$Res call({
 String name, bool ok
});




}
/// @nodoc
class _$ServiceHealthDtoCopyWithImpl<$Res>
    implements $ServiceHealthDtoCopyWith<$Res> {
  _$ServiceHealthDtoCopyWithImpl(this._self, this._then);

  final ServiceHealthDto _self;
  final $Res Function(ServiceHealthDto) _then;

/// Create a copy of ServiceHealthDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? ok = null,}) {
  return _then(ServiceHealthDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceHealthDto].
extension ServiceHealthDtoPatterns on ServiceHealthDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceHealthDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceHealthDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceHealthDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceHealthDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceHealthDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceHealthDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  bool ok)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceHealthDto() when $default != null:
return $default(_that.name,_that.ok);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  bool ok)  $default,) {final _that = this;
switch (_that) {
case _ServiceHealthDto():
return $default(_that.name,_that.ok);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  bool ok)?  $default,) {final _that = this;
switch (_that) {
case _ServiceHealthDto() when $default != null:
return $default(_that.name,_that.ok);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ServiceHealthDto extends ServiceHealthDto {
  const _ServiceHealthDto({this.name = '', this.ok = false}): super._();
  factory _ServiceHealthDto.fromJson(Map<String, dynamic> json) => _$ServiceHealthDtoFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  bool ok;

/// Create a copy of ServiceHealthDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceHealthDtoCopyWith<_ServiceHealthDto> get copyWith => __$ServiceHealthDtoCopyWithImpl<_ServiceHealthDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceHealthDto&&(identical(other.name, name) || other.name == name)&&(identical(other.ok, ok) || other.ok == ok));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,ok);
}

@override
String toString() {
    return 'ServiceHealthDto(name: $name, ok: $ok)';
}


}

/// @nodoc
abstract mixin class _$ServiceHealthDtoCopyWith<$Res> implements $ServiceHealthDtoCopyWith<$Res> {
  factory _$ServiceHealthDtoCopyWith(_ServiceHealthDto value, $Res Function(_ServiceHealthDto) _then) = __$ServiceHealthDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, bool ok
});




}
/// @nodoc
class __$ServiceHealthDtoCopyWithImpl<$Res>
    implements _$ServiceHealthDtoCopyWith<$Res> {
  __$ServiceHealthDtoCopyWithImpl(this._self, this._then);

  final _ServiceHealthDto _self;
  final $Res Function(_ServiceHealthDto) _then;

/// Create a copy of ServiceHealthDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? ok = null,}) {
  return _then(_ServiceHealthDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
