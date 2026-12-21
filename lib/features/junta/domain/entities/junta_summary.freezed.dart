// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'junta_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JuntaSummary {

 int get membersCount; int get pendingApprovals; int get renewalsDue; int get seatsUsed; int get seatsTotal;
/// Create a copy of JuntaSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JuntaSummaryCopyWith<JuntaSummary> get copyWith => _$JuntaSummaryCopyWithImpl<JuntaSummary>(this as JuntaSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JuntaSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JuntaSummary&&(identical(other.membersCount, _this.membersCount) || other.membersCount == _this.membersCount)&&(identical(other.pendingApprovals, _this.pendingApprovals) || other.pendingApprovals == _this.pendingApprovals)&&(identical(other.renewalsDue, _this.renewalsDue) || other.renewalsDue == _this.renewalsDue)&&(identical(other.seatsUsed, _this.seatsUsed) || other.seatsUsed == _this.seatsUsed)&&(identical(other.seatsTotal, _this.seatsTotal) || other.seatsTotal == _this.seatsTotal));
}


@override
int get hashCode {
  final _this = this as JuntaSummary;
  return Object.hash(runtimeType,_this.membersCount,_this.pendingApprovals,_this.renewalsDue,_this.seatsUsed,_this.seatsTotal);
}

@override
String toString() {
  final _this = this as JuntaSummary;
  return 'JuntaSummary(membersCount: ${_this.membersCount}, pendingApprovals: ${_this.pendingApprovals}, renewalsDue: ${_this.renewalsDue}, seatsUsed: ${_this.seatsUsed}, seatsTotal: ${_this.seatsTotal})';
}


}

/// @nodoc
abstract mixin class $JuntaSummaryCopyWith<$Res>  {
  factory $JuntaSummaryCopyWith(JuntaSummary value, $Res Function(JuntaSummary) _then) = _$JuntaSummaryCopyWithImpl;
@useResult
$Res call({
 int membersCount, int pendingApprovals, int renewalsDue, int seatsUsed, int seatsTotal
});




}
/// @nodoc
class _$JuntaSummaryCopyWithImpl<$Res>
    implements $JuntaSummaryCopyWith<$Res> {
  _$JuntaSummaryCopyWithImpl(this._self, this._then);

  final JuntaSummary _self;
  final $Res Function(JuntaSummary) _then;

/// Create a copy of JuntaSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? membersCount = null,Object? pendingApprovals = null,Object? renewalsDue = null,Object? seatsUsed = null,Object? seatsTotal = null,}) {
  return _then(JuntaSummary(
membersCount: null == membersCount ? _self.membersCount : membersCount // ignore: cast_nullable_to_non_nullable
as int,pendingApprovals: null == pendingApprovals ? _self.pendingApprovals : pendingApprovals // ignore: cast_nullable_to_non_nullable
as int,renewalsDue: null == renewalsDue ? _self.renewalsDue : renewalsDue // ignore: cast_nullable_to_non_nullable
as int,seatsUsed: null == seatsUsed ? _self.seatsUsed : seatsUsed // ignore: cast_nullable_to_non_nullable
as int,seatsTotal: null == seatsTotal ? _self.seatsTotal : seatsTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [JuntaSummary].
extension JuntaSummaryPatterns on JuntaSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JuntaSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JuntaSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JuntaSummary value)  $default,){
final _that = this;
switch (_that) {
case _JuntaSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JuntaSummary value)?  $default,){
final _that = this;
switch (_that) {
case _JuntaSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int membersCount,  int pendingApprovals,  int renewalsDue,  int seatsUsed,  int seatsTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JuntaSummary() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int membersCount,  int pendingApprovals,  int renewalsDue,  int seatsUsed,  int seatsTotal)  $default,) {final _that = this;
switch (_that) {
case _JuntaSummary():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int membersCount,  int pendingApprovals,  int renewalsDue,  int seatsUsed,  int seatsTotal)?  $default,) {final _that = this;
switch (_that) {
case _JuntaSummary() when $default != null:
return $default(_that.membersCount,_that.pendingApprovals,_that.renewalsDue,_that.seatsUsed,_that.seatsTotal);case _:
  return null;

}
}

}

/// @nodoc


class _JuntaSummary implements JuntaSummary {
  const _JuntaSummary({required this.membersCount, required this.pendingApprovals, required this.renewalsDue, required this.seatsUsed, required this.seatsTotal});
  

@override final  int membersCount;
@override final  int pendingApprovals;
@override final  int renewalsDue;
@override final  int seatsUsed;
@override final  int seatsTotal;

/// Create a copy of JuntaSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JuntaSummaryCopyWith<_JuntaSummary> get copyWith => __$JuntaSummaryCopyWithImpl<_JuntaSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JuntaSummary&&(identical(other.membersCount, membersCount) || other.membersCount == membersCount)&&(identical(other.pendingApprovals, pendingApprovals) || other.pendingApprovals == pendingApprovals)&&(identical(other.renewalsDue, renewalsDue) || other.renewalsDue == renewalsDue)&&(identical(other.seatsUsed, seatsUsed) || other.seatsUsed == seatsUsed)&&(identical(other.seatsTotal, seatsTotal) || other.seatsTotal == seatsTotal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,membersCount,pendingApprovals,renewalsDue,seatsUsed,seatsTotal);
}

@override
String toString() {
    return 'JuntaSummary(membersCount: $membersCount, pendingApprovals: $pendingApprovals, renewalsDue: $renewalsDue, seatsUsed: $seatsUsed, seatsTotal: $seatsTotal)';
}


}

/// @nodoc
abstract mixin class _$JuntaSummaryCopyWith<$Res> implements $JuntaSummaryCopyWith<$Res> {
  factory _$JuntaSummaryCopyWith(_JuntaSummary value, $Res Function(_JuntaSummary) _then) = __$JuntaSummaryCopyWithImpl;
@override @useResult
$Res call({
 int membersCount, int pendingApprovals, int renewalsDue, int seatsUsed, int seatsTotal
});




}
/// @nodoc
class __$JuntaSummaryCopyWithImpl<$Res>
    implements _$JuntaSummaryCopyWith<$Res> {
  __$JuntaSummaryCopyWithImpl(this._self, this._then);

  final _JuntaSummary _self;
  final $Res Function(_JuntaSummary) _then;

/// Create a copy of JuntaSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? membersCount = null,Object? pendingApprovals = null,Object? renewalsDue = null,Object? seatsUsed = null,Object? seatsTotal = null,}) {
  return _then(_JuntaSummary(
membersCount: null == membersCount ? _self.membersCount : membersCount // ignore: cast_nullable_to_non_nullable
as int,pendingApprovals: null == pendingApprovals ? _self.pendingApprovals : pendingApprovals // ignore: cast_nullable_to_non_nullable
as int,renewalsDue: null == renewalsDue ? _self.renewalsDue : renewalsDue // ignore: cast_nullable_to_non_nullable
as int,seatsUsed: null == seatsUsed ? _self.seatsUsed : seatsUsed // ignore: cast_nullable_to_non_nullable
as int,seatsTotal: null == seatsTotal ? _self.seatsTotal : seatsTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
