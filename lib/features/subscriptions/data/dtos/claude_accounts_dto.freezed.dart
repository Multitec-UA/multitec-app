// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'claude_accounts_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClaudeAccountsDto {

@JsonKey(fromJson: _parseSeats) List<ClaudeSeatDto> get seats;@JsonKey(name: 'month_total_cents', fromJson: readInt) int? get monthTotalCents;@JsonKey(fromJson: _parseUpcoming) List<ClaudeUpcomingDto> get upcoming;/// Keyed by the tier's wire name.
@JsonKey(fromJson: _parseTiers) Map<String, ClaudeTierOfferDto> get tiers;@JsonKey(name: 'can_add', readValue: readTrueAt) bool get canAdd;@JsonKey(name: 'add_blocked', fromJson: _parseBlocked) String? get addBlocked;@JsonKey(name: 'add_frees_on', fromJson: readDay) DateTime? get addFreesOn;@JsonKey(name: 'next_workspace', fromJson: _parseWorkspace) ClaudeWorkspaceDto? get nextWorkspace;/// Keyed by the tier's wire name.
@JsonKey(name: 'first_charge', fromJson: _parseFirstCharges) Map<String, ClaudeFirstChargeDto> get firstCharge;@JsonKey(fromJson: _parseCapacity) ClaudeCapacityDto? get capacity;
/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeAccountsDtoCopyWith<ClaudeAccountsDto> get copyWith => _$ClaudeAccountsDtoCopyWithImpl<ClaudeAccountsDto>(this as ClaudeAccountsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeAccountsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeAccountsDto&&const DeepCollectionEquality().equals(other.seats, _this.seats)&&(identical(other.monthTotalCents, _this.monthTotalCents) || other.monthTotalCents == _this.monthTotalCents)&&const DeepCollectionEquality().equals(other.upcoming, _this.upcoming)&&const DeepCollectionEquality().equals(other.tiers, _this.tiers)&&(identical(other.canAdd, _this.canAdd) || other.canAdd == _this.canAdd)&&(identical(other.addBlocked, _this.addBlocked) || other.addBlocked == _this.addBlocked)&&(identical(other.addFreesOn, _this.addFreesOn) || other.addFreesOn == _this.addFreesOn)&&(identical(other.nextWorkspace, _this.nextWorkspace) || other.nextWorkspace == _this.nextWorkspace)&&const DeepCollectionEquality().equals(other.firstCharge, _this.firstCharge)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeAccountsDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.seats),_this.monthTotalCents,const DeepCollectionEquality().hash(_this.upcoming),const DeepCollectionEquality().hash(_this.tiers),_this.canAdd,_this.addBlocked,_this.addFreesOn,_this.nextWorkspace,const DeepCollectionEquality().hash(_this.firstCharge),_this.capacity);
}

@override
String toString() {
  final _this = this as ClaudeAccountsDto;
  return 'ClaudeAccountsDto(seats: ${_this.seats}, monthTotalCents: ${_this.monthTotalCents}, upcoming: ${_this.upcoming}, tiers: ${_this.tiers}, canAdd: ${_this.canAdd}, addBlocked: ${_this.addBlocked}, addFreesOn: ${_this.addFreesOn}, nextWorkspace: ${_this.nextWorkspace}, firstCharge: ${_this.firstCharge}, capacity: ${_this.capacity})';
}


}

/// @nodoc
abstract mixin class $ClaudeAccountsDtoCopyWith<$Res>  {
  factory $ClaudeAccountsDtoCopyWith(ClaudeAccountsDto value, $Res Function(ClaudeAccountsDto) _then) = _$ClaudeAccountsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _parseSeats) List<ClaudeSeatDto> seats,@JsonKey(name: 'month_total_cents', fromJson: readInt) int? monthTotalCents,@JsonKey(fromJson: _parseUpcoming) List<ClaudeUpcomingDto> upcoming,@JsonKey(fromJson: _parseTiers) Map<String, ClaudeTierOfferDto> tiers,@JsonKey(name: 'can_add', readValue: readTrueAt) bool canAdd,@JsonKey(name: 'add_blocked', fromJson: _parseBlocked) String? addBlocked,@JsonKey(name: 'add_frees_on', fromJson: readDay) DateTime? addFreesOn,@JsonKey(name: 'next_workspace', fromJson: _parseWorkspace) ClaudeWorkspaceDto? nextWorkspace,@JsonKey(name: 'first_charge', fromJson: _parseFirstCharges) Map<String, ClaudeFirstChargeDto> firstCharge,@JsonKey(fromJson: _parseCapacity) ClaudeCapacityDto? capacity
});


$ClaudeWorkspaceDtoCopyWith<$Res>? get nextWorkspace;$ClaudeCapacityDtoCopyWith<$Res>? get capacity;

}
/// @nodoc
class _$ClaudeAccountsDtoCopyWithImpl<$Res>
    implements $ClaudeAccountsDtoCopyWith<$Res> {
  _$ClaudeAccountsDtoCopyWithImpl(this._self, this._then);

  final ClaudeAccountsDto _self;
  final $Res Function(ClaudeAccountsDto) _then;

/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seats = null,Object? monthTotalCents = freezed,Object? upcoming = null,Object? tiers = null,Object? canAdd = null,Object? addBlocked = freezed,Object? addFreesOn = freezed,Object? nextWorkspace = freezed,Object? firstCharge = null,Object? capacity = freezed,}) {
  return _then(ClaudeAccountsDto(
seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as List<ClaudeSeatDto>,monthTotalCents: freezed == monthTotalCents ? _self.monthTotalCents : monthTotalCents // ignore: cast_nullable_to_non_nullable
as int?,upcoming: null == upcoming ? _self.upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as List<ClaudeUpcomingDto>,tiers: null == tiers ? _self.tiers : tiers // ignore: cast_nullable_to_non_nullable
as Map<String, ClaudeTierOfferDto>,canAdd: null == canAdd ? _self.canAdd : canAdd // ignore: cast_nullable_to_non_nullable
as bool,addBlocked: freezed == addBlocked ? _self.addBlocked : addBlocked // ignore: cast_nullable_to_non_nullable
as String?,addFreesOn: freezed == addFreesOn ? _self.addFreesOn : addFreesOn // ignore: cast_nullable_to_non_nullable
as DateTime?,nextWorkspace: freezed == nextWorkspace ? _self.nextWorkspace : nextWorkspace // ignore: cast_nullable_to_non_nullable
as ClaudeWorkspaceDto?,firstCharge: null == firstCharge ? _self.firstCharge : firstCharge // ignore: cast_nullable_to_non_nullable
as Map<String, ClaudeFirstChargeDto>,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as ClaudeCapacityDto?,
  ));
}
/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeWorkspaceDtoCopyWith<$Res>? get nextWorkspace {
    if (_self.nextWorkspace == null) {
    return null;
  }

  return $ClaudeWorkspaceDtoCopyWith<$Res>(_self.nextWorkspace!, (value) {
    return _then(_self.copyWith(nextWorkspace: value));
  });
}/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeCapacityDtoCopyWith<$Res>? get capacity {
    if (_self.capacity == null) {
    return null;
  }

  return $ClaudeCapacityDtoCopyWith<$Res>(_self.capacity!, (value) {
    return _then(_self.copyWith(capacity: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClaudeAccountsDto].
extension ClaudeAccountsDtoPatterns on ClaudeAccountsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeAccountsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeAccountsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeAccountsDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeAccountsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeAccountsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeAccountsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseSeats)  List<ClaudeSeatDto> seats, @JsonKey(name: 'month_total_cents', fromJson: readInt)  int? monthTotalCents, @JsonKey(fromJson: _parseUpcoming)  List<ClaudeUpcomingDto> upcoming, @JsonKey(fromJson: _parseTiers)  Map<String, ClaudeTierOfferDto> tiers, @JsonKey(name: 'can_add', readValue: readTrueAt)  bool canAdd, @JsonKey(name: 'add_blocked', fromJson: _parseBlocked)  String? addBlocked, @JsonKey(name: 'add_frees_on', fromJson: readDay)  DateTime? addFreesOn, @JsonKey(name: 'next_workspace', fromJson: _parseWorkspace)  ClaudeWorkspaceDto? nextWorkspace, @JsonKey(name: 'first_charge', fromJson: _parseFirstCharges)  Map<String, ClaudeFirstChargeDto> firstCharge, @JsonKey(fromJson: _parseCapacity)  ClaudeCapacityDto? capacity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeAccountsDto() when $default != null:
return $default(_that.seats,_that.monthTotalCents,_that.upcoming,_that.tiers,_that.canAdd,_that.addBlocked,_that.addFreesOn,_that.nextWorkspace,_that.firstCharge,_that.capacity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseSeats)  List<ClaudeSeatDto> seats, @JsonKey(name: 'month_total_cents', fromJson: readInt)  int? monthTotalCents, @JsonKey(fromJson: _parseUpcoming)  List<ClaudeUpcomingDto> upcoming, @JsonKey(fromJson: _parseTiers)  Map<String, ClaudeTierOfferDto> tiers, @JsonKey(name: 'can_add', readValue: readTrueAt)  bool canAdd, @JsonKey(name: 'add_blocked', fromJson: _parseBlocked)  String? addBlocked, @JsonKey(name: 'add_frees_on', fromJson: readDay)  DateTime? addFreesOn, @JsonKey(name: 'next_workspace', fromJson: _parseWorkspace)  ClaudeWorkspaceDto? nextWorkspace, @JsonKey(name: 'first_charge', fromJson: _parseFirstCharges)  Map<String, ClaudeFirstChargeDto> firstCharge, @JsonKey(fromJson: _parseCapacity)  ClaudeCapacityDto? capacity)  $default,) {final _that = this;
switch (_that) {
case _ClaudeAccountsDto():
return $default(_that.seats,_that.monthTotalCents,_that.upcoming,_that.tiers,_that.canAdd,_that.addBlocked,_that.addFreesOn,_that.nextWorkspace,_that.firstCharge,_that.capacity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _parseSeats)  List<ClaudeSeatDto> seats, @JsonKey(name: 'month_total_cents', fromJson: readInt)  int? monthTotalCents, @JsonKey(fromJson: _parseUpcoming)  List<ClaudeUpcomingDto> upcoming, @JsonKey(fromJson: _parseTiers)  Map<String, ClaudeTierOfferDto> tiers, @JsonKey(name: 'can_add', readValue: readTrueAt)  bool canAdd, @JsonKey(name: 'add_blocked', fromJson: _parseBlocked)  String? addBlocked, @JsonKey(name: 'add_frees_on', fromJson: readDay)  DateTime? addFreesOn, @JsonKey(name: 'next_workspace', fromJson: _parseWorkspace)  ClaudeWorkspaceDto? nextWorkspace, @JsonKey(name: 'first_charge', fromJson: _parseFirstCharges)  Map<String, ClaudeFirstChargeDto> firstCharge, @JsonKey(fromJson: _parseCapacity)  ClaudeCapacityDto? capacity)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeAccountsDto() when $default != null:
return $default(_that.seats,_that.monthTotalCents,_that.upcoming,_that.tiers,_that.canAdd,_that.addBlocked,_that.addFreesOn,_that.nextWorkspace,_that.firstCharge,_that.capacity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeAccountsDto extends ClaudeAccountsDto {
  const _ClaudeAccountsDto({@JsonKey(fromJson: _parseSeats)  List<ClaudeSeatDto> seats = const <ClaudeSeatDto>[], @JsonKey(name: 'month_total_cents', fromJson: readInt) this.monthTotalCents, @JsonKey(fromJson: _parseUpcoming)  List<ClaudeUpcomingDto> upcoming = const <ClaudeUpcomingDto>[], @JsonKey(fromJson: _parseTiers)  Map<String, ClaudeTierOfferDto> tiers = const <String, ClaudeTierOfferDto>{}, @JsonKey(name: 'can_add', readValue: readTrueAt) this.canAdd = false, @JsonKey(name: 'add_blocked', fromJson: _parseBlocked) this.addBlocked, @JsonKey(name: 'add_frees_on', fromJson: readDay) this.addFreesOn, @JsonKey(name: 'next_workspace', fromJson: _parseWorkspace) this.nextWorkspace, @JsonKey(name: 'first_charge', fromJson: _parseFirstCharges)  Map<String, ClaudeFirstChargeDto> firstCharge = const <String, ClaudeFirstChargeDto>{}, @JsonKey(fromJson: _parseCapacity) this.capacity}): _seats = seats,_upcoming = upcoming,_tiers = tiers,_firstCharge = firstCharge,super._();
  factory _ClaudeAccountsDto.fromJson(Map<String, dynamic> json) => _$ClaudeAccountsDtoFromJson(json);

 final  List<ClaudeSeatDto> _seats;
@override@JsonKey(fromJson: _parseSeats) List<ClaudeSeatDto> get seats {
  if (_seats is EqualUnmodifiableListView) return _seats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seats);
}

@override@JsonKey(name: 'month_total_cents', fromJson: readInt) final  int? monthTotalCents;
 final  List<ClaudeUpcomingDto> _upcoming;
@override@JsonKey(fromJson: _parseUpcoming) List<ClaudeUpcomingDto> get upcoming {
  if (_upcoming is EqualUnmodifiableListView) return _upcoming;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upcoming);
}

/// Keyed by the tier's wire name.
 final  Map<String, ClaudeTierOfferDto> _tiers;
/// Keyed by the tier's wire name.
@override@JsonKey(fromJson: _parseTiers) Map<String, ClaudeTierOfferDto> get tiers {
  if (_tiers is EqualUnmodifiableMapView) return _tiers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_tiers);
}

@override@JsonKey(name: 'can_add', readValue: readTrueAt) final  bool canAdd;
@override@JsonKey(name: 'add_blocked', fromJson: _parseBlocked) final  String? addBlocked;
@override@JsonKey(name: 'add_frees_on', fromJson: readDay) final  DateTime? addFreesOn;
@override@JsonKey(name: 'next_workspace', fromJson: _parseWorkspace) final  ClaudeWorkspaceDto? nextWorkspace;
/// Keyed by the tier's wire name.
 final  Map<String, ClaudeFirstChargeDto> _firstCharge;
/// Keyed by the tier's wire name.
@override@JsonKey(name: 'first_charge', fromJson: _parseFirstCharges) Map<String, ClaudeFirstChargeDto> get firstCharge {
  if (_firstCharge is EqualUnmodifiableMapView) return _firstCharge;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_firstCharge);
}

@override@JsonKey(fromJson: _parseCapacity) final  ClaudeCapacityDto? capacity;

/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeAccountsDtoCopyWith<_ClaudeAccountsDto> get copyWith => __$ClaudeAccountsDtoCopyWithImpl<_ClaudeAccountsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeAccountsDto&&const DeepCollectionEquality().equals(other.seats, _seats)&&(identical(other.monthTotalCents, monthTotalCents) || other.monthTotalCents == monthTotalCents)&&const DeepCollectionEquality().equals(other.upcoming, _upcoming)&&const DeepCollectionEquality().equals(other.tiers, _tiers)&&(identical(other.canAdd, canAdd) || other.canAdd == canAdd)&&(identical(other.addBlocked, addBlocked) || other.addBlocked == addBlocked)&&(identical(other.addFreesOn, addFreesOn) || other.addFreesOn == addFreesOn)&&(identical(other.nextWorkspace, nextWorkspace) || other.nextWorkspace == nextWorkspace)&&const DeepCollectionEquality().equals(other.firstCharge, _firstCharge)&&(identical(other.capacity, capacity) || other.capacity == capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_seats),monthTotalCents,const DeepCollectionEquality().hash(_upcoming),const DeepCollectionEquality().hash(_tiers),canAdd,addBlocked,addFreesOn,nextWorkspace,const DeepCollectionEquality().hash(_firstCharge),capacity);
}

@override
String toString() {
    return 'ClaudeAccountsDto(seats: $seats, monthTotalCents: $monthTotalCents, upcoming: $upcoming, tiers: $tiers, canAdd: $canAdd, addBlocked: $addBlocked, addFreesOn: $addFreesOn, nextWorkspace: $nextWorkspace, firstCharge: $firstCharge, capacity: $capacity)';
}


}

/// @nodoc
abstract mixin class _$ClaudeAccountsDtoCopyWith<$Res> implements $ClaudeAccountsDtoCopyWith<$Res> {
  factory _$ClaudeAccountsDtoCopyWith(_ClaudeAccountsDto value, $Res Function(_ClaudeAccountsDto) _then) = __$ClaudeAccountsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _parseSeats) List<ClaudeSeatDto> seats,@JsonKey(name: 'month_total_cents', fromJson: readInt) int? monthTotalCents,@JsonKey(fromJson: _parseUpcoming) List<ClaudeUpcomingDto> upcoming,@JsonKey(fromJson: _parseTiers) Map<String, ClaudeTierOfferDto> tiers,@JsonKey(name: 'can_add', readValue: readTrueAt) bool canAdd,@JsonKey(name: 'add_blocked', fromJson: _parseBlocked) String? addBlocked,@JsonKey(name: 'add_frees_on', fromJson: readDay) DateTime? addFreesOn,@JsonKey(name: 'next_workspace', fromJson: _parseWorkspace) ClaudeWorkspaceDto? nextWorkspace,@JsonKey(name: 'first_charge', fromJson: _parseFirstCharges) Map<String, ClaudeFirstChargeDto> firstCharge,@JsonKey(fromJson: _parseCapacity) ClaudeCapacityDto? capacity
});


@override $ClaudeWorkspaceDtoCopyWith<$Res>? get nextWorkspace;@override $ClaudeCapacityDtoCopyWith<$Res>? get capacity;

}
/// @nodoc
class __$ClaudeAccountsDtoCopyWithImpl<$Res>
    implements _$ClaudeAccountsDtoCopyWith<$Res> {
  __$ClaudeAccountsDtoCopyWithImpl(this._self, this._then);

  final _ClaudeAccountsDto _self;
  final $Res Function(_ClaudeAccountsDto) _then;

/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seats = null,Object? monthTotalCents = freezed,Object? upcoming = null,Object? tiers = null,Object? canAdd = null,Object? addBlocked = freezed,Object? addFreesOn = freezed,Object? nextWorkspace = freezed,Object? firstCharge = null,Object? capacity = freezed,}) {
  return _then(_ClaudeAccountsDto(
seats: null == seats ? _self._seats : seats // ignore: cast_nullable_to_non_nullable
as List<ClaudeSeatDto>,monthTotalCents: freezed == monthTotalCents ? _self.monthTotalCents : monthTotalCents // ignore: cast_nullable_to_non_nullable
as int?,upcoming: null == upcoming ? _self._upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as List<ClaudeUpcomingDto>,tiers: null == tiers ? _self._tiers : tiers // ignore: cast_nullable_to_non_nullable
as Map<String, ClaudeTierOfferDto>,canAdd: null == canAdd ? _self.canAdd : canAdd // ignore: cast_nullable_to_non_nullable
as bool,addBlocked: freezed == addBlocked ? _self.addBlocked : addBlocked // ignore: cast_nullable_to_non_nullable
as String?,addFreesOn: freezed == addFreesOn ? _self.addFreesOn : addFreesOn // ignore: cast_nullable_to_non_nullable
as DateTime?,nextWorkspace: freezed == nextWorkspace ? _self.nextWorkspace : nextWorkspace // ignore: cast_nullable_to_non_nullable
as ClaudeWorkspaceDto?,firstCharge: null == firstCharge ? _self._firstCharge : firstCharge // ignore: cast_nullable_to_non_nullable
as Map<String, ClaudeFirstChargeDto>,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as ClaudeCapacityDto?,
  ));
}

/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeWorkspaceDtoCopyWith<$Res>? get nextWorkspace {
    if (_self.nextWorkspace == null) {
    return null;
  }

  return $ClaudeWorkspaceDtoCopyWith<$Res>(_self.nextWorkspace!, (value) {
    return _then(_self.copyWith(nextWorkspace: value));
  });
}/// Create a copy of ClaudeAccountsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeCapacityDtoCopyWith<$Res>? get capacity {
    if (_self.capacity == null) {
    return null;
  }

  return $ClaudeCapacityDtoCopyWith<$Res>(_self.capacity!, (value) {
    return _then(_self.copyWith(capacity: value));
  });
}
}


/// @nodoc
mixin _$ClaudeSeatDto {

@JsonKey(fromJson: readString) String? get id;@JsonKey(fromJson: readString) String? get tier;@JsonKey(fromJson: readString) String? get state;@JsonKey(fromJson: _parseWorkspace) ClaudeWorkspaceDto? get workspace;@JsonKey(name: 'price_cents', fromJson: readInt) int? get priceCents; String? get currency;@JsonKey(name: 'next_charge', fromJson: _parseNextCharge) ClaudeNextChargeDto? get nextCharge;@JsonKey(name: 'access_until', fromJson: readDay) DateTime? get accessUntil;@JsonKey(name: 'payment_failed_at', fromJson: readDay) DateTime? get paymentFailedAt;@JsonKey(name: 'amount_due_cents', fromJson: readInt) int? get amountDueCents;@JsonKey(fromJson: _parseCard) ClaudeCardDto? get card;@JsonKey(name: 'can_cancel', readValue: readTrueAt) bool get canCancel;@JsonKey(name: 'can_resume', readValue: readTrueAt) bool get canResume;
/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeSeatDtoCopyWith<ClaudeSeatDto> get copyWith => _$ClaudeSeatDtoCopyWithImpl<ClaudeSeatDto>(this as ClaudeSeatDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeSeatDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeSeatDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.workspace, _this.workspace) || other.workspace == _this.workspace)&&(identical(other.priceCents, _this.priceCents) || other.priceCents == _this.priceCents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.nextCharge, _this.nextCharge) || other.nextCharge == _this.nextCharge)&&(identical(other.accessUntil, _this.accessUntil) || other.accessUntil == _this.accessUntil)&&(identical(other.paymentFailedAt, _this.paymentFailedAt) || other.paymentFailedAt == _this.paymentFailedAt)&&(identical(other.amountDueCents, _this.amountDueCents) || other.amountDueCents == _this.amountDueCents)&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.canCancel, _this.canCancel) || other.canCancel == _this.canCancel)&&(identical(other.canResume, _this.canResume) || other.canResume == _this.canResume));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeSeatDto;
  return Object.hash(runtimeType,_this.id,_this.tier,_this.state,_this.workspace,_this.priceCents,_this.currency,_this.nextCharge,_this.accessUntil,_this.paymentFailedAt,_this.amountDueCents,_this.card,_this.canCancel,_this.canResume);
}

@override
String toString() {
  final _this = this as ClaudeSeatDto;
  return 'ClaudeSeatDto(id: ${_this.id}, tier: ${_this.tier}, state: ${_this.state}, workspace: ${_this.workspace}, priceCents: ${_this.priceCents}, currency: ${_this.currency}, nextCharge: ${_this.nextCharge}, accessUntil: ${_this.accessUntil}, paymentFailedAt: ${_this.paymentFailedAt}, amountDueCents: ${_this.amountDueCents}, card: ${_this.card}, canCancel: ${_this.canCancel}, canResume: ${_this.canResume})';
}


}

/// @nodoc
abstract mixin class $ClaudeSeatDtoCopyWith<$Res>  {
  factory $ClaudeSeatDtoCopyWith(ClaudeSeatDto value, $Res Function(ClaudeSeatDto) _then) = _$ClaudeSeatDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: readString) String? id,@JsonKey(fromJson: readString) String? tier,@JsonKey(fromJson: readString) String? state,@JsonKey(fromJson: _parseWorkspace) ClaudeWorkspaceDto? workspace,@JsonKey(name: 'price_cents', fromJson: readInt) int? priceCents, String? currency,@JsonKey(name: 'next_charge', fromJson: _parseNextCharge) ClaudeNextChargeDto? nextCharge,@JsonKey(name: 'access_until', fromJson: readDay) DateTime? accessUntil,@JsonKey(name: 'payment_failed_at', fromJson: readDay) DateTime? paymentFailedAt,@JsonKey(name: 'amount_due_cents', fromJson: readInt) int? amountDueCents,@JsonKey(fromJson: _parseCard) ClaudeCardDto? card,@JsonKey(name: 'can_cancel', readValue: readTrueAt) bool canCancel,@JsonKey(name: 'can_resume', readValue: readTrueAt) bool canResume
});


$ClaudeWorkspaceDtoCopyWith<$Res>? get workspace;$ClaudeNextChargeDtoCopyWith<$Res>? get nextCharge;$ClaudeCardDtoCopyWith<$Res>? get card;

}
/// @nodoc
class _$ClaudeSeatDtoCopyWithImpl<$Res>
    implements $ClaudeSeatDtoCopyWith<$Res> {
  _$ClaudeSeatDtoCopyWithImpl(this._self, this._then);

  final ClaudeSeatDto _self;
  final $Res Function(ClaudeSeatDto) _then;

/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? tier = freezed,Object? state = freezed,Object? workspace = freezed,Object? priceCents = freezed,Object? currency = freezed,Object? nextCharge = freezed,Object? accessUntil = freezed,Object? paymentFailedAt = freezed,Object? amountDueCents = freezed,Object? card = freezed,Object? canCancel = null,Object? canResume = null,}) {
  return _then(ClaudeSeatDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,workspace: freezed == workspace ? _self.workspace : workspace // ignore: cast_nullable_to_non_nullable
as ClaudeWorkspaceDto?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,nextCharge: freezed == nextCharge ? _self.nextCharge : nextCharge // ignore: cast_nullable_to_non_nullable
as ClaudeNextChargeDto?,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,paymentFailedAt: freezed == paymentFailedAt ? _self.paymentFailedAt : paymentFailedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountDueCents: freezed == amountDueCents ? _self.amountDueCents : amountDueCents // ignore: cast_nullable_to_non_nullable
as int?,card: freezed == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as ClaudeCardDto?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canResume: null == canResume ? _self.canResume : canResume // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeWorkspaceDtoCopyWith<$Res>? get workspace {
    if (_self.workspace == null) {
    return null;
  }

  return $ClaudeWorkspaceDtoCopyWith<$Res>(_self.workspace!, (value) {
    return _then(_self.copyWith(workspace: value));
  });
}/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeNextChargeDtoCopyWith<$Res>? get nextCharge {
    if (_self.nextCharge == null) {
    return null;
  }

  return $ClaudeNextChargeDtoCopyWith<$Res>(_self.nextCharge!, (value) {
    return _then(_self.copyWith(nextCharge: value));
  });
}/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeCardDtoCopyWith<$Res>? get card {
    if (_self.card == null) {
    return null;
  }

  return $ClaudeCardDtoCopyWith<$Res>(_self.card!, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClaudeSeatDto].
extension ClaudeSeatDtoPatterns on ClaudeSeatDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeSeatDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeSeatDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeSeatDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeSeatDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeSeatDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeSeatDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? id, @JsonKey(fromJson: readString)  String? tier, @JsonKey(fromJson: readString)  String? state, @JsonKey(fromJson: _parseWorkspace)  ClaudeWorkspaceDto? workspace, @JsonKey(name: 'price_cents', fromJson: readInt)  int? priceCents,  String? currency, @JsonKey(name: 'next_charge', fromJson: _parseNextCharge)  ClaudeNextChargeDto? nextCharge, @JsonKey(name: 'access_until', fromJson: readDay)  DateTime? accessUntil, @JsonKey(name: 'payment_failed_at', fromJson: readDay)  DateTime? paymentFailedAt, @JsonKey(name: 'amount_due_cents', fromJson: readInt)  int? amountDueCents, @JsonKey(fromJson: _parseCard)  ClaudeCardDto? card, @JsonKey(name: 'can_cancel', readValue: readTrueAt)  bool canCancel, @JsonKey(name: 'can_resume', readValue: readTrueAt)  bool canResume)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeSeatDto() when $default != null:
return $default(_that.id,_that.tier,_that.state,_that.workspace,_that.priceCents,_that.currency,_that.nextCharge,_that.accessUntil,_that.paymentFailedAt,_that.amountDueCents,_that.card,_that.canCancel,_that.canResume);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? id, @JsonKey(fromJson: readString)  String? tier, @JsonKey(fromJson: readString)  String? state, @JsonKey(fromJson: _parseWorkspace)  ClaudeWorkspaceDto? workspace, @JsonKey(name: 'price_cents', fromJson: readInt)  int? priceCents,  String? currency, @JsonKey(name: 'next_charge', fromJson: _parseNextCharge)  ClaudeNextChargeDto? nextCharge, @JsonKey(name: 'access_until', fromJson: readDay)  DateTime? accessUntil, @JsonKey(name: 'payment_failed_at', fromJson: readDay)  DateTime? paymentFailedAt, @JsonKey(name: 'amount_due_cents', fromJson: readInt)  int? amountDueCents, @JsonKey(fromJson: _parseCard)  ClaudeCardDto? card, @JsonKey(name: 'can_cancel', readValue: readTrueAt)  bool canCancel, @JsonKey(name: 'can_resume', readValue: readTrueAt)  bool canResume)  $default,) {final _that = this;
switch (_that) {
case _ClaudeSeatDto():
return $default(_that.id,_that.tier,_that.state,_that.workspace,_that.priceCents,_that.currency,_that.nextCharge,_that.accessUntil,_that.paymentFailedAt,_that.amountDueCents,_that.card,_that.canCancel,_that.canResume);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: readString)  String? id, @JsonKey(fromJson: readString)  String? tier, @JsonKey(fromJson: readString)  String? state, @JsonKey(fromJson: _parseWorkspace)  ClaudeWorkspaceDto? workspace, @JsonKey(name: 'price_cents', fromJson: readInt)  int? priceCents,  String? currency, @JsonKey(name: 'next_charge', fromJson: _parseNextCharge)  ClaudeNextChargeDto? nextCharge, @JsonKey(name: 'access_until', fromJson: readDay)  DateTime? accessUntil, @JsonKey(name: 'payment_failed_at', fromJson: readDay)  DateTime? paymentFailedAt, @JsonKey(name: 'amount_due_cents', fromJson: readInt)  int? amountDueCents, @JsonKey(fromJson: _parseCard)  ClaudeCardDto? card, @JsonKey(name: 'can_cancel', readValue: readTrueAt)  bool canCancel, @JsonKey(name: 'can_resume', readValue: readTrueAt)  bool canResume)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeSeatDto() when $default != null:
return $default(_that.id,_that.tier,_that.state,_that.workspace,_that.priceCents,_that.currency,_that.nextCharge,_that.accessUntil,_that.paymentFailedAt,_that.amountDueCents,_that.card,_that.canCancel,_that.canResume);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeSeatDto extends ClaudeSeatDto {
  const _ClaudeSeatDto({@JsonKey(fromJson: readString) this.id, @JsonKey(fromJson: readString) this.tier, @JsonKey(fromJson: readString) this.state, @JsonKey(fromJson: _parseWorkspace) this.workspace, @JsonKey(name: 'price_cents', fromJson: readInt) this.priceCents, this.currency, @JsonKey(name: 'next_charge', fromJson: _parseNextCharge) this.nextCharge, @JsonKey(name: 'access_until', fromJson: readDay) this.accessUntil, @JsonKey(name: 'payment_failed_at', fromJson: readDay) this.paymentFailedAt, @JsonKey(name: 'amount_due_cents', fromJson: readInt) this.amountDueCents, @JsonKey(fromJson: _parseCard) this.card, @JsonKey(name: 'can_cancel', readValue: readTrueAt) this.canCancel = false, @JsonKey(name: 'can_resume', readValue: readTrueAt) this.canResume = false}): super._();
  factory _ClaudeSeatDto.fromJson(Map<String, dynamic> json) => _$ClaudeSeatDtoFromJson(json);

@override@JsonKey(fromJson: readString) final  String? id;
@override@JsonKey(fromJson: readString) final  String? tier;
@override@JsonKey(fromJson: readString) final  String? state;
@override@JsonKey(fromJson: _parseWorkspace) final  ClaudeWorkspaceDto? workspace;
@override@JsonKey(name: 'price_cents', fromJson: readInt) final  int? priceCents;
@override final  String? currency;
@override@JsonKey(name: 'next_charge', fromJson: _parseNextCharge) final  ClaudeNextChargeDto? nextCharge;
@override@JsonKey(name: 'access_until', fromJson: readDay) final  DateTime? accessUntil;
@override@JsonKey(name: 'payment_failed_at', fromJson: readDay) final  DateTime? paymentFailedAt;
@override@JsonKey(name: 'amount_due_cents', fromJson: readInt) final  int? amountDueCents;
@override@JsonKey(fromJson: _parseCard) final  ClaudeCardDto? card;
@override@JsonKey(name: 'can_cancel', readValue: readTrueAt) final  bool canCancel;
@override@JsonKey(name: 'can_resume', readValue: readTrueAt) final  bool canResume;

/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeSeatDtoCopyWith<_ClaudeSeatDto> get copyWith => __$ClaudeSeatDtoCopyWithImpl<_ClaudeSeatDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeSeatDto&&(identical(other.id, id) || other.id == id)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.state, state) || other.state == state)&&(identical(other.workspace, workspace) || other.workspace == workspace)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.nextCharge, nextCharge) || other.nextCharge == nextCharge)&&(identical(other.accessUntil, accessUntil) || other.accessUntil == accessUntil)&&(identical(other.paymentFailedAt, paymentFailedAt) || other.paymentFailedAt == paymentFailedAt)&&(identical(other.amountDueCents, amountDueCents) || other.amountDueCents == amountDueCents)&&(identical(other.card, card) || other.card == card)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canResume, canResume) || other.canResume == canResume));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tier,state,workspace,priceCents,currency,nextCharge,accessUntil,paymentFailedAt,amountDueCents,card,canCancel,canResume);
}

@override
String toString() {
    return 'ClaudeSeatDto(id: $id, tier: $tier, state: $state, workspace: $workspace, priceCents: $priceCents, currency: $currency, nextCharge: $nextCharge, accessUntil: $accessUntil, paymentFailedAt: $paymentFailedAt, amountDueCents: $amountDueCents, card: $card, canCancel: $canCancel, canResume: $canResume)';
}


}

/// @nodoc
abstract mixin class _$ClaudeSeatDtoCopyWith<$Res> implements $ClaudeSeatDtoCopyWith<$Res> {
  factory _$ClaudeSeatDtoCopyWith(_ClaudeSeatDto value, $Res Function(_ClaudeSeatDto) _then) = __$ClaudeSeatDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: readString) String? id,@JsonKey(fromJson: readString) String? tier,@JsonKey(fromJson: readString) String? state,@JsonKey(fromJson: _parseWorkspace) ClaudeWorkspaceDto? workspace,@JsonKey(name: 'price_cents', fromJson: readInt) int? priceCents, String? currency,@JsonKey(name: 'next_charge', fromJson: _parseNextCharge) ClaudeNextChargeDto? nextCharge,@JsonKey(name: 'access_until', fromJson: readDay) DateTime? accessUntil,@JsonKey(name: 'payment_failed_at', fromJson: readDay) DateTime? paymentFailedAt,@JsonKey(name: 'amount_due_cents', fromJson: readInt) int? amountDueCents,@JsonKey(fromJson: _parseCard) ClaudeCardDto? card,@JsonKey(name: 'can_cancel', readValue: readTrueAt) bool canCancel,@JsonKey(name: 'can_resume', readValue: readTrueAt) bool canResume
});


@override $ClaudeWorkspaceDtoCopyWith<$Res>? get workspace;@override $ClaudeNextChargeDtoCopyWith<$Res>? get nextCharge;@override $ClaudeCardDtoCopyWith<$Res>? get card;

}
/// @nodoc
class __$ClaudeSeatDtoCopyWithImpl<$Res>
    implements _$ClaudeSeatDtoCopyWith<$Res> {
  __$ClaudeSeatDtoCopyWithImpl(this._self, this._then);

  final _ClaudeSeatDto _self;
  final $Res Function(_ClaudeSeatDto) _then;

/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? tier = freezed,Object? state = freezed,Object? workspace = freezed,Object? priceCents = freezed,Object? currency = freezed,Object? nextCharge = freezed,Object? accessUntil = freezed,Object? paymentFailedAt = freezed,Object? amountDueCents = freezed,Object? card = freezed,Object? canCancel = null,Object? canResume = null,}) {
  return _then(_ClaudeSeatDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,workspace: freezed == workspace ? _self.workspace : workspace // ignore: cast_nullable_to_non_nullable
as ClaudeWorkspaceDto?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,nextCharge: freezed == nextCharge ? _self.nextCharge : nextCharge // ignore: cast_nullable_to_non_nullable
as ClaudeNextChargeDto?,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,paymentFailedAt: freezed == paymentFailedAt ? _self.paymentFailedAt : paymentFailedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountDueCents: freezed == amountDueCents ? _self.amountDueCents : amountDueCents // ignore: cast_nullable_to_non_nullable
as int?,card: freezed == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as ClaudeCardDto?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canResume: null == canResume ? _self.canResume : canResume // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeWorkspaceDtoCopyWith<$Res>? get workspace {
    if (_self.workspace == null) {
    return null;
  }

  return $ClaudeWorkspaceDtoCopyWith<$Res>(_self.workspace!, (value) {
    return _then(_self.copyWith(workspace: value));
  });
}/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeNextChargeDtoCopyWith<$Res>? get nextCharge {
    if (_self.nextCharge == null) {
    return null;
  }

  return $ClaudeNextChargeDtoCopyWith<$Res>(_self.nextCharge!, (value) {
    return _then(_self.copyWith(nextCharge: value));
  });
}/// Create a copy of ClaudeSeatDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClaudeCardDtoCopyWith<$Res>? get card {
    if (_self.card == null) {
    return null;
  }

  return $ClaudeCardDtoCopyWith<$Res>(_self.card!, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// @nodoc
mixin _$ClaudeWorkspaceDto {

@JsonKey(fromJson: readString) String? get key;@JsonKey(fromJson: readString) String? get name;@JsonKey(name: 'charge_day', fromJson: readInt) int? get chargeDay;
/// Create a copy of ClaudeWorkspaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeWorkspaceDtoCopyWith<ClaudeWorkspaceDto> get copyWith => _$ClaudeWorkspaceDtoCopyWithImpl<ClaudeWorkspaceDto>(this as ClaudeWorkspaceDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeWorkspaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeWorkspaceDto&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.chargeDay, _this.chargeDay) || other.chargeDay == _this.chargeDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeWorkspaceDto;
  return Object.hash(runtimeType,_this.key,_this.name,_this.chargeDay);
}

@override
String toString() {
  final _this = this as ClaudeWorkspaceDto;
  return 'ClaudeWorkspaceDto(key: ${_this.key}, name: ${_this.name}, chargeDay: ${_this.chargeDay})';
}


}

/// @nodoc
abstract mixin class $ClaudeWorkspaceDtoCopyWith<$Res>  {
  factory $ClaudeWorkspaceDtoCopyWith(ClaudeWorkspaceDto value, $Res Function(ClaudeWorkspaceDto) _then) = _$ClaudeWorkspaceDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: readString) String? key,@JsonKey(fromJson: readString) String? name,@JsonKey(name: 'charge_day', fromJson: readInt) int? chargeDay
});




}
/// @nodoc
class _$ClaudeWorkspaceDtoCopyWithImpl<$Res>
    implements $ClaudeWorkspaceDtoCopyWith<$Res> {
  _$ClaudeWorkspaceDtoCopyWithImpl(this._self, this._then);

  final ClaudeWorkspaceDto _self;
  final $Res Function(ClaudeWorkspaceDto) _then;

/// Create a copy of ClaudeWorkspaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = freezed,Object? name = freezed,Object? chargeDay = freezed,}) {
  return _then(ClaudeWorkspaceDto(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,chargeDay: freezed == chargeDay ? _self.chargeDay : chargeDay // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeWorkspaceDto].
extension ClaudeWorkspaceDtoPatterns on ClaudeWorkspaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeWorkspaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeWorkspaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeWorkspaceDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeWorkspaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeWorkspaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeWorkspaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? key, @JsonKey(fromJson: readString)  String? name, @JsonKey(name: 'charge_day', fromJson: readInt)  int? chargeDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeWorkspaceDto() when $default != null:
return $default(_that.key,_that.name,_that.chargeDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readString)  String? key, @JsonKey(fromJson: readString)  String? name, @JsonKey(name: 'charge_day', fromJson: readInt)  int? chargeDay)  $default,) {final _that = this;
switch (_that) {
case _ClaudeWorkspaceDto():
return $default(_that.key,_that.name,_that.chargeDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: readString)  String? key, @JsonKey(fromJson: readString)  String? name, @JsonKey(name: 'charge_day', fromJson: readInt)  int? chargeDay)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeWorkspaceDto() when $default != null:
return $default(_that.key,_that.name,_that.chargeDay);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeWorkspaceDto extends ClaudeWorkspaceDto {
  const _ClaudeWorkspaceDto({@JsonKey(fromJson: readString) this.key, @JsonKey(fromJson: readString) this.name, @JsonKey(name: 'charge_day', fromJson: readInt) this.chargeDay}): super._();
  factory _ClaudeWorkspaceDto.fromJson(Map<String, dynamic> json) => _$ClaudeWorkspaceDtoFromJson(json);

@override@JsonKey(fromJson: readString) final  String? key;
@override@JsonKey(fromJson: readString) final  String? name;
@override@JsonKey(name: 'charge_day', fromJson: readInt) final  int? chargeDay;

/// Create a copy of ClaudeWorkspaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeWorkspaceDtoCopyWith<_ClaudeWorkspaceDto> get copyWith => __$ClaudeWorkspaceDtoCopyWithImpl<_ClaudeWorkspaceDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeWorkspaceDto&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.chargeDay, chargeDay) || other.chargeDay == chargeDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,name,chargeDay);
}

@override
String toString() {
    return 'ClaudeWorkspaceDto(key: $key, name: $name, chargeDay: $chargeDay)';
}


}

/// @nodoc
abstract mixin class _$ClaudeWorkspaceDtoCopyWith<$Res> implements $ClaudeWorkspaceDtoCopyWith<$Res> {
  factory _$ClaudeWorkspaceDtoCopyWith(_ClaudeWorkspaceDto value, $Res Function(_ClaudeWorkspaceDto) _then) = __$ClaudeWorkspaceDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: readString) String? key,@JsonKey(fromJson: readString) String? name,@JsonKey(name: 'charge_day', fromJson: readInt) int? chargeDay
});




}
/// @nodoc
class __$ClaudeWorkspaceDtoCopyWithImpl<$Res>
    implements _$ClaudeWorkspaceDtoCopyWith<$Res> {
  __$ClaudeWorkspaceDtoCopyWithImpl(this._self, this._then);

  final _ClaudeWorkspaceDto _self;
  final $Res Function(_ClaudeWorkspaceDto) _then;

/// Create a copy of ClaudeWorkspaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = freezed,Object? name = freezed,Object? chargeDay = freezed,}) {
  return _then(_ClaudeWorkspaceDto(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,chargeDay: freezed == chargeDay ? _self.chargeDay : chargeDay // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ClaudeNextChargeDto {

@JsonKey(fromJson: readDay) DateTime? get date;@JsonKey(name: 'amount_cents', fromJson: readInt) int? get amountCents;
/// Create a copy of ClaudeNextChargeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeNextChargeDtoCopyWith<ClaudeNextChargeDto> get copyWith => _$ClaudeNextChargeDtoCopyWithImpl<ClaudeNextChargeDto>(this as ClaudeNextChargeDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeNextChargeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeNextChargeDto&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeNextChargeDto;
  return Object.hash(runtimeType,_this.date,_this.amountCents);
}

@override
String toString() {
  final _this = this as ClaudeNextChargeDto;
  return 'ClaudeNextChargeDto(date: ${_this.date}, amountCents: ${_this.amountCents})';
}


}

/// @nodoc
abstract mixin class $ClaudeNextChargeDtoCopyWith<$Res>  {
  factory $ClaudeNextChargeDtoCopyWith(ClaudeNextChargeDto value, $Res Function(ClaudeNextChargeDto) _then) = _$ClaudeNextChargeDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: readDay) DateTime? date,@JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents
});




}
/// @nodoc
class _$ClaudeNextChargeDtoCopyWithImpl<$Res>
    implements $ClaudeNextChargeDtoCopyWith<$Res> {
  _$ClaudeNextChargeDtoCopyWithImpl(this._self, this._then);

  final ClaudeNextChargeDto _self;
  final $Res Function(ClaudeNextChargeDto) _then;

/// Create a copy of ClaudeNextChargeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? amountCents = freezed,}) {
  return _then(ClaudeNextChargeDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeNextChargeDto].
extension ClaudeNextChargeDtoPatterns on ClaudeNextChargeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeNextChargeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeNextChargeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeNextChargeDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeNextChargeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeNextChargeDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeNextChargeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readDay)  DateTime? date, @JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeNextChargeDto() when $default != null:
return $default(_that.date,_that.amountCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readDay)  DateTime? date, @JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents)  $default,) {final _that = this;
switch (_that) {
case _ClaudeNextChargeDto():
return $default(_that.date,_that.amountCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: readDay)  DateTime? date, @JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeNextChargeDto() when $default != null:
return $default(_that.date,_that.amountCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeNextChargeDto implements ClaudeNextChargeDto {
  const _ClaudeNextChargeDto({@JsonKey(fromJson: readDay) this.date, @JsonKey(name: 'amount_cents', fromJson: readInt) this.amountCents});
  factory _ClaudeNextChargeDto.fromJson(Map<String, dynamic> json) => _$ClaudeNextChargeDtoFromJson(json);

@override@JsonKey(fromJson: readDay) final  DateTime? date;
@override@JsonKey(name: 'amount_cents', fromJson: readInt) final  int? amountCents;

/// Create a copy of ClaudeNextChargeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeNextChargeDtoCopyWith<_ClaudeNextChargeDto> get copyWith => __$ClaudeNextChargeDtoCopyWithImpl<_ClaudeNextChargeDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeNextChargeDto&&(identical(other.date, date) || other.date == date)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,amountCents);
}

@override
String toString() {
    return 'ClaudeNextChargeDto(date: $date, amountCents: $amountCents)';
}


}

/// @nodoc
abstract mixin class _$ClaudeNextChargeDtoCopyWith<$Res> implements $ClaudeNextChargeDtoCopyWith<$Res> {
  factory _$ClaudeNextChargeDtoCopyWith(_ClaudeNextChargeDto value, $Res Function(_ClaudeNextChargeDto) _then) = __$ClaudeNextChargeDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: readDay) DateTime? date,@JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents
});




}
/// @nodoc
class __$ClaudeNextChargeDtoCopyWithImpl<$Res>
    implements _$ClaudeNextChargeDtoCopyWith<$Res> {
  __$ClaudeNextChargeDtoCopyWithImpl(this._self, this._then);

  final _ClaudeNextChargeDto _self;
  final $Res Function(_ClaudeNextChargeDto) _then;

/// Create a copy of ClaudeNextChargeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? amountCents = freezed,}) {
  return _then(_ClaudeNextChargeDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ClaudeCardDto {

 String? get brand; String? get last4;
/// Create a copy of ClaudeCardDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeCardDtoCopyWith<ClaudeCardDto> get copyWith => _$ClaudeCardDtoCopyWithImpl<ClaudeCardDto>(this as ClaudeCardDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeCardDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeCardDto&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.last4, _this.last4) || other.last4 == _this.last4));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeCardDto;
  return Object.hash(runtimeType,_this.brand,_this.last4);
}

@override
String toString() {
  final _this = this as ClaudeCardDto;
  return 'ClaudeCardDto(brand: ${_this.brand}, last4: ${_this.last4})';
}


}

/// @nodoc
abstract mixin class $ClaudeCardDtoCopyWith<$Res>  {
  factory $ClaudeCardDtoCopyWith(ClaudeCardDto value, $Res Function(ClaudeCardDto) _then) = _$ClaudeCardDtoCopyWithImpl;
@useResult
$Res call({
 String? brand, String? last4
});




}
/// @nodoc
class _$ClaudeCardDtoCopyWithImpl<$Res>
    implements $ClaudeCardDtoCopyWith<$Res> {
  _$ClaudeCardDtoCopyWithImpl(this._self, this._then);

  final ClaudeCardDto _self;
  final $Res Function(ClaudeCardDto) _then;

/// Create a copy of ClaudeCardDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? brand = freezed,Object? last4 = freezed,}) {
  return _then(ClaudeCardDto(
brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,last4: freezed == last4 ? _self.last4 : last4 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeCardDto].
extension ClaudeCardDtoPatterns on ClaudeCardDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeCardDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeCardDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeCardDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeCardDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeCardDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeCardDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? brand,  String? last4)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeCardDto() when $default != null:
return $default(_that.brand,_that.last4);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? brand,  String? last4)  $default,) {final _that = this;
switch (_that) {
case _ClaudeCardDto():
return $default(_that.brand,_that.last4);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? brand,  String? last4)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeCardDto() when $default != null:
return $default(_that.brand,_that.last4);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeCardDto implements ClaudeCardDto {
  const _ClaudeCardDto({this.brand, this.last4});
  factory _ClaudeCardDto.fromJson(Map<String, dynamic> json) => _$ClaudeCardDtoFromJson(json);

@override final  String? brand;
@override final  String? last4;

/// Create a copy of ClaudeCardDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeCardDtoCopyWith<_ClaudeCardDto> get copyWith => __$ClaudeCardDtoCopyWithImpl<_ClaudeCardDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeCardDto&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.last4, last4) || other.last4 == last4));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,brand,last4);
}

@override
String toString() {
    return 'ClaudeCardDto(brand: $brand, last4: $last4)';
}


}

/// @nodoc
abstract mixin class _$ClaudeCardDtoCopyWith<$Res> implements $ClaudeCardDtoCopyWith<$Res> {
  factory _$ClaudeCardDtoCopyWith(_ClaudeCardDto value, $Res Function(_ClaudeCardDto) _then) = __$ClaudeCardDtoCopyWithImpl;
@override @useResult
$Res call({
 String? brand, String? last4
});




}
/// @nodoc
class __$ClaudeCardDtoCopyWithImpl<$Res>
    implements _$ClaudeCardDtoCopyWith<$Res> {
  __$ClaudeCardDtoCopyWithImpl(this._self, this._then);

  final _ClaudeCardDto _self;
  final $Res Function(_ClaudeCardDto) _then;

/// Create a copy of ClaudeCardDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? brand = freezed,Object? last4 = freezed,}) {
  return _then(_ClaudeCardDto(
brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,last4: freezed == last4 ? _self.last4 : last4 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ClaudeUpcomingDto {

@JsonKey(name: 'seat_id', fromJson: readString) String? get seatId;@JsonKey(fromJson: readDay) DateTime? get date;@JsonKey(name: 'amount_cents', fromJson: readInt) int? get amountCents;@JsonKey(readValue: readTrueAt) bool get due;
/// Create a copy of ClaudeUpcomingDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeUpcomingDtoCopyWith<ClaudeUpcomingDto> get copyWith => _$ClaudeUpcomingDtoCopyWithImpl<ClaudeUpcomingDto>(this as ClaudeUpcomingDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeUpcomingDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeUpcomingDto&&(identical(other.seatId, _this.seatId) || other.seatId == _this.seatId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.due, _this.due) || other.due == _this.due));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeUpcomingDto;
  return Object.hash(runtimeType,_this.seatId,_this.date,_this.amountCents,_this.due);
}

@override
String toString() {
  final _this = this as ClaudeUpcomingDto;
  return 'ClaudeUpcomingDto(seatId: ${_this.seatId}, date: ${_this.date}, amountCents: ${_this.amountCents}, due: ${_this.due})';
}


}

/// @nodoc
abstract mixin class $ClaudeUpcomingDtoCopyWith<$Res>  {
  factory $ClaudeUpcomingDtoCopyWith(ClaudeUpcomingDto value, $Res Function(ClaudeUpcomingDto) _then) = _$ClaudeUpcomingDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'seat_id', fromJson: readString) String? seatId,@JsonKey(fromJson: readDay) DateTime? date,@JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents,@JsonKey(readValue: readTrueAt) bool due
});




}
/// @nodoc
class _$ClaudeUpcomingDtoCopyWithImpl<$Res>
    implements $ClaudeUpcomingDtoCopyWith<$Res> {
  _$ClaudeUpcomingDtoCopyWithImpl(this._self, this._then);

  final ClaudeUpcomingDto _self;
  final $Res Function(ClaudeUpcomingDto) _then;

/// Create a copy of ClaudeUpcomingDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seatId = freezed,Object? date = freezed,Object? amountCents = freezed,Object? due = null,}) {
  return _then(ClaudeUpcomingDto(
seatId: freezed == seatId ? _self.seatId : seatId // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeUpcomingDto].
extension ClaudeUpcomingDtoPatterns on ClaudeUpcomingDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeUpcomingDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeUpcomingDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeUpcomingDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeUpcomingDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeUpcomingDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeUpcomingDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'seat_id', fromJson: readString)  String? seatId, @JsonKey(fromJson: readDay)  DateTime? date, @JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents, @JsonKey(readValue: readTrueAt)  bool due)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeUpcomingDto() when $default != null:
return $default(_that.seatId,_that.date,_that.amountCents,_that.due);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'seat_id', fromJson: readString)  String? seatId, @JsonKey(fromJson: readDay)  DateTime? date, @JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents, @JsonKey(readValue: readTrueAt)  bool due)  $default,) {final _that = this;
switch (_that) {
case _ClaudeUpcomingDto():
return $default(_that.seatId,_that.date,_that.amountCents,_that.due);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'seat_id', fromJson: readString)  String? seatId, @JsonKey(fromJson: readDay)  DateTime? date, @JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents, @JsonKey(readValue: readTrueAt)  bool due)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeUpcomingDto() when $default != null:
return $default(_that.seatId,_that.date,_that.amountCents,_that.due);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeUpcomingDto extends ClaudeUpcomingDto {
  const _ClaudeUpcomingDto({@JsonKey(name: 'seat_id', fromJson: readString) this.seatId, @JsonKey(fromJson: readDay) this.date, @JsonKey(name: 'amount_cents', fromJson: readInt) this.amountCents, @JsonKey(readValue: readTrueAt) this.due = false}): super._();
  factory _ClaudeUpcomingDto.fromJson(Map<String, dynamic> json) => _$ClaudeUpcomingDtoFromJson(json);

@override@JsonKey(name: 'seat_id', fromJson: readString) final  String? seatId;
@override@JsonKey(fromJson: readDay) final  DateTime? date;
@override@JsonKey(name: 'amount_cents', fromJson: readInt) final  int? amountCents;
@override@JsonKey(readValue: readTrueAt) final  bool due;

/// Create a copy of ClaudeUpcomingDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeUpcomingDtoCopyWith<_ClaudeUpcomingDto> get copyWith => __$ClaudeUpcomingDtoCopyWithImpl<_ClaudeUpcomingDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeUpcomingDto&&(identical(other.seatId, seatId) || other.seatId == seatId)&&(identical(other.date, date) || other.date == date)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.due, due) || other.due == due));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,seatId,date,amountCents,due);
}

@override
String toString() {
    return 'ClaudeUpcomingDto(seatId: $seatId, date: $date, amountCents: $amountCents, due: $due)';
}


}

/// @nodoc
abstract mixin class _$ClaudeUpcomingDtoCopyWith<$Res> implements $ClaudeUpcomingDtoCopyWith<$Res> {
  factory _$ClaudeUpcomingDtoCopyWith(_ClaudeUpcomingDto value, $Res Function(_ClaudeUpcomingDto) _then) = __$ClaudeUpcomingDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'seat_id', fromJson: readString) String? seatId,@JsonKey(fromJson: readDay) DateTime? date,@JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents,@JsonKey(readValue: readTrueAt) bool due
});




}
/// @nodoc
class __$ClaudeUpcomingDtoCopyWithImpl<$Res>
    implements _$ClaudeUpcomingDtoCopyWith<$Res> {
  __$ClaudeUpcomingDtoCopyWithImpl(this._self, this._then);

  final _ClaudeUpcomingDto _self;
  final $Res Function(_ClaudeUpcomingDto) _then;

/// Create a copy of ClaudeUpcomingDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seatId = freezed,Object? date = freezed,Object? amountCents = freezed,Object? due = null,}) {
  return _then(_ClaudeUpcomingDto(
seatId: freezed == seatId ? _self.seatId : seatId // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ClaudeTierOfferDto {

@JsonKey(name: 'price_cents', fromJson: readInt) int? get priceCents;@JsonKey(fromJson: _parseText) String? get usage;@JsonKey(name: 'list_price_cents', fromJson: readInt) int? get listPriceCents;@JsonKey(readValue: readTrueAt) bool get available;
/// Create a copy of ClaudeTierOfferDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeTierOfferDtoCopyWith<ClaudeTierOfferDto> get copyWith => _$ClaudeTierOfferDtoCopyWithImpl<ClaudeTierOfferDto>(this as ClaudeTierOfferDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeTierOfferDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeTierOfferDto&&(identical(other.priceCents, _this.priceCents) || other.priceCents == _this.priceCents)&&(identical(other.usage, _this.usage) || other.usage == _this.usage)&&(identical(other.listPriceCents, _this.listPriceCents) || other.listPriceCents == _this.listPriceCents)&&(identical(other.available, _this.available) || other.available == _this.available));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeTierOfferDto;
  return Object.hash(runtimeType,_this.priceCents,_this.usage,_this.listPriceCents,_this.available);
}

@override
String toString() {
  final _this = this as ClaudeTierOfferDto;
  return 'ClaudeTierOfferDto(priceCents: ${_this.priceCents}, usage: ${_this.usage}, listPriceCents: ${_this.listPriceCents}, available: ${_this.available})';
}


}

/// @nodoc
abstract mixin class $ClaudeTierOfferDtoCopyWith<$Res>  {
  factory $ClaudeTierOfferDtoCopyWith(ClaudeTierOfferDto value, $Res Function(ClaudeTierOfferDto) _then) = _$ClaudeTierOfferDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'price_cents', fromJson: readInt) int? priceCents,@JsonKey(fromJson: _parseText) String? usage,@JsonKey(name: 'list_price_cents', fromJson: readInt) int? listPriceCents,@JsonKey(readValue: readTrueAt) bool available
});




}
/// @nodoc
class _$ClaudeTierOfferDtoCopyWithImpl<$Res>
    implements $ClaudeTierOfferDtoCopyWith<$Res> {
  _$ClaudeTierOfferDtoCopyWithImpl(this._self, this._then);

  final ClaudeTierOfferDto _self;
  final $Res Function(ClaudeTierOfferDto) _then;

/// Create a copy of ClaudeTierOfferDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? priceCents = freezed,Object? usage = freezed,Object? listPriceCents = freezed,Object? available = null,}) {
  return _then(ClaudeTierOfferDto(
priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,usage: freezed == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as String?,listPriceCents: freezed == listPriceCents ? _self.listPriceCents : listPriceCents // ignore: cast_nullable_to_non_nullable
as int?,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeTierOfferDto].
extension ClaudeTierOfferDtoPatterns on ClaudeTierOfferDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeTierOfferDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeTierOfferDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeTierOfferDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeTierOfferDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeTierOfferDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeTierOfferDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'price_cents', fromJson: readInt)  int? priceCents, @JsonKey(fromJson: _parseText)  String? usage, @JsonKey(name: 'list_price_cents', fromJson: readInt)  int? listPriceCents, @JsonKey(readValue: readTrueAt)  bool available)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeTierOfferDto() when $default != null:
return $default(_that.priceCents,_that.usage,_that.listPriceCents,_that.available);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'price_cents', fromJson: readInt)  int? priceCents, @JsonKey(fromJson: _parseText)  String? usage, @JsonKey(name: 'list_price_cents', fromJson: readInt)  int? listPriceCents, @JsonKey(readValue: readTrueAt)  bool available)  $default,) {final _that = this;
switch (_that) {
case _ClaudeTierOfferDto():
return $default(_that.priceCents,_that.usage,_that.listPriceCents,_that.available);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'price_cents', fromJson: readInt)  int? priceCents, @JsonKey(fromJson: _parseText)  String? usage, @JsonKey(name: 'list_price_cents', fromJson: readInt)  int? listPriceCents, @JsonKey(readValue: readTrueAt)  bool available)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeTierOfferDto() when $default != null:
return $default(_that.priceCents,_that.usage,_that.listPriceCents,_that.available);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeTierOfferDto extends ClaudeTierOfferDto {
  const _ClaudeTierOfferDto({@JsonKey(name: 'price_cents', fromJson: readInt) this.priceCents, @JsonKey(fromJson: _parseText) this.usage, @JsonKey(name: 'list_price_cents', fromJson: readInt) this.listPriceCents, @JsonKey(readValue: readTrueAt) this.available = false}): super._();
  factory _ClaudeTierOfferDto.fromJson(Map<String, dynamic> json) => _$ClaudeTierOfferDtoFromJson(json);

@override@JsonKey(name: 'price_cents', fromJson: readInt) final  int? priceCents;
@override@JsonKey(fromJson: _parseText) final  String? usage;
@override@JsonKey(name: 'list_price_cents', fromJson: readInt) final  int? listPriceCents;
@override@JsonKey(readValue: readTrueAt) final  bool available;

/// Create a copy of ClaudeTierOfferDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeTierOfferDtoCopyWith<_ClaudeTierOfferDto> get copyWith => __$ClaudeTierOfferDtoCopyWithImpl<_ClaudeTierOfferDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeTierOfferDto&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents)&&(identical(other.usage, usage) || other.usage == usage)&&(identical(other.listPriceCents, listPriceCents) || other.listPriceCents == listPriceCents)&&(identical(other.available, available) || other.available == available));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,priceCents,usage,listPriceCents,available);
}

@override
String toString() {
    return 'ClaudeTierOfferDto(priceCents: $priceCents, usage: $usage, listPriceCents: $listPriceCents, available: $available)';
}


}

/// @nodoc
abstract mixin class _$ClaudeTierOfferDtoCopyWith<$Res> implements $ClaudeTierOfferDtoCopyWith<$Res> {
  factory _$ClaudeTierOfferDtoCopyWith(_ClaudeTierOfferDto value, $Res Function(_ClaudeTierOfferDto) _then) = __$ClaudeTierOfferDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'price_cents', fromJson: readInt) int? priceCents,@JsonKey(fromJson: _parseText) String? usage,@JsonKey(name: 'list_price_cents', fromJson: readInt) int? listPriceCents,@JsonKey(readValue: readTrueAt) bool available
});




}
/// @nodoc
class __$ClaudeTierOfferDtoCopyWithImpl<$Res>
    implements _$ClaudeTierOfferDtoCopyWith<$Res> {
  __$ClaudeTierOfferDtoCopyWithImpl(this._self, this._then);

  final _ClaudeTierOfferDto _self;
  final $Res Function(_ClaudeTierOfferDto) _then;

/// Create a copy of ClaudeTierOfferDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? priceCents = freezed,Object? usage = freezed,Object? listPriceCents = freezed,Object? available = null,}) {
  return _then(_ClaudeTierOfferDto(
priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,usage: freezed == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as String?,listPriceCents: freezed == listPriceCents ? _self.listPriceCents : listPriceCents // ignore: cast_nullable_to_non_nullable
as int?,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ClaudeFirstChargeDto {

@JsonKey(name: 'amount_cents', fromJson: readInt) int? get amountCents;@JsonKey(fromJson: readInt) int? get days;@JsonKey(fromJson: readDay) DateTime? get anchor;@JsonKey(name: 'free_start', readValue: readTrueAt) bool get freeStart;
/// Create a copy of ClaudeFirstChargeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeFirstChargeDtoCopyWith<ClaudeFirstChargeDto> get copyWith => _$ClaudeFirstChargeDtoCopyWithImpl<ClaudeFirstChargeDto>(this as ClaudeFirstChargeDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeFirstChargeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeFirstChargeDto&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.days, _this.days) || other.days == _this.days)&&(identical(other.anchor, _this.anchor) || other.anchor == _this.anchor)&&(identical(other.freeStart, _this.freeStart) || other.freeStart == _this.freeStart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeFirstChargeDto;
  return Object.hash(runtimeType,_this.amountCents,_this.days,_this.anchor,_this.freeStart);
}

@override
String toString() {
  final _this = this as ClaudeFirstChargeDto;
  return 'ClaudeFirstChargeDto(amountCents: ${_this.amountCents}, days: ${_this.days}, anchor: ${_this.anchor}, freeStart: ${_this.freeStart})';
}


}

/// @nodoc
abstract mixin class $ClaudeFirstChargeDtoCopyWith<$Res>  {
  factory $ClaudeFirstChargeDtoCopyWith(ClaudeFirstChargeDto value, $Res Function(ClaudeFirstChargeDto) _then) = _$ClaudeFirstChargeDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents,@JsonKey(fromJson: readInt) int? days,@JsonKey(fromJson: readDay) DateTime? anchor,@JsonKey(name: 'free_start', readValue: readTrueAt) bool freeStart
});




}
/// @nodoc
class _$ClaudeFirstChargeDtoCopyWithImpl<$Res>
    implements $ClaudeFirstChargeDtoCopyWith<$Res> {
  _$ClaudeFirstChargeDtoCopyWithImpl(this._self, this._then);

  final ClaudeFirstChargeDto _self;
  final $Res Function(ClaudeFirstChargeDto) _then;

/// Create a copy of ClaudeFirstChargeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountCents = freezed,Object? days = freezed,Object? anchor = freezed,Object? freeStart = null,}) {
  return _then(ClaudeFirstChargeDto(
amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,anchor: freezed == anchor ? _self.anchor : anchor // ignore: cast_nullable_to_non_nullable
as DateTime?,freeStart: null == freeStart ? _self.freeStart : freeStart // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeFirstChargeDto].
extension ClaudeFirstChargeDtoPatterns on ClaudeFirstChargeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeFirstChargeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeFirstChargeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeFirstChargeDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeFirstChargeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeFirstChargeDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeFirstChargeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents, @JsonKey(fromJson: readInt)  int? days, @JsonKey(fromJson: readDay)  DateTime? anchor, @JsonKey(name: 'free_start', readValue: readTrueAt)  bool freeStart)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeFirstChargeDto() when $default != null:
return $default(_that.amountCents,_that.days,_that.anchor,_that.freeStart);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents, @JsonKey(fromJson: readInt)  int? days, @JsonKey(fromJson: readDay)  DateTime? anchor, @JsonKey(name: 'free_start', readValue: readTrueAt)  bool freeStart)  $default,) {final _that = this;
switch (_that) {
case _ClaudeFirstChargeDto():
return $default(_that.amountCents,_that.days,_that.anchor,_that.freeStart);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'amount_cents', fromJson: readInt)  int? amountCents, @JsonKey(fromJson: readInt)  int? days, @JsonKey(fromJson: readDay)  DateTime? anchor, @JsonKey(name: 'free_start', readValue: readTrueAt)  bool freeStart)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeFirstChargeDto() when $default != null:
return $default(_that.amountCents,_that.days,_that.anchor,_that.freeStart);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeFirstChargeDto extends ClaudeFirstChargeDto {
  const _ClaudeFirstChargeDto({@JsonKey(name: 'amount_cents', fromJson: readInt) this.amountCents, @JsonKey(fromJson: readInt) this.days, @JsonKey(fromJson: readDay) this.anchor, @JsonKey(name: 'free_start', readValue: readTrueAt) this.freeStart = false}): super._();
  factory _ClaudeFirstChargeDto.fromJson(Map<String, dynamic> json) => _$ClaudeFirstChargeDtoFromJson(json);

@override@JsonKey(name: 'amount_cents', fromJson: readInt) final  int? amountCents;
@override@JsonKey(fromJson: readInt) final  int? days;
@override@JsonKey(fromJson: readDay) final  DateTime? anchor;
@override@JsonKey(name: 'free_start', readValue: readTrueAt) final  bool freeStart;

/// Create a copy of ClaudeFirstChargeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeFirstChargeDtoCopyWith<_ClaudeFirstChargeDto> get copyWith => __$ClaudeFirstChargeDtoCopyWithImpl<_ClaudeFirstChargeDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeFirstChargeDto&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.days, days) || other.days == days)&&(identical(other.anchor, anchor) || other.anchor == anchor)&&(identical(other.freeStart, freeStart) || other.freeStart == freeStart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountCents,days,anchor,freeStart);
}

@override
String toString() {
    return 'ClaudeFirstChargeDto(amountCents: $amountCents, days: $days, anchor: $anchor, freeStart: $freeStart)';
}


}

/// @nodoc
abstract mixin class _$ClaudeFirstChargeDtoCopyWith<$Res> implements $ClaudeFirstChargeDtoCopyWith<$Res> {
  factory _$ClaudeFirstChargeDtoCopyWith(_ClaudeFirstChargeDto value, $Res Function(_ClaudeFirstChargeDto) _then) = __$ClaudeFirstChargeDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents,@JsonKey(fromJson: readInt) int? days,@JsonKey(fromJson: readDay) DateTime? anchor,@JsonKey(name: 'free_start', readValue: readTrueAt) bool freeStart
});




}
/// @nodoc
class __$ClaudeFirstChargeDtoCopyWithImpl<$Res>
    implements _$ClaudeFirstChargeDtoCopyWith<$Res> {
  __$ClaudeFirstChargeDtoCopyWithImpl(this._self, this._then);

  final _ClaudeFirstChargeDto _self;
  final $Res Function(_ClaudeFirstChargeDto) _then;

/// Create a copy of ClaudeFirstChargeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountCents = freezed,Object? days = freezed,Object? anchor = freezed,Object? freeStart = null,}) {
  return _then(_ClaudeFirstChargeDto(
amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,anchor: freezed == anchor ? _self.anchor : anchor // ignore: cast_nullable_to_non_nullable
as DateTime?,freeStart: null == freeStart ? _self.freeStart : freeStart // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ClaudeCapacityDto {

@JsonKey(fromJson: readInt) int? get free;@JsonKey(fromJson: readInt) int? get total;
/// Create a copy of ClaudeCapacityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeCapacityDtoCopyWith<ClaudeCapacityDto> get copyWith => _$ClaudeCapacityDtoCopyWithImpl<ClaudeCapacityDto>(this as ClaudeCapacityDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeCapacityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeCapacityDto&&(identical(other.free, _this.free) || other.free == _this.free)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClaudeCapacityDto;
  return Object.hash(runtimeType,_this.free,_this.total);
}

@override
String toString() {
  final _this = this as ClaudeCapacityDto;
  return 'ClaudeCapacityDto(free: ${_this.free}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $ClaudeCapacityDtoCopyWith<$Res>  {
  factory $ClaudeCapacityDtoCopyWith(ClaudeCapacityDto value, $Res Function(ClaudeCapacityDto) _then) = _$ClaudeCapacityDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: readInt) int? free,@JsonKey(fromJson: readInt) int? total
});




}
/// @nodoc
class _$ClaudeCapacityDtoCopyWithImpl<$Res>
    implements $ClaudeCapacityDtoCopyWith<$Res> {
  _$ClaudeCapacityDtoCopyWithImpl(this._self, this._then);

  final ClaudeCapacityDto _self;
  final $Res Function(ClaudeCapacityDto) _then;

/// Create a copy of ClaudeCapacityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? free = freezed,Object? total = freezed,}) {
  return _then(ClaudeCapacityDto(
free: freezed == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClaudeCapacityDto].
extension ClaudeCapacityDtoPatterns on ClaudeCapacityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeCapacityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeCapacityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeCapacityDto value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeCapacityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeCapacityDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeCapacityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readInt)  int? free, @JsonKey(fromJson: readInt)  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeCapacityDto() when $default != null:
return $default(_that.free,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readInt)  int? free, @JsonKey(fromJson: readInt)  int? total)  $default,) {final _that = this;
switch (_that) {
case _ClaudeCapacityDto():
return $default(_that.free,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: readInt)  int? free, @JsonKey(fromJson: readInt)  int? total)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeCapacityDto() when $default != null:
return $default(_that.free,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClaudeCapacityDto implements ClaudeCapacityDto {
  const _ClaudeCapacityDto({@JsonKey(fromJson: readInt) this.free, @JsonKey(fromJson: readInt) this.total});
  factory _ClaudeCapacityDto.fromJson(Map<String, dynamic> json) => _$ClaudeCapacityDtoFromJson(json);

@override@JsonKey(fromJson: readInt) final  int? free;
@override@JsonKey(fromJson: readInt) final  int? total;

/// Create a copy of ClaudeCapacityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeCapacityDtoCopyWith<_ClaudeCapacityDto> get copyWith => __$ClaudeCapacityDtoCopyWithImpl<_ClaudeCapacityDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeCapacityDto&&(identical(other.free, free) || other.free == free)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,free,total);
}

@override
String toString() {
    return 'ClaudeCapacityDto(free: $free, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ClaudeCapacityDtoCopyWith<$Res> implements $ClaudeCapacityDtoCopyWith<$Res> {
  factory _$ClaudeCapacityDtoCopyWith(_ClaudeCapacityDto value, $Res Function(_ClaudeCapacityDto) _then) = __$ClaudeCapacityDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: readInt) int? free,@JsonKey(fromJson: readInt) int? total
});




}
/// @nodoc
class __$ClaudeCapacityDtoCopyWithImpl<$Res>
    implements _$ClaudeCapacityDtoCopyWith<$Res> {
  __$ClaudeCapacityDtoCopyWithImpl(this._self, this._then);

  final _ClaudeCapacityDto _self;
  final $Res Function(_ClaudeCapacityDto) _then;

/// Create a copy of ClaudeCapacityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? free = freezed,Object? total = freezed,}) {
  return _then(_ClaudeCapacityDto(
free: freezed == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
