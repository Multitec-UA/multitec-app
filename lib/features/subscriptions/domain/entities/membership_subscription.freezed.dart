// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'membership_subscription.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MembershipSubscription {

 MembershipState get state; int get amountCents; String get currency; bool get autoRenew; List<Invoice> get invoices;/// The receipts could not be read (Stripe refused or failed): the app
/// must not say there are none.
 bool get invoicesUnavailable; DateTime? get paidUntil; DateTime? get startedAt; DateTime? get nextChargeAt;/// Last day to fix a failed payment. Null when the API does not know it:
/// the UI then shows no date.
 DateTime? get graceUntil;/// How the application to join went; null when there is none.
 ApplicationOutcome? get application;/// Hours the board still has, while the application is pending.
 int? get applicationHoursLeft; Invoice? get lastPayment;
/// Create a copy of MembershipSubscription
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MembershipSubscriptionCopyWith<MembershipSubscription> get copyWith => _$MembershipSubscriptionCopyWithImpl<MembershipSubscription>(this as MembershipSubscription, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MembershipSubscription;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MembershipSubscription&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.autoRenew, _this.autoRenew) || other.autoRenew == _this.autoRenew)&&const DeepCollectionEquality().equals(other.invoices, _this.invoices)&&(identical(other.invoicesUnavailable, _this.invoicesUnavailable) || other.invoicesUnavailable == _this.invoicesUnavailable)&&(identical(other.paidUntil, _this.paidUntil) || other.paidUntil == _this.paidUntil)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.nextChargeAt, _this.nextChargeAt) || other.nextChargeAt == _this.nextChargeAt)&&(identical(other.graceUntil, _this.graceUntil) || other.graceUntil == _this.graceUntil)&&(identical(other.application, _this.application) || other.application == _this.application)&&(identical(other.applicationHoursLeft, _this.applicationHoursLeft) || other.applicationHoursLeft == _this.applicationHoursLeft)&&(identical(other.lastPayment, _this.lastPayment) || other.lastPayment == _this.lastPayment));
}


@override
int get hashCode {
  final _this = this as MembershipSubscription;
  return Object.hash(runtimeType,_this.state,_this.amountCents,_this.currency,_this.autoRenew,const DeepCollectionEquality().hash(_this.invoices),_this.invoicesUnavailable,_this.paidUntil,_this.startedAt,_this.nextChargeAt,_this.graceUntil,_this.application,_this.applicationHoursLeft,_this.lastPayment);
}

@override
String toString() {
  final _this = this as MembershipSubscription;
  return 'MembershipSubscription(state: ${_this.state}, amountCents: ${_this.amountCents}, currency: ${_this.currency}, autoRenew: ${_this.autoRenew}, invoices: ${_this.invoices}, invoicesUnavailable: ${_this.invoicesUnavailable}, paidUntil: ${_this.paidUntil}, startedAt: ${_this.startedAt}, nextChargeAt: ${_this.nextChargeAt}, graceUntil: ${_this.graceUntil}, application: ${_this.application}, applicationHoursLeft: ${_this.applicationHoursLeft}, lastPayment: ${_this.lastPayment})';
}


}

/// @nodoc
abstract mixin class $MembershipSubscriptionCopyWith<$Res>  {
  factory $MembershipSubscriptionCopyWith(MembershipSubscription value, $Res Function(MembershipSubscription) _then) = _$MembershipSubscriptionCopyWithImpl;
@useResult
$Res call({
 MembershipState state, int amountCents, String currency, bool autoRenew, List<Invoice> invoices, bool invoicesUnavailable, DateTime? paidUntil, DateTime? startedAt, DateTime? nextChargeAt, DateTime? graceUntil, ApplicationOutcome? application, int? applicationHoursLeft, Invoice? lastPayment
});


$InvoiceCopyWith<$Res>? get lastPayment;

}
/// @nodoc
class _$MembershipSubscriptionCopyWithImpl<$Res>
    implements $MembershipSubscriptionCopyWith<$Res> {
  _$MembershipSubscriptionCopyWithImpl(this._self, this._then);

  final MembershipSubscription _self;
  final $Res Function(MembershipSubscription) _then;

/// Create a copy of MembershipSubscription
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? amountCents = null,Object? currency = null,Object? autoRenew = null,Object? invoices = null,Object? invoicesUnavailable = null,Object? paidUntil = freezed,Object? startedAt = freezed,Object? nextChargeAt = freezed,Object? graceUntil = freezed,Object? application = freezed,Object? applicationHoursLeft = freezed,Object? lastPayment = freezed,}) {
  return _then(MembershipSubscription(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as MembershipState,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,autoRenew: null == autoRenew ? _self.autoRenew : autoRenew // ignore: cast_nullable_to_non_nullable
as bool,invoices: null == invoices ? _self.invoices : invoices // ignore: cast_nullable_to_non_nullable
as List<Invoice>,invoicesUnavailable: null == invoicesUnavailable ? _self.invoicesUnavailable : invoicesUnavailable // ignore: cast_nullable_to_non_nullable
as bool,paidUntil: freezed == paidUntil ? _self.paidUntil : paidUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextChargeAt: freezed == nextChargeAt ? _self.nextChargeAt : nextChargeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,graceUntil: freezed == graceUntil ? _self.graceUntil : graceUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,application: freezed == application ? _self.application : application // ignore: cast_nullable_to_non_nullable
as ApplicationOutcome?,applicationHoursLeft: freezed == applicationHoursLeft ? _self.applicationHoursLeft : applicationHoursLeft // ignore: cast_nullable_to_non_nullable
as int?,lastPayment: freezed == lastPayment ? _self.lastPayment : lastPayment // ignore: cast_nullable_to_non_nullable
as Invoice?,
  ));
}
/// Create a copy of MembershipSubscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res>? get lastPayment {
    if (_self.lastPayment == null) {
    return null;
  }

  return $InvoiceCopyWith<$Res>(_self.lastPayment!, (value) {
    return _then(_self.copyWith(lastPayment: value));
  });
}
}


/// Adds pattern-matching-related methods to [MembershipSubscription].
extension MembershipSubscriptionPatterns on MembershipSubscription {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MembershipSubscription value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MembershipSubscription() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MembershipSubscription value)  $default,){
final _that = this;
switch (_that) {
case _MembershipSubscription():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MembershipSubscription value)?  $default,){
final _that = this;
switch (_that) {
case _MembershipSubscription() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MembershipState state,  int amountCents,  String currency,  bool autoRenew,  List<Invoice> invoices,  bool invoicesUnavailable,  DateTime? paidUntil,  DateTime? startedAt,  DateTime? nextChargeAt,  DateTime? graceUntil,  ApplicationOutcome? application,  int? applicationHoursLeft,  Invoice? lastPayment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MembershipSubscription() when $default != null:
return $default(_that.state,_that.amountCents,_that.currency,_that.autoRenew,_that.invoices,_that.invoicesUnavailable,_that.paidUntil,_that.startedAt,_that.nextChargeAt,_that.graceUntil,_that.application,_that.applicationHoursLeft,_that.lastPayment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MembershipState state,  int amountCents,  String currency,  bool autoRenew,  List<Invoice> invoices,  bool invoicesUnavailable,  DateTime? paidUntil,  DateTime? startedAt,  DateTime? nextChargeAt,  DateTime? graceUntil,  ApplicationOutcome? application,  int? applicationHoursLeft,  Invoice? lastPayment)  $default,) {final _that = this;
switch (_that) {
case _MembershipSubscription():
return $default(_that.state,_that.amountCents,_that.currency,_that.autoRenew,_that.invoices,_that.invoicesUnavailable,_that.paidUntil,_that.startedAt,_that.nextChargeAt,_that.graceUntil,_that.application,_that.applicationHoursLeft,_that.lastPayment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MembershipState state,  int amountCents,  String currency,  bool autoRenew,  List<Invoice> invoices,  bool invoicesUnavailable,  DateTime? paidUntil,  DateTime? startedAt,  DateTime? nextChargeAt,  DateTime? graceUntil,  ApplicationOutcome? application,  int? applicationHoursLeft,  Invoice? lastPayment)?  $default,) {final _that = this;
switch (_that) {
case _MembershipSubscription() when $default != null:
return $default(_that.state,_that.amountCents,_that.currency,_that.autoRenew,_that.invoices,_that.invoicesUnavailable,_that.paidUntil,_that.startedAt,_that.nextChargeAt,_that.graceUntil,_that.application,_that.applicationHoursLeft,_that.lastPayment);case _:
  return null;

}
}

}

/// @nodoc


class _MembershipSubscription extends MembershipSubscription {
  const _MembershipSubscription({required this.state, required this.amountCents, required this.currency, required this.autoRenew,  List<Invoice> invoices = const <Invoice>[], this.invoicesUnavailable = false, this.paidUntil, this.startedAt, this.nextChargeAt, this.graceUntil, this.application, this.applicationHoursLeft, this.lastPayment}): _invoices = invoices,super._();
  

@override final  MembershipState state;
@override final  int amountCents;
@override final  String currency;
@override final  bool autoRenew;
 final  List<Invoice> _invoices;
@override@JsonKey() List<Invoice> get invoices {
  if (_invoices is EqualUnmodifiableListView) return _invoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_invoices);
}

/// The receipts could not be read (Stripe refused or failed): the app
/// must not say there are none.
@override@JsonKey() final  bool invoicesUnavailable;
@override final  DateTime? paidUntil;
@override final  DateTime? startedAt;
@override final  DateTime? nextChargeAt;
/// Last day to fix a failed payment. Null when the API does not know it:
/// the UI then shows no date.
@override final  DateTime? graceUntil;
/// How the application to join went; null when there is none.
@override final  ApplicationOutcome? application;
/// Hours the board still has, while the application is pending.
@override final  int? applicationHoursLeft;
@override final  Invoice? lastPayment;

/// Create a copy of MembershipSubscription
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MembershipSubscriptionCopyWith<_MembershipSubscription> get copyWith => __$MembershipSubscriptionCopyWithImpl<_MembershipSubscription>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MembershipSubscription&&(identical(other.state, state) || other.state == state)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.autoRenew, autoRenew) || other.autoRenew == autoRenew)&&const DeepCollectionEquality().equals(other.invoices, _invoices)&&(identical(other.invoicesUnavailable, invoicesUnavailable) || other.invoicesUnavailable == invoicesUnavailable)&&(identical(other.paidUntil, paidUntil) || other.paidUntil == paidUntil)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.nextChargeAt, nextChargeAt) || other.nextChargeAt == nextChargeAt)&&(identical(other.graceUntil, graceUntil) || other.graceUntil == graceUntil)&&(identical(other.application, application) || other.application == application)&&(identical(other.applicationHoursLeft, applicationHoursLeft) || other.applicationHoursLeft == applicationHoursLeft)&&(identical(other.lastPayment, lastPayment) || other.lastPayment == lastPayment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,state,amountCents,currency,autoRenew,const DeepCollectionEquality().hash(_invoices),invoicesUnavailable,paidUntil,startedAt,nextChargeAt,graceUntil,application,applicationHoursLeft,lastPayment);
}

@override
String toString() {
    return 'MembershipSubscription(state: $state, amountCents: $amountCents, currency: $currency, autoRenew: $autoRenew, invoices: $invoices, invoicesUnavailable: $invoicesUnavailable, paidUntil: $paidUntil, startedAt: $startedAt, nextChargeAt: $nextChargeAt, graceUntil: $graceUntil, application: $application, applicationHoursLeft: $applicationHoursLeft, lastPayment: $lastPayment)';
}


}

/// @nodoc
abstract mixin class _$MembershipSubscriptionCopyWith<$Res> implements $MembershipSubscriptionCopyWith<$Res> {
  factory _$MembershipSubscriptionCopyWith(_MembershipSubscription value, $Res Function(_MembershipSubscription) _then) = __$MembershipSubscriptionCopyWithImpl;
@override @useResult
$Res call({
 MembershipState state, int amountCents, String currency, bool autoRenew, List<Invoice> invoices, bool invoicesUnavailable, DateTime? paidUntil, DateTime? startedAt, DateTime? nextChargeAt, DateTime? graceUntil, ApplicationOutcome? application, int? applicationHoursLeft, Invoice? lastPayment
});


@override $InvoiceCopyWith<$Res>? get lastPayment;

}
/// @nodoc
class __$MembershipSubscriptionCopyWithImpl<$Res>
    implements _$MembershipSubscriptionCopyWith<$Res> {
  __$MembershipSubscriptionCopyWithImpl(this._self, this._then);

  final _MembershipSubscription _self;
  final $Res Function(_MembershipSubscription) _then;

/// Create a copy of MembershipSubscription
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? amountCents = null,Object? currency = null,Object? autoRenew = null,Object? invoices = null,Object? invoicesUnavailable = null,Object? paidUntil = freezed,Object? startedAt = freezed,Object? nextChargeAt = freezed,Object? graceUntil = freezed,Object? application = freezed,Object? applicationHoursLeft = freezed,Object? lastPayment = freezed,}) {
  return _then(_MembershipSubscription(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as MembershipState,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,autoRenew: null == autoRenew ? _self.autoRenew : autoRenew // ignore: cast_nullable_to_non_nullable
as bool,invoices: null == invoices ? _self._invoices : invoices // ignore: cast_nullable_to_non_nullable
as List<Invoice>,invoicesUnavailable: null == invoicesUnavailable ? _self.invoicesUnavailable : invoicesUnavailable // ignore: cast_nullable_to_non_nullable
as bool,paidUntil: freezed == paidUntil ? _self.paidUntil : paidUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextChargeAt: freezed == nextChargeAt ? _self.nextChargeAt : nextChargeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,graceUntil: freezed == graceUntil ? _self.graceUntil : graceUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,application: freezed == application ? _self.application : application // ignore: cast_nullable_to_non_nullable
as ApplicationOutcome?,applicationHoursLeft: freezed == applicationHoursLeft ? _self.applicationHoursLeft : applicationHoursLeft // ignore: cast_nullable_to_non_nullable
as int?,lastPayment: freezed == lastPayment ? _self.lastPayment : lastPayment // ignore: cast_nullable_to_non_nullable
as Invoice?,
  ));
}

/// Create a copy of MembershipSubscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res>? get lastPayment {
    if (_self.lastPayment == null) {
    return null;
  }

  return $InvoiceCopyWith<$Res>(_self.lastPayment!, (value) {
    return _then(_self.copyWith(lastPayment: value));
  });
}
}

// dart format on
