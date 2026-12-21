// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'renewal_quote.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RenewalQuote {

 DateTime get newPaidUntil; int get amountCents; String get currency;/// Days still running that the renewal keeps.
 int get daysKept; DateTime? get currentPaidUntil;
/// Create a copy of RenewalQuote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenewalQuoteCopyWith<RenewalQuote> get copyWith => _$RenewalQuoteCopyWithImpl<RenewalQuote>(this as RenewalQuote, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RenewalQuote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenewalQuote&&(identical(other.newPaidUntil, _this.newPaidUntil) || other.newPaidUntil == _this.newPaidUntil)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.daysKept, _this.daysKept) || other.daysKept == _this.daysKept)&&(identical(other.currentPaidUntil, _this.currentPaidUntil) || other.currentPaidUntil == _this.currentPaidUntil));
}


@override
int get hashCode {
  final _this = this as RenewalQuote;
  return Object.hash(runtimeType,_this.newPaidUntil,_this.amountCents,_this.currency,_this.daysKept,_this.currentPaidUntil);
}

@override
String toString() {
  final _this = this as RenewalQuote;
  return 'RenewalQuote(newPaidUntil: ${_this.newPaidUntil}, amountCents: ${_this.amountCents}, currency: ${_this.currency}, daysKept: ${_this.daysKept}, currentPaidUntil: ${_this.currentPaidUntil})';
}


}

/// @nodoc
abstract mixin class $RenewalQuoteCopyWith<$Res>  {
  factory $RenewalQuoteCopyWith(RenewalQuote value, $Res Function(RenewalQuote) _then) = _$RenewalQuoteCopyWithImpl;
@useResult
$Res call({
 DateTime newPaidUntil, int amountCents, String currency, int daysKept, DateTime? currentPaidUntil
});




}
/// @nodoc
class _$RenewalQuoteCopyWithImpl<$Res>
    implements $RenewalQuoteCopyWith<$Res> {
  _$RenewalQuoteCopyWithImpl(this._self, this._then);

  final RenewalQuote _self;
  final $Res Function(RenewalQuote) _then;

/// Create a copy of RenewalQuote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? newPaidUntil = null,Object? amountCents = null,Object? currency = null,Object? daysKept = null,Object? currentPaidUntil = freezed,}) {
  return _then(RenewalQuote(
newPaidUntil: null == newPaidUntil ? _self.newPaidUntil : newPaidUntil // ignore: cast_nullable_to_non_nullable
as DateTime,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,daysKept: null == daysKept ? _self.daysKept : daysKept // ignore: cast_nullable_to_non_nullable
as int,currentPaidUntil: freezed == currentPaidUntil ? _self.currentPaidUntil : currentPaidUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RenewalQuote].
extension RenewalQuotePatterns on RenewalQuote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenewalQuote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenewalQuote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenewalQuote value)  $default,){
final _that = this;
switch (_that) {
case _RenewalQuote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenewalQuote value)?  $default,){
final _that = this;
switch (_that) {
case _RenewalQuote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime newPaidUntil,  int amountCents,  String currency,  int daysKept,  DateTime? currentPaidUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenewalQuote() when $default != null:
return $default(_that.newPaidUntil,_that.amountCents,_that.currency,_that.daysKept,_that.currentPaidUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime newPaidUntil,  int amountCents,  String currency,  int daysKept,  DateTime? currentPaidUntil)  $default,) {final _that = this;
switch (_that) {
case _RenewalQuote():
return $default(_that.newPaidUntil,_that.amountCents,_that.currency,_that.daysKept,_that.currentPaidUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime newPaidUntil,  int amountCents,  String currency,  int daysKept,  DateTime? currentPaidUntil)?  $default,) {final _that = this;
switch (_that) {
case _RenewalQuote() when $default != null:
return $default(_that.newPaidUntil,_that.amountCents,_that.currency,_that.daysKept,_that.currentPaidUntil);case _:
  return null;

}
}

}

/// @nodoc


class _RenewalQuote implements RenewalQuote {
  const _RenewalQuote({required this.newPaidUntil, required this.amountCents, required this.currency, required this.daysKept, this.currentPaidUntil});
  

@override final  DateTime newPaidUntil;
@override final  int amountCents;
@override final  String currency;
/// Days still running that the renewal keeps.
@override final  int daysKept;
@override final  DateTime? currentPaidUntil;

/// Create a copy of RenewalQuote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenewalQuoteCopyWith<_RenewalQuote> get copyWith => __$RenewalQuoteCopyWithImpl<_RenewalQuote>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenewalQuote&&(identical(other.newPaidUntil, newPaidUntil) || other.newPaidUntil == newPaidUntil)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.daysKept, daysKept) || other.daysKept == daysKept)&&(identical(other.currentPaidUntil, currentPaidUntil) || other.currentPaidUntil == currentPaidUntil));
}


@override
int get hashCode {
    return Object.hash(runtimeType,newPaidUntil,amountCents,currency,daysKept,currentPaidUntil);
}

@override
String toString() {
    return 'RenewalQuote(newPaidUntil: $newPaidUntil, amountCents: $amountCents, currency: $currency, daysKept: $daysKept, currentPaidUntil: $currentPaidUntil)';
}


}

/// @nodoc
abstract mixin class _$RenewalQuoteCopyWith<$Res> implements $RenewalQuoteCopyWith<$Res> {
  factory _$RenewalQuoteCopyWith(_RenewalQuote value, $Res Function(_RenewalQuote) _then) = __$RenewalQuoteCopyWithImpl;
@override @useResult
$Res call({
 DateTime newPaidUntil, int amountCents, String currency, int daysKept, DateTime? currentPaidUntil
});




}
/// @nodoc
class __$RenewalQuoteCopyWithImpl<$Res>
    implements _$RenewalQuoteCopyWith<$Res> {
  __$RenewalQuoteCopyWithImpl(this._self, this._then);

  final _RenewalQuote _self;
  final $Res Function(_RenewalQuote) _then;

/// Create a copy of RenewalQuote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? newPaidUntil = null,Object? amountCents = null,Object? currency = null,Object? daysKept = null,Object? currentPaidUntil = freezed,}) {
  return _then(_RenewalQuote(
newPaidUntil: null == newPaidUntil ? _self.newPaidUntil : newPaidUntil // ignore: cast_nullable_to_non_nullable
as DateTime,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,daysKept: null == daysKept ? _self.daysKept : daysKept // ignore: cast_nullable_to_non_nullable
as int,currentPaidUntil: freezed == currentPaidUntil ? _self.currentPaidUntil : currentPaidUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
