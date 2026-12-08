// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';

part 'cancel_info_dto.freezed.dart';
part 'cancel_info_dto.g.dart';

/// `GET /v1/membership/cancel-info`
/// `{access_until, kept: [benefit], lost: [benefit], unaffected: [benefit]}`.
@Freezed(toJson: false)
abstract class CancelInfoDto with _$CancelInfoDto {
  const factory CancelInfoDto({
    @JsonKey(name: 'access_until', fromJson: _parseAccessUntil)
    DateTime? accessUntil,
    @JsonKey(fromJson: _parseNames) @Default(<String>[]) List<String> kept,
    @JsonKey(fromJson: _parseNames) @Default(<String>[]) List<String> lost,
    @JsonKey(fromJson: _parseNames)
    @Default(<String>[])
    List<String> unaffected,
  }) = _CancelInfoDto;

  const CancelInfoDto._();

  factory CancelInfoDto.fromJson(Map<String, dynamic> json) =>
      _$CancelInfoDtoFromJson(json);

  /// Access ends on `access_until`, else on the paid-until day
  /// ([memberUntil]), else [now]. Unknown benefits are left out.
  CancellationPreview toDomain({
    required DateTime? memberUntil,
    required DateTime now,
  }) => CancellationPreview(
    accessUntil: accessUntil ?? memberUntil ?? now,
    kept: _benefits(kept),
    lost: _benefits(lost),
    unaffected: _benefits(unaffected),
  );
}

List<MembershipBenefit> _benefits(List<String> names) => names
    .map((e) => MembershipBenefit.values.where((b) => b.name == e).firstOrNull)
    .whereType<MembershipBenefit>()
    .toList();

DateTime? _parseAccessUntil(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '');

List<String> _parseNames(Object? raw) =>
    (raw as List<dynamic>? ?? const []).whereType<String>().toList();
