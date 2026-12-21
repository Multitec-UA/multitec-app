// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'membership_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MembershipDto {

@JsonKey(name: 'next_charge', fromJson: readDate) DateTime? get nextCharge;@JsonKey(name: 'cancel_at_period_end') bool get cancelAtPeriodEnd;@JsonKey(name: 'renewal_due') bool get renewalDue;@JsonKey(name: 'started_at', fromJson: readDate) DateTime? get startedAt;@JsonKey(name: 'amount_cents') int get amountCents; String get currency;@JsonKey(name: 'last_payment', fromJson: _parseLastPayment) InvoiceDto? get lastPayment;@JsonKey(fromJson: _parseInvoices) List<InvoiceDto> get invoices; String? get application;@JsonKey(name: 'payment_failed', readValue: _readPaymentFailed) bool get paymentFailed;@JsonKey(name: 'grace_until', fromJson: readDate) DateTime? get graceUntil;@JsonKey(name: 'hours_left') int? get hoursLeft;@JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable) bool get invoicesUnavailable;
/// Create a copy of MembershipDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MembershipDtoCopyWith<MembershipDto> get copyWith => _$MembershipDtoCopyWithImpl<MembershipDto>(this as MembershipDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MembershipDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MembershipDto&&(identical(other.nextCharge, _this.nextCharge) || other.nextCharge == _this.nextCharge)&&(identical(other.cancelAtPeriodEnd, _this.cancelAtPeriodEnd) || other.cancelAtPeriodEnd == _this.cancelAtPeriodEnd)&&(identical(other.renewalDue, _this.renewalDue) || other.renewalDue == _this.renewalDue)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.lastPayment, _this.lastPayment) || other.lastPayment == _this.lastPayment)&&const DeepCollectionEquality().equals(other.invoices, _this.invoices)&&(identical(other.application, _this.application) || other.application == _this.application)&&(identical(other.paymentFailed, _this.paymentFailed) || other.paymentFailed == _this.paymentFailed)&&(identical(other.graceUntil, _this.graceUntil) || other.graceUntil == _this.graceUntil)&&(identical(other.hoursLeft, _this.hoursLeft) || other.hoursLeft == _this.hoursLeft)&&(identical(other.invoicesUnavailable, _this.invoicesUnavailable) || other.invoicesUnavailable == _this.invoicesUnavailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MembershipDto;
  return Object.hash(runtimeType,_this.nextCharge,_this.cancelAtPeriodEnd,_this.renewalDue,_this.startedAt,_this.amountCents,_this.currency,_this.lastPayment,const DeepCollectionEquality().hash(_this.invoices),_this.application,_this.paymentFailed,_this.graceUntil,_this.hoursLeft,_this.invoicesUnavailable);
}

@override
String toString() {
  final _this = this as MembershipDto;
  return 'MembershipDto(nextCharge: ${_this.nextCharge}, cancelAtPeriodEnd: ${_this.cancelAtPeriodEnd}, renewalDue: ${_this.renewalDue}, startedAt: ${_this.startedAt}, amountCents: ${_this.amountCents}, currency: ${_this.currency}, lastPayment: ${_this.lastPayment}, invoices: ${_this.invoices}, application: ${_this.application}, paymentFailed: ${_this.paymentFailed}, graceUntil: ${_this.graceUntil}, hoursLeft: ${_this.hoursLeft}, invoicesUnavailable: ${_this.invoicesUnavailable})';
}


}

/// @nodoc
abstract mixin class $MembershipDtoCopyWith<$Res>  {
  factory $MembershipDtoCopyWith(MembershipDto value, $Res Function(MembershipDto) _then) = _$MembershipDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'next_charge', fromJson: readDate) DateTime? nextCharge,@JsonKey(name: 'cancel_at_period_end') bool cancelAtPeriodEnd,@JsonKey(name: 'renewal_due') bool renewalDue,@JsonKey(name: 'started_at', fromJson: readDate) DateTime? startedAt,@JsonKey(name: 'amount_cents') int amountCents, String currency,@JsonKey(name: 'last_payment', fromJson: _parseLastPayment) InvoiceDto? lastPayment,@JsonKey(fromJson: _parseInvoices) List<InvoiceDto> invoices, String? application,@JsonKey(name: 'payment_failed', readValue: _readPaymentFailed) bool paymentFailed,@JsonKey(name: 'grace_until', fromJson: readDate) DateTime? graceUntil,@JsonKey(name: 'hours_left') int? hoursLeft,@JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable) bool invoicesUnavailable
});


$InvoiceDtoCopyWith<$Res>? get lastPayment;

}
/// @nodoc
class _$MembershipDtoCopyWithImpl<$Res>
    implements $MembershipDtoCopyWith<$Res> {
  _$MembershipDtoCopyWithImpl(this._self, this._then);

  final MembershipDto _self;
  final $Res Function(MembershipDto) _then;

/// Create a copy of MembershipDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nextCharge = freezed,Object? cancelAtPeriodEnd = null,Object? renewalDue = null,Object? startedAt = freezed,Object? amountCents = null,Object? currency = null,Object? lastPayment = freezed,Object? invoices = null,Object? application = freezed,Object? paymentFailed = null,Object? graceUntil = freezed,Object? hoursLeft = freezed,Object? invoicesUnavailable = null,}) {
  return _then(MembershipDto(
nextCharge: freezed == nextCharge ? _self.nextCharge : nextCharge // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelAtPeriodEnd: null == cancelAtPeriodEnd ? _self.cancelAtPeriodEnd : cancelAtPeriodEnd // ignore: cast_nullable_to_non_nullable
as bool,renewalDue: null == renewalDue ? _self.renewalDue : renewalDue // ignore: cast_nullable_to_non_nullable
as bool,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,lastPayment: freezed == lastPayment ? _self.lastPayment : lastPayment // ignore: cast_nullable_to_non_nullable
as InvoiceDto?,invoices: null == invoices ? _self.invoices : invoices // ignore: cast_nullable_to_non_nullable
as List<InvoiceDto>,application: freezed == application ? _self.application : application // ignore: cast_nullable_to_non_nullable
as String?,paymentFailed: null == paymentFailed ? _self.paymentFailed : paymentFailed // ignore: cast_nullable_to_non_nullable
as bool,graceUntil: freezed == graceUntil ? _self.graceUntil : graceUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,hoursLeft: freezed == hoursLeft ? _self.hoursLeft : hoursLeft // ignore: cast_nullable_to_non_nullable
as int?,invoicesUnavailable: null == invoicesUnavailable ? _self.invoicesUnavailable : invoicesUnavailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of MembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceDtoCopyWith<$Res>? get lastPayment {
    if (_self.lastPayment == null) {
    return null;
  }

  return $InvoiceDtoCopyWith<$Res>(_self.lastPayment!, (value) {
    return _then(_self.copyWith(lastPayment: value));
  });
}
}


/// Adds pattern-matching-related methods to [MembershipDto].
extension MembershipDtoPatterns on MembershipDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MembershipDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MembershipDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MembershipDto value)  $default,){
final _that = this;
switch (_that) {
case _MembershipDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MembershipDto value)?  $default,){
final _that = this;
switch (_that) {
case _MembershipDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'next_charge', fromJson: readDate)  DateTime? nextCharge, @JsonKey(name: 'cancel_at_period_end')  bool cancelAtPeriodEnd, @JsonKey(name: 'renewal_due')  bool renewalDue, @JsonKey(name: 'started_at', fromJson: readDate)  DateTime? startedAt, @JsonKey(name: 'amount_cents')  int amountCents,  String currency, @JsonKey(name: 'last_payment', fromJson: _parseLastPayment)  InvoiceDto? lastPayment, @JsonKey(fromJson: _parseInvoices)  List<InvoiceDto> invoices,  String? application, @JsonKey(name: 'payment_failed', readValue: _readPaymentFailed)  bool paymentFailed, @JsonKey(name: 'grace_until', fromJson: readDate)  DateTime? graceUntil, @JsonKey(name: 'hours_left')  int? hoursLeft, @JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable)  bool invoicesUnavailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MembershipDto() when $default != null:
return $default(_that.nextCharge,_that.cancelAtPeriodEnd,_that.renewalDue,_that.startedAt,_that.amountCents,_that.currency,_that.lastPayment,_that.invoices,_that.application,_that.paymentFailed,_that.graceUntil,_that.hoursLeft,_that.invoicesUnavailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'next_charge', fromJson: readDate)  DateTime? nextCharge, @JsonKey(name: 'cancel_at_period_end')  bool cancelAtPeriodEnd, @JsonKey(name: 'renewal_due')  bool renewalDue, @JsonKey(name: 'started_at', fromJson: readDate)  DateTime? startedAt, @JsonKey(name: 'amount_cents')  int amountCents,  String currency, @JsonKey(name: 'last_payment', fromJson: _parseLastPayment)  InvoiceDto? lastPayment, @JsonKey(fromJson: _parseInvoices)  List<InvoiceDto> invoices,  String? application, @JsonKey(name: 'payment_failed', readValue: _readPaymentFailed)  bool paymentFailed, @JsonKey(name: 'grace_until', fromJson: readDate)  DateTime? graceUntil, @JsonKey(name: 'hours_left')  int? hoursLeft, @JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable)  bool invoicesUnavailable)  $default,) {final _that = this;
switch (_that) {
case _MembershipDto():
return $default(_that.nextCharge,_that.cancelAtPeriodEnd,_that.renewalDue,_that.startedAt,_that.amountCents,_that.currency,_that.lastPayment,_that.invoices,_that.application,_that.paymentFailed,_that.graceUntil,_that.hoursLeft,_that.invoicesUnavailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'next_charge', fromJson: readDate)  DateTime? nextCharge, @JsonKey(name: 'cancel_at_period_end')  bool cancelAtPeriodEnd, @JsonKey(name: 'renewal_due')  bool renewalDue, @JsonKey(name: 'started_at', fromJson: readDate)  DateTime? startedAt, @JsonKey(name: 'amount_cents')  int amountCents,  String currency, @JsonKey(name: 'last_payment', fromJson: _parseLastPayment)  InvoiceDto? lastPayment, @JsonKey(fromJson: _parseInvoices)  List<InvoiceDto> invoices,  String? application, @JsonKey(name: 'payment_failed', readValue: _readPaymentFailed)  bool paymentFailed, @JsonKey(name: 'grace_until', fromJson: readDate)  DateTime? graceUntil, @JsonKey(name: 'hours_left')  int? hoursLeft, @JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable)  bool invoicesUnavailable)?  $default,) {final _that = this;
switch (_that) {
case _MembershipDto() when $default != null:
return $default(_that.nextCharge,_that.cancelAtPeriodEnd,_that.renewalDue,_that.startedAt,_that.amountCents,_that.currency,_that.lastPayment,_that.invoices,_that.application,_that.paymentFailed,_that.graceUntil,_that.hoursLeft,_that.invoicesUnavailable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MembershipDto extends MembershipDto {
  const _MembershipDto({@JsonKey(name: 'next_charge', fromJson: readDate) this.nextCharge, @JsonKey(name: 'cancel_at_period_end') this.cancelAtPeriodEnd = false, @JsonKey(name: 'renewal_due') this.renewalDue = false, @JsonKey(name: 'started_at', fromJson: readDate) this.startedAt, @JsonKey(name: 'amount_cents') this.amountCents = 1200, this.currency = 'EUR', @JsonKey(name: 'last_payment', fromJson: _parseLastPayment) this.lastPayment, @JsonKey(fromJson: _parseInvoices)  List<InvoiceDto> invoices = const <InvoiceDto>[], this.application, @JsonKey(name: 'payment_failed', readValue: _readPaymentFailed) this.paymentFailed = false, @JsonKey(name: 'grace_until', fromJson: readDate) this.graceUntil, @JsonKey(name: 'hours_left') this.hoursLeft, @JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable) this.invoicesUnavailable = false}): _invoices = invoices,super._();
  factory _MembershipDto.fromJson(Map<String, dynamic> json) => _$MembershipDtoFromJson(json);

@override@JsonKey(name: 'next_charge', fromJson: readDate) final  DateTime? nextCharge;
@override@JsonKey(name: 'cancel_at_period_end') final  bool cancelAtPeriodEnd;
@override@JsonKey(name: 'renewal_due') final  bool renewalDue;
@override@JsonKey(name: 'started_at', fromJson: readDate) final  DateTime? startedAt;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey() final  String currency;
@override@JsonKey(name: 'last_payment', fromJson: _parseLastPayment) final  InvoiceDto? lastPayment;
 final  List<InvoiceDto> _invoices;
@override@JsonKey(fromJson: _parseInvoices) List<InvoiceDto> get invoices {
  if (_invoices is EqualUnmodifiableListView) return _invoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_invoices);
}

@override final  String? application;
@override@JsonKey(name: 'payment_failed', readValue: _readPaymentFailed) final  bool paymentFailed;
@override@JsonKey(name: 'grace_until', fromJson: readDate) final  DateTime? graceUntil;
@override@JsonKey(name: 'hours_left') final  int? hoursLeft;
@override@JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable) final  bool invoicesUnavailable;

/// Create a copy of MembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MembershipDtoCopyWith<_MembershipDto> get copyWith => __$MembershipDtoCopyWithImpl<_MembershipDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MembershipDto&&(identical(other.nextCharge, nextCharge) || other.nextCharge == nextCharge)&&(identical(other.cancelAtPeriodEnd, cancelAtPeriodEnd) || other.cancelAtPeriodEnd == cancelAtPeriodEnd)&&(identical(other.renewalDue, renewalDue) || other.renewalDue == renewalDue)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.lastPayment, lastPayment) || other.lastPayment == lastPayment)&&const DeepCollectionEquality().equals(other.invoices, _invoices)&&(identical(other.application, application) || other.application == application)&&(identical(other.paymentFailed, paymentFailed) || other.paymentFailed == paymentFailed)&&(identical(other.graceUntil, graceUntil) || other.graceUntil == graceUntil)&&(identical(other.hoursLeft, hoursLeft) || other.hoursLeft == hoursLeft)&&(identical(other.invoicesUnavailable, invoicesUnavailable) || other.invoicesUnavailable == invoicesUnavailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,nextCharge,cancelAtPeriodEnd,renewalDue,startedAt,amountCents,currency,lastPayment,const DeepCollectionEquality().hash(_invoices),application,paymentFailed,graceUntil,hoursLeft,invoicesUnavailable);
}

@override
String toString() {
    return 'MembershipDto(nextCharge: $nextCharge, cancelAtPeriodEnd: $cancelAtPeriodEnd, renewalDue: $renewalDue, startedAt: $startedAt, amountCents: $amountCents, currency: $currency, lastPayment: $lastPayment, invoices: $invoices, application: $application, paymentFailed: $paymentFailed, graceUntil: $graceUntil, hoursLeft: $hoursLeft, invoicesUnavailable: $invoicesUnavailable)';
}


}

/// @nodoc
abstract mixin class _$MembershipDtoCopyWith<$Res> implements $MembershipDtoCopyWith<$Res> {
  factory _$MembershipDtoCopyWith(_MembershipDto value, $Res Function(_MembershipDto) _then) = __$MembershipDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'next_charge', fromJson: readDate) DateTime? nextCharge,@JsonKey(name: 'cancel_at_period_end') bool cancelAtPeriodEnd,@JsonKey(name: 'renewal_due') bool renewalDue,@JsonKey(name: 'started_at', fromJson: readDate) DateTime? startedAt,@JsonKey(name: 'amount_cents') int amountCents, String currency,@JsonKey(name: 'last_payment', fromJson: _parseLastPayment) InvoiceDto? lastPayment,@JsonKey(fromJson: _parseInvoices) List<InvoiceDto> invoices, String? application,@JsonKey(name: 'payment_failed', readValue: _readPaymentFailed) bool paymentFailed,@JsonKey(name: 'grace_until', fromJson: readDate) DateTime? graceUntil,@JsonKey(name: 'hours_left') int? hoursLeft,@JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable) bool invoicesUnavailable
});


@override $InvoiceDtoCopyWith<$Res>? get lastPayment;

}
/// @nodoc
class __$MembershipDtoCopyWithImpl<$Res>
    implements _$MembershipDtoCopyWith<$Res> {
  __$MembershipDtoCopyWithImpl(this._self, this._then);

  final _MembershipDto _self;
  final $Res Function(_MembershipDto) _then;

/// Create a copy of MembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nextCharge = freezed,Object? cancelAtPeriodEnd = null,Object? renewalDue = null,Object? startedAt = freezed,Object? amountCents = null,Object? currency = null,Object? lastPayment = freezed,Object? invoices = null,Object? application = freezed,Object? paymentFailed = null,Object? graceUntil = freezed,Object? hoursLeft = freezed,Object? invoicesUnavailable = null,}) {
  return _then(_MembershipDto(
nextCharge: freezed == nextCharge ? _self.nextCharge : nextCharge // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelAtPeriodEnd: null == cancelAtPeriodEnd ? _self.cancelAtPeriodEnd : cancelAtPeriodEnd // ignore: cast_nullable_to_non_nullable
as bool,renewalDue: null == renewalDue ? _self.renewalDue : renewalDue // ignore: cast_nullable_to_non_nullable
as bool,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,lastPayment: freezed == lastPayment ? _self.lastPayment : lastPayment // ignore: cast_nullable_to_non_nullable
as InvoiceDto?,invoices: null == invoices ? _self._invoices : invoices // ignore: cast_nullable_to_non_nullable
as List<InvoiceDto>,application: freezed == application ? _self.application : application // ignore: cast_nullable_to_non_nullable
as String?,paymentFailed: null == paymentFailed ? _self.paymentFailed : paymentFailed // ignore: cast_nullable_to_non_nullable
as bool,graceUntil: freezed == graceUntil ? _self.graceUntil : graceUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,hoursLeft: freezed == hoursLeft ? _self.hoursLeft : hoursLeft // ignore: cast_nullable_to_non_nullable
as int?,invoicesUnavailable: null == invoicesUnavailable ? _self.invoicesUnavailable : invoicesUnavailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceDtoCopyWith<$Res>? get lastPayment {
    if (_self.lastPayment == null) {
    return null;
  }

  return $InvoiceDtoCopyWith<$Res>(_self.lastPayment!, (value) {
    return _then(_self.copyWith(lastPayment: value));
  });
}
}


/// @nodoc
mixin _$MembershipApplicationDto {

 String? get state;
/// Create a copy of MembershipApplicationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MembershipApplicationDtoCopyWith<MembershipApplicationDto> get copyWith => _$MembershipApplicationDtoCopyWithImpl<MembershipApplicationDto>(this as MembershipApplicationDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MembershipApplicationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MembershipApplicationDto&&(identical(other.state, _this.state) || other.state == _this.state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MembershipApplicationDto;
  return Object.hash(runtimeType,_this.state);
}

@override
String toString() {
  final _this = this as MembershipApplicationDto;
  return 'MembershipApplicationDto(state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $MembershipApplicationDtoCopyWith<$Res>  {
  factory $MembershipApplicationDtoCopyWith(MembershipApplicationDto value, $Res Function(MembershipApplicationDto) _then) = _$MembershipApplicationDtoCopyWithImpl;
@useResult
$Res call({
 String? state
});




}
/// @nodoc
class _$MembershipApplicationDtoCopyWithImpl<$Res>
    implements $MembershipApplicationDtoCopyWith<$Res> {
  _$MembershipApplicationDtoCopyWithImpl(this._self, this._then);

  final MembershipApplicationDto _self;
  final $Res Function(MembershipApplicationDto) _then;

/// Create a copy of MembershipApplicationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = freezed,}) {
  return _then(MembershipApplicationDto(
state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MembershipApplicationDto].
extension MembershipApplicationDtoPatterns on MembershipApplicationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MembershipApplicationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MembershipApplicationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MembershipApplicationDto value)  $default,){
final _that = this;
switch (_that) {
case _MembershipApplicationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MembershipApplicationDto value)?  $default,){
final _that = this;
switch (_that) {
case _MembershipApplicationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MembershipApplicationDto() when $default != null:
return $default(_that.state);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? state)  $default,) {final _that = this;
switch (_that) {
case _MembershipApplicationDto():
return $default(_that.state);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? state)?  $default,) {final _that = this;
switch (_that) {
case _MembershipApplicationDto() when $default != null:
return $default(_that.state);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MembershipApplicationDto extends MembershipApplicationDto {
  const _MembershipApplicationDto({this.state}): super._();
  factory _MembershipApplicationDto.fromJson(Map<String, dynamic> json) => _$MembershipApplicationDtoFromJson(json);

@override final  String? state;

/// Create a copy of MembershipApplicationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MembershipApplicationDtoCopyWith<_MembershipApplicationDto> get copyWith => __$MembershipApplicationDtoCopyWithImpl<_MembershipApplicationDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MembershipApplicationDto&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,state);
}

@override
String toString() {
    return 'MembershipApplicationDto(state: $state)';
}


}

/// @nodoc
abstract mixin class _$MembershipApplicationDtoCopyWith<$Res> implements $MembershipApplicationDtoCopyWith<$Res> {
  factory _$MembershipApplicationDtoCopyWith(_MembershipApplicationDto value, $Res Function(_MembershipApplicationDto) _then) = __$MembershipApplicationDtoCopyWithImpl;
@override @useResult
$Res call({
 String? state
});




}
/// @nodoc
class __$MembershipApplicationDtoCopyWithImpl<$Res>
    implements _$MembershipApplicationDtoCopyWith<$Res> {
  __$MembershipApplicationDtoCopyWithImpl(this._self, this._then);

  final _MembershipApplicationDto _self;
  final $Res Function(_MembershipApplicationDto) _then;

/// Create a copy of MembershipApplicationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = freezed,}) {
  return _then(_MembershipApplicationDto(
state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$InvoiceDto {

 String get id;@JsonKey(name: 'issued_at', fromJson: readDate) DateTime? get issuedAt;@JsonKey(name: 'amount_cents') int get amountCents; String get currency; bool get paid;@JsonKey(name: 'pdf_url', fromJson: readString) String? get pdfUrl;
/// Create a copy of InvoiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceDtoCopyWith<InvoiceDto> get copyWith => _$InvoiceDtoCopyWithImpl<InvoiceDto>(this as InvoiceDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InvoiceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.issuedAt, _this.issuedAt) || other.issuedAt == _this.issuedAt)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.paid, _this.paid) || other.paid == _this.paid)&&(identical(other.pdfUrl, _this.pdfUrl) || other.pdfUrl == _this.pdfUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvoiceDto;
  return Object.hash(runtimeType,_this.id,_this.issuedAt,_this.amountCents,_this.currency,_this.paid,_this.pdfUrl);
}

@override
String toString() {
  final _this = this as InvoiceDto;
  return 'InvoiceDto(id: ${_this.id}, issuedAt: ${_this.issuedAt}, amountCents: ${_this.amountCents}, currency: ${_this.currency}, paid: ${_this.paid}, pdfUrl: ${_this.pdfUrl})';
}


}

/// @nodoc
abstract mixin class $InvoiceDtoCopyWith<$Res>  {
  factory $InvoiceDtoCopyWith(InvoiceDto value, $Res Function(InvoiceDto) _then) = _$InvoiceDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'issued_at', fromJson: readDate) DateTime? issuedAt,@JsonKey(name: 'amount_cents') int amountCents, String currency, bool paid,@JsonKey(name: 'pdf_url', fromJson: readString) String? pdfUrl
});




}
/// @nodoc
class _$InvoiceDtoCopyWithImpl<$Res>
    implements $InvoiceDtoCopyWith<$Res> {
  _$InvoiceDtoCopyWithImpl(this._self, this._then);

  final InvoiceDto _self;
  final $Res Function(InvoiceDto) _then;

/// Create a copy of InvoiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? issuedAt = freezed,Object? amountCents = null,Object? currency = null,Object? paid = null,Object? pdfUrl = freezed,}) {
  return _then(InvoiceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,issuedAt: freezed == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,paid: null == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as bool,pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceDto].
extension InvoiceDtoPatterns on InvoiceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoiceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoiceDto value)  $default,){
final _that = this;
switch (_that) {
case _InvoiceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _InvoiceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'issued_at', fromJson: readDate)  DateTime? issuedAt, @JsonKey(name: 'amount_cents')  int amountCents,  String currency,  bool paid, @JsonKey(name: 'pdf_url', fromJson: readString)  String? pdfUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoiceDto() when $default != null:
return $default(_that.id,_that.issuedAt,_that.amountCents,_that.currency,_that.paid,_that.pdfUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'issued_at', fromJson: readDate)  DateTime? issuedAt, @JsonKey(name: 'amount_cents')  int amountCents,  String currency,  bool paid, @JsonKey(name: 'pdf_url', fromJson: readString)  String? pdfUrl)  $default,) {final _that = this;
switch (_that) {
case _InvoiceDto():
return $default(_that.id,_that.issuedAt,_that.amountCents,_that.currency,_that.paid,_that.pdfUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'issued_at', fromJson: readDate)  DateTime? issuedAt, @JsonKey(name: 'amount_cents')  int amountCents,  String currency,  bool paid, @JsonKey(name: 'pdf_url', fromJson: readString)  String? pdfUrl)?  $default,) {final _that = this;
switch (_that) {
case _InvoiceDto() when $default != null:
return $default(_that.id,_that.issuedAt,_that.amountCents,_that.currency,_that.paid,_that.pdfUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _InvoiceDto extends InvoiceDto {
  const _InvoiceDto({this.id = '', @JsonKey(name: 'issued_at', fromJson: readDate) this.issuedAt, @JsonKey(name: 'amount_cents') this.amountCents = 0, this.currency = 'EUR', this.paid = true, @JsonKey(name: 'pdf_url', fromJson: readString) this.pdfUrl}): super._();
  factory _InvoiceDto.fromJson(Map<String, dynamic> json) => _$InvoiceDtoFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey(name: 'issued_at', fromJson: readDate) final  DateTime? issuedAt;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey() final  String currency;
@override@JsonKey() final  bool paid;
@override@JsonKey(name: 'pdf_url', fromJson: readString) final  String? pdfUrl;

/// Create a copy of InvoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceDtoCopyWith<_InvoiceDto> get copyWith => __$InvoiceDtoCopyWithImpl<_InvoiceDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoiceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.paid, paid) || other.paid == paid)&&(identical(other.pdfUrl, pdfUrl) || other.pdfUrl == pdfUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,issuedAt,amountCents,currency,paid,pdfUrl);
}

@override
String toString() {
    return 'InvoiceDto(id: $id, issuedAt: $issuedAt, amountCents: $amountCents, currency: $currency, paid: $paid, pdfUrl: $pdfUrl)';
}


}

/// @nodoc
abstract mixin class _$InvoiceDtoCopyWith<$Res> implements $InvoiceDtoCopyWith<$Res> {
  factory _$InvoiceDtoCopyWith(_InvoiceDto value, $Res Function(_InvoiceDto) _then) = __$InvoiceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'issued_at', fromJson: readDate) DateTime? issuedAt,@JsonKey(name: 'amount_cents') int amountCents, String currency, bool paid,@JsonKey(name: 'pdf_url', fromJson: readString) String? pdfUrl
});




}
/// @nodoc
class __$InvoiceDtoCopyWithImpl<$Res>
    implements _$InvoiceDtoCopyWith<$Res> {
  __$InvoiceDtoCopyWithImpl(this._self, this._then);

  final _InvoiceDto _self;
  final $Res Function(_InvoiceDto) _then;

/// Create a copy of InvoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? issuedAt = freezed,Object? amountCents = null,Object? currency = null,Object? paid = null,Object? pdfUrl = freezed,}) {
  return _then(_InvoiceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,issuedAt: freezed == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,paid: null == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as bool,pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
