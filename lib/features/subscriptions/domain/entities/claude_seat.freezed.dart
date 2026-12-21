// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'claude_seat.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProgrammeCapacity {

 int get free; int get total;
/// Create a copy of ProgrammeCapacity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgrammeCapacityCopyWith<ProgrammeCapacity> get copyWith => _$ProgrammeCapacityCopyWithImpl<ProgrammeCapacity>(this as ProgrammeCapacity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProgrammeCapacity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgrammeCapacity&&(identical(other.free, _this.free) || other.free == _this.free)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as ProgrammeCapacity;
  return Object.hash(runtimeType,_this.free,_this.total);
}

@override
String toString() {
  final _this = this as ProgrammeCapacity;
  return 'ProgrammeCapacity(free: ${_this.free}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $ProgrammeCapacityCopyWith<$Res>  {
  factory $ProgrammeCapacityCopyWith(ProgrammeCapacity value, $Res Function(ProgrammeCapacity) _then) = _$ProgrammeCapacityCopyWithImpl;
@useResult
$Res call({
 int free, int total
});




}
/// @nodoc
class _$ProgrammeCapacityCopyWithImpl<$Res>
    implements $ProgrammeCapacityCopyWith<$Res> {
  _$ProgrammeCapacityCopyWithImpl(this._self, this._then);

  final ProgrammeCapacity _self;
  final $Res Function(ProgrammeCapacity) _then;

/// Create a copy of ProgrammeCapacity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? free = null,Object? total = null,}) {
  return _then(ProgrammeCapacity(
free: null == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgrammeCapacity].
extension ProgrammeCapacityPatterns on ProgrammeCapacity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgrammeCapacity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgrammeCapacity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgrammeCapacity value)  $default,){
final _that = this;
switch (_that) {
case _ProgrammeCapacity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgrammeCapacity value)?  $default,){
final _that = this;
switch (_that) {
case _ProgrammeCapacity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int free,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgrammeCapacity() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int free,  int total)  $default,) {final _that = this;
switch (_that) {
case _ProgrammeCapacity():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int free,  int total)?  $default,) {final _that = this;
switch (_that) {
case _ProgrammeCapacity() when $default != null:
return $default(_that.free,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _ProgrammeCapacity extends ProgrammeCapacity {
  const _ProgrammeCapacity({required this.free, required this.total}): super._();
  

@override final  int free;
@override final  int total;

/// Create a copy of ProgrammeCapacity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgrammeCapacityCopyWith<_ProgrammeCapacity> get copyWith => __$ProgrammeCapacityCopyWithImpl<_ProgrammeCapacity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgrammeCapacity&&(identical(other.free, free) || other.free == free)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,free,total);
}

@override
String toString() {
    return 'ProgrammeCapacity(free: $free, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ProgrammeCapacityCopyWith<$Res> implements $ProgrammeCapacityCopyWith<$Res> {
  factory _$ProgrammeCapacityCopyWith(_ProgrammeCapacity value, $Res Function(_ProgrammeCapacity) _then) = __$ProgrammeCapacityCopyWithImpl;
@override @useResult
$Res call({
 int free, int total
});




}
/// @nodoc
class __$ProgrammeCapacityCopyWithImpl<$Res>
    implements _$ProgrammeCapacityCopyWith<$Res> {
  __$ProgrammeCapacityCopyWithImpl(this._self, this._then);

  final _ProgrammeCapacity _self;
  final $Res Function(_ProgrammeCapacity) _then;

/// Create a copy of ProgrammeCapacity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? free = null,Object? total = null,}) {
  return _then(_ProgrammeCapacity(
free: null == free ? _self.free : free // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ClaudeSeat {

 ClaudeSeatState get state; ProgrammeCapacity get capacity; String get currency; ClaudeTier? get tier; int? get monthlyPriceCents; DateTime? get nextChargeAt;/// While cancelling: the last day the seat still works.
 DateTime? get accessUntil;/// Last day to fix a failed payment; null when unknown (no date shown).
 DateTime? get graceUntil;/// Monthly price of each tier as Stripe has it, in cents. A tier with no
/// entry has no known price: the app shows no amount for it.
 Map<ClaudeTier, int> get tierPriceCents;/// Tiers that cannot be asked for yet ("Próximamente").
 Set<ClaudeTier> get unavailableTiers;
/// Create a copy of ClaudeSeat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClaudeSeatCopyWith<ClaudeSeat> get copyWith => _$ClaudeSeatCopyWithImpl<ClaudeSeat>(this as ClaudeSeat, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClaudeSeat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClaudeSeat&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.monthlyPriceCents, _this.monthlyPriceCents) || other.monthlyPriceCents == _this.monthlyPriceCents)&&(identical(other.nextChargeAt, _this.nextChargeAt) || other.nextChargeAt == _this.nextChargeAt)&&(identical(other.accessUntil, _this.accessUntil) || other.accessUntil == _this.accessUntil)&&(identical(other.graceUntil, _this.graceUntil) || other.graceUntil == _this.graceUntil)&&const DeepCollectionEquality().equals(other.tierPriceCents, _this.tierPriceCents)&&const DeepCollectionEquality().equals(other.unavailableTiers, _this.unavailableTiers));
}


@override
int get hashCode {
  final _this = this as ClaudeSeat;
  return Object.hash(runtimeType,_this.state,_this.capacity,_this.currency,_this.tier,_this.monthlyPriceCents,_this.nextChargeAt,_this.accessUntil,_this.graceUntil,const DeepCollectionEquality().hash(_this.tierPriceCents),const DeepCollectionEquality().hash(_this.unavailableTiers));
}

@override
String toString() {
  final _this = this as ClaudeSeat;
  return 'ClaudeSeat(state: ${_this.state}, capacity: ${_this.capacity}, currency: ${_this.currency}, tier: ${_this.tier}, monthlyPriceCents: ${_this.monthlyPriceCents}, nextChargeAt: ${_this.nextChargeAt}, accessUntil: ${_this.accessUntil}, graceUntil: ${_this.graceUntil}, tierPriceCents: ${_this.tierPriceCents}, unavailableTiers: ${_this.unavailableTiers})';
}


}

/// @nodoc
abstract mixin class $ClaudeSeatCopyWith<$Res>  {
  factory $ClaudeSeatCopyWith(ClaudeSeat value, $Res Function(ClaudeSeat) _then) = _$ClaudeSeatCopyWithImpl;
@useResult
$Res call({
 ClaudeSeatState state, ProgrammeCapacity capacity, String currency, ClaudeTier? tier, int? monthlyPriceCents, DateTime? nextChargeAt, DateTime? accessUntil, DateTime? graceUntil, Map<ClaudeTier, int> tierPriceCents, Set<ClaudeTier> unavailableTiers
});


$ProgrammeCapacityCopyWith<$Res> get capacity;

}
/// @nodoc
class _$ClaudeSeatCopyWithImpl<$Res>
    implements $ClaudeSeatCopyWith<$Res> {
  _$ClaudeSeatCopyWithImpl(this._self, this._then);

  final ClaudeSeat _self;
  final $Res Function(ClaudeSeat) _then;

/// Create a copy of ClaudeSeat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? capacity = null,Object? currency = null,Object? tier = freezed,Object? monthlyPriceCents = freezed,Object? nextChargeAt = freezed,Object? accessUntil = freezed,Object? graceUntil = freezed,Object? tierPriceCents = null,Object? unavailableTiers = null,}) {
  return _then(ClaudeSeat(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ClaudeSeatState,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as ProgrammeCapacity,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as ClaudeTier?,monthlyPriceCents: freezed == monthlyPriceCents ? _self.monthlyPriceCents : monthlyPriceCents // ignore: cast_nullable_to_non_nullable
as int?,nextChargeAt: freezed == nextChargeAt ? _self.nextChargeAt : nextChargeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,graceUntil: freezed == graceUntil ? _self.graceUntil : graceUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,tierPriceCents: null == tierPriceCents ? _self.tierPriceCents : tierPriceCents // ignore: cast_nullable_to_non_nullable
as Map<ClaudeTier, int>,unavailableTiers: null == unavailableTiers ? _self.unavailableTiers : unavailableTiers // ignore: cast_nullable_to_non_nullable
as Set<ClaudeTier>,
  ));
}
/// Create a copy of ClaudeSeat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProgrammeCapacityCopyWith<$Res> get capacity {
  
  return $ProgrammeCapacityCopyWith<$Res>(_self.capacity, (value) {
    return _then(_self.copyWith(capacity: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClaudeSeat].
extension ClaudeSeatPatterns on ClaudeSeat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClaudeSeat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClaudeSeat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClaudeSeat value)  $default,){
final _that = this;
switch (_that) {
case _ClaudeSeat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClaudeSeat value)?  $default,){
final _that = this;
switch (_that) {
case _ClaudeSeat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClaudeSeatState state,  ProgrammeCapacity capacity,  String currency,  ClaudeTier? tier,  int? monthlyPriceCents,  DateTime? nextChargeAt,  DateTime? accessUntil,  DateTime? graceUntil,  Map<ClaudeTier, int> tierPriceCents,  Set<ClaudeTier> unavailableTiers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClaudeSeat() when $default != null:
return $default(_that.state,_that.capacity,_that.currency,_that.tier,_that.monthlyPriceCents,_that.nextChargeAt,_that.accessUntil,_that.graceUntil,_that.tierPriceCents,_that.unavailableTiers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClaudeSeatState state,  ProgrammeCapacity capacity,  String currency,  ClaudeTier? tier,  int? monthlyPriceCents,  DateTime? nextChargeAt,  DateTime? accessUntil,  DateTime? graceUntil,  Map<ClaudeTier, int> tierPriceCents,  Set<ClaudeTier> unavailableTiers)  $default,) {final _that = this;
switch (_that) {
case _ClaudeSeat():
return $default(_that.state,_that.capacity,_that.currency,_that.tier,_that.monthlyPriceCents,_that.nextChargeAt,_that.accessUntil,_that.graceUntil,_that.tierPriceCents,_that.unavailableTiers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClaudeSeatState state,  ProgrammeCapacity capacity,  String currency,  ClaudeTier? tier,  int? monthlyPriceCents,  DateTime? nextChargeAt,  DateTime? accessUntil,  DateTime? graceUntil,  Map<ClaudeTier, int> tierPriceCents,  Set<ClaudeTier> unavailableTiers)?  $default,) {final _that = this;
switch (_that) {
case _ClaudeSeat() when $default != null:
return $default(_that.state,_that.capacity,_that.currency,_that.tier,_that.monthlyPriceCents,_that.nextChargeAt,_that.accessUntil,_that.graceUntil,_that.tierPriceCents,_that.unavailableTiers);case _:
  return null;

}
}

}

/// @nodoc


class _ClaudeSeat implements ClaudeSeat {
  const _ClaudeSeat({required this.state, required this.capacity, required this.currency, this.tier, this.monthlyPriceCents, this.nextChargeAt, this.accessUntil, this.graceUntil,  Map<ClaudeTier, int> tierPriceCents = const <ClaudeTier, int>{},  Set<ClaudeTier> unavailableTiers = const <ClaudeTier>{}}): _tierPriceCents = tierPriceCents,_unavailableTiers = unavailableTiers;
  

@override final  ClaudeSeatState state;
@override final  ProgrammeCapacity capacity;
@override final  String currency;
@override final  ClaudeTier? tier;
@override final  int? monthlyPriceCents;
@override final  DateTime? nextChargeAt;
/// While cancelling: the last day the seat still works.
@override final  DateTime? accessUntil;
/// Last day to fix a failed payment; null when unknown (no date shown).
@override final  DateTime? graceUntil;
/// Monthly price of each tier as Stripe has it, in cents. A tier with no
/// entry has no known price: the app shows no amount for it.
 final  Map<ClaudeTier, int> _tierPriceCents;
/// Monthly price of each tier as Stripe has it, in cents. A tier with no
/// entry has no known price: the app shows no amount for it.
@override@JsonKey() Map<ClaudeTier, int> get tierPriceCents {
  if (_tierPriceCents is EqualUnmodifiableMapView) return _tierPriceCents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_tierPriceCents);
}

/// Tiers that cannot be asked for yet ("Próximamente").
 final  Set<ClaudeTier> _unavailableTiers;
/// Tiers that cannot be asked for yet ("Próximamente").
@override@JsonKey() Set<ClaudeTier> get unavailableTiers {
  if (_unavailableTiers is EqualUnmodifiableSetView) return _unavailableTiers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_unavailableTiers);
}


/// Create a copy of ClaudeSeat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClaudeSeatCopyWith<_ClaudeSeat> get copyWith => __$ClaudeSeatCopyWithImpl<_ClaudeSeat>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClaudeSeat&&(identical(other.state, state) || other.state == state)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.monthlyPriceCents, monthlyPriceCents) || other.monthlyPriceCents == monthlyPriceCents)&&(identical(other.nextChargeAt, nextChargeAt) || other.nextChargeAt == nextChargeAt)&&(identical(other.accessUntil, accessUntil) || other.accessUntil == accessUntil)&&(identical(other.graceUntil, graceUntil) || other.graceUntil == graceUntil)&&const DeepCollectionEquality().equals(other.tierPriceCents, _tierPriceCents)&&const DeepCollectionEquality().equals(other.unavailableTiers, _unavailableTiers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,state,capacity,currency,tier,monthlyPriceCents,nextChargeAt,accessUntil,graceUntil,const DeepCollectionEquality().hash(_tierPriceCents),const DeepCollectionEquality().hash(_unavailableTiers));
}

@override
String toString() {
    return 'ClaudeSeat(state: $state, capacity: $capacity, currency: $currency, tier: $tier, monthlyPriceCents: $monthlyPriceCents, nextChargeAt: $nextChargeAt, accessUntil: $accessUntil, graceUntil: $graceUntil, tierPriceCents: $tierPriceCents, unavailableTiers: $unavailableTiers)';
}


}

/// @nodoc
abstract mixin class _$ClaudeSeatCopyWith<$Res> implements $ClaudeSeatCopyWith<$Res> {
  factory _$ClaudeSeatCopyWith(_ClaudeSeat value, $Res Function(_ClaudeSeat) _then) = __$ClaudeSeatCopyWithImpl;
@override @useResult
$Res call({
 ClaudeSeatState state, ProgrammeCapacity capacity, String currency, ClaudeTier? tier, int? monthlyPriceCents, DateTime? nextChargeAt, DateTime? accessUntil, DateTime? graceUntil, Map<ClaudeTier, int> tierPriceCents, Set<ClaudeTier> unavailableTiers
});


@override $ProgrammeCapacityCopyWith<$Res> get capacity;

}
/// @nodoc
class __$ClaudeSeatCopyWithImpl<$Res>
    implements _$ClaudeSeatCopyWith<$Res> {
  __$ClaudeSeatCopyWithImpl(this._self, this._then);

  final _ClaudeSeat _self;
  final $Res Function(_ClaudeSeat) _then;

/// Create a copy of ClaudeSeat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? capacity = null,Object? currency = null,Object? tier = freezed,Object? monthlyPriceCents = freezed,Object? nextChargeAt = freezed,Object? accessUntil = freezed,Object? graceUntil = freezed,Object? tierPriceCents = null,Object? unavailableTiers = null,}) {
  return _then(_ClaudeSeat(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ClaudeSeatState,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as ProgrammeCapacity,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as ClaudeTier?,monthlyPriceCents: freezed == monthlyPriceCents ? _self.monthlyPriceCents : monthlyPriceCents // ignore: cast_nullable_to_non_nullable
as int?,nextChargeAt: freezed == nextChargeAt ? _self.nextChargeAt : nextChargeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,accessUntil: freezed == accessUntil ? _self.accessUntil : accessUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,graceUntil: freezed == graceUntil ? _self.graceUntil : graceUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,tierPriceCents: null == tierPriceCents ? _self._tierPriceCents : tierPriceCents // ignore: cast_nullable_to_non_nullable
as Map<ClaudeTier, int>,unavailableTiers: null == unavailableTiers ? _self._unavailableTiers : unavailableTiers // ignore: cast_nullable_to_non_nullable
as Set<ClaudeTier>,
  ));
}

/// Create a copy of ClaudeSeat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProgrammeCapacityCopyWith<$Res> get capacity {
  
  return $ProgrammeCapacityCopyWith<$Res>(_self.capacity, (value) {
    return _then(_self.copyWith(capacity: value));
  });
}
}

// dart format on
